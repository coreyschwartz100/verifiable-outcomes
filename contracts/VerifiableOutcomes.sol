// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts@5.6.1/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts@5.6.1/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts@5.6.1/utils/ReentrancyGuard.sol";

/// @title Verifiable Outcomes
/// @notice A neutral escrow for pay-per-outcome AI agents. The buyer escrows stablecoins,
///         the seller stakes collateral, an independent verifier audits a random sample of
///         the seller's claimed outcomes, and the contract pays only for what the audit supports.
/// @dev Only hashes and counts go on-chain, never conversation content or customer data.
///      v1 trust assumptions: one named verifier and one named arbiter per agreement, and a
///      block-hash sample seed (good enough for a demo, replace with commit-reveal or VRF later).
contract VerifiableOutcomes is ReentrancyGuard {
    using SafeERC20 for IERC20;

    // ---------------------------------------------------------------------
    // Constants and storage
    // ---------------------------------------------------------------------

    uint256 public constant BPS = 10_000;
    uint256 public constant PROTOCOL_FEE_BPS = 100; // 1% of what the seller earns
    address public immutable treasury;               // receives the protocol fee

    enum Status {
        Created,   // agreement written, waiting for buyer funding and seller stake
        Active,    // both sides have deposited
        Reported,  // seller posted its claimed count and log hash
        Audited,   // verifier posted its sample result, dispute window open
        Disputed,  // buyer or seller posted a bond, waiting for the arbiter
        Settled,   // money paid out
        Cancelled  // called off before it went Active, deposits returned
    }

    /// @notice What buyer and seller agree to up front.
    struct Terms {
        address buyer;
        address seller;
        address verifier;
        address arbiter;
        IERC20 token;                 // stablecoin used for payment, stake and fees
        uint256 pricePerOutcome;      // in token base units (USDC: 1_000_000 = $1)
        uint256 maxOutcomes;          // cap on billable outcomes this period
        uint256 sellerStake;          // seller collateral, slashed if counts are inflated
        uint256 disputeBond;          // posted by whoever opens a dispute
        uint256 verifierFeePerSample; // paid from the buyer's escrow per audited conversation
        uint256 sampleSize;           // conversations the verifier must audit
        uint256 toleranceBps;         // e.g. 500 = 5%; below (100% - tolerance) the seller is slashed
        uint256 auditWindow;          // seconds the verifier has after the report
        uint256 disputeWindow;        // seconds to dispute after the audit
        bytes32 outcomeDefinitionHash;// hash of the written definition of a "resolved" conversation
    }

    /// @notice How the agreement is progressing.
    struct State {
        Status status;
        bool funded;
        bool staked;
        uint256 claimedCount;
        bytes32 outcomeLogHash;
        bytes32 sampleSeed;      // fixed at report time; tells the verifier which conversations to audit
        uint256 auditDeadline;
        uint256 sampled;
        uint256 passed;
        uint256 passBps;         // passed / sampled, in basis points
        bytes32 auditReportHash;
        uint256 disputeDeadline;
        address disputer;
        bytes32 rulingHash;
    }

    /// @notice Where the money went at settlement (kept for Arbiscan and the demo).
    struct Payout {
        uint256 verifiedCount;
        uint256 sellerPaid;      // earnings after fee, plus unslashed stake
        uint256 buyerRefund;     // unused escrow, plus any slashed stake
        uint256 verifierPaid;
        uint256 protocolFee;
        uint256 slashed;
    }

    uint256 public agreementCount;
    mapping(uint256 => Terms) private _terms;
    mapping(uint256 => State) private _state;
    mapping(uint256 => Payout) private _payout;

    // ---------------------------------------------------------------------
    // Events (these are what show up on Arbiscan during the demo)
    // ---------------------------------------------------------------------

    event AgreementCreated(uint256 indexed id, address indexed buyer, address indexed seller, address verifier, address arbiter);
    event Funded(uint256 indexed id, uint256 amount);
    event Staked(uint256 indexed id, uint256 amount);
    event Activated(uint256 indexed id);
    event Cancelled(uint256 indexed id);
    event OutcomesReported(uint256 indexed id, uint256 claimedCount, bytes32 outcomeLogHash, bytes32 sampleSeed);
    event AuditPosted(uint256 indexed id, uint256 sampled, uint256 passed, uint256 passBps, bytes32 auditReportHash);
    event DisputeOpened(uint256 indexed id, address indexed disputer);
    event DisputeResolved(uint256 indexed id, uint256 finalPassBps, address bondWinner, bytes32 rulingHash);
    event Settled(uint256 indexed id, uint256 verifiedCount, uint256 sellerPaid, uint256 buyerRefund, uint256 verifierPaid, uint256 protocolFee, uint256 slashed);

    // ---------------------------------------------------------------------
    // Errors
    // ---------------------------------------------------------------------

    error NotAuthorized();
    error WrongStatus();
    error BadTerms();
    error AlreadyDone();
    error TooLate();
    error TooEarly();
    error BadCount();

    constructor() {
        treasury = msg.sender;
    }

    // ---------------------------------------------------------------------
    // 1. Set up
    // ---------------------------------------------------------------------

    /// @notice Buyer writes the agreement. Returns its id (the first one is 1).
    function createAgreement(Terms calldata t) external returns (uint256 id) {
        if (t.buyer != msg.sender) revert NotAuthorized();
        if (
            t.seller == address(0) || t.verifier == address(0) || t.arbiter == address(0) ||
            address(t.token) == address(0) || t.seller == t.buyer ||
            t.pricePerOutcome == 0 || t.maxOutcomes == 0 || t.sampleSize == 0 ||
            t.toleranceBps > BPS || t.auditWindow == 0 || t.disputeWindow == 0
        ) revert BadTerms();

        id = ++agreementCount;
        _terms[id] = t;
        emit AgreementCreated(id, t.buyer, t.seller, t.verifier, t.arbiter);
    }

    /// @notice How much the buyer must approve and deposit: the maximum bill plus the audit budget.
    function escrowRequired(uint256 id) public view returns (uint256) {
        Terms storage t = _terms[id];
        return t.pricePerOutcome * t.maxOutcomes + t.verifierFeePerSample * t.sampleSize;
    }

    /// @notice Buyer deposits the escrow. Call token.approve(thisContract, escrowRequired(id)) first.
    function fund(uint256 id) external nonReentrant {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        if (msg.sender != t.buyer) revert NotAuthorized();
        if (s.status != Status.Created) revert WrongStatus();
        if (s.funded) revert AlreadyDone();

        s.funded = true;
        uint256 amount = escrowRequired(id);
        t.token.safeTransferFrom(msg.sender, address(this), amount);
        emit Funded(id, amount);
        _maybeActivate(id);
    }

    /// @notice Seller locks its stake. Call token.approve(thisContract, sellerStake) first.
    function stake(uint256 id) external nonReentrant {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        if (msg.sender != t.seller) revert NotAuthorized();
        if (s.status != Status.Created) revert WrongStatus();
        if (s.staked) revert AlreadyDone();

        s.staked = true;
        t.token.safeTransferFrom(msg.sender, address(this), t.sellerStake);
        emit Staked(id, t.sellerStake);
        _maybeActivate(id);
    }

    /// @notice Either side can walk away before both have deposited; deposits come back.
    function cancel(uint256 id) external nonReentrant {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        if (msg.sender != t.buyer && msg.sender != t.seller) revert NotAuthorized();
        if (s.status != Status.Created) revert WrongStatus();

        s.status = Status.Cancelled;
        if (s.funded) t.token.safeTransfer(t.buyer, escrowRequired(id));
        if (s.staked) t.token.safeTransfer(t.seller, t.sellerStake);
        emit Cancelled(id);
    }

    // ---------------------------------------------------------------------
    // 2. Report and audit
    // ---------------------------------------------------------------------

    /// @notice Seller posts how many outcomes it claims and a hash of its outcome log.
    ///         The contract fixes the sample seed now, so the seller cannot choose what gets audited.
    function reportOutcomes(uint256 id, uint256 claimedCount, bytes32 outcomeLogHash) external {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        if (msg.sender != t.seller) revert NotAuthorized();
        if (s.status != Status.Active) revert WrongStatus();
        if (claimedCount == 0 || claimedCount > t.maxOutcomes) revert BadCount();

        s.status = Status.Reported;
        s.claimedCount = claimedCount;
        s.outcomeLogHash = outcomeLogHash;
        s.sampleSeed = keccak256(abi.encode(id, outcomeLogHash, blockhash(block.number - 1)));
        s.auditDeadline = block.timestamp + t.auditWindow;
        emit OutcomesReported(id, claimedCount, outcomeLogHash, s.sampleSeed);
    }

    /// @notice Verifier posts how many sampled conversations it checked and how many passed.
    function postAudit(uint256 id, uint256 sampled, uint256 passed, bytes32 auditReportHash) external {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        if (msg.sender != t.verifier) revert NotAuthorized();
        if (s.status != Status.Reported) revert WrongStatus();
        if (block.timestamp > s.auditDeadline) revert TooLate();
        if (sampled == 0 || passed > sampled || sampled > s.claimedCount) revert BadCount();

        s.status = Status.Audited;
        s.sampled = sampled;
        s.passed = passed;
        s.passBps = (passed * BPS) / sampled;
        s.auditReportHash = auditReportHash;
        s.disputeDeadline = block.timestamp + t.disputeWindow;
        emit AuditPosted(id, sampled, passed, s.passBps, auditReportHash);
    }

    // ---------------------------------------------------------------------
    // 3. Dispute (optional)
    // ---------------------------------------------------------------------

    /// @notice Buyer or seller challenges the audit by posting the bond.
    ///         Call token.approve(thisContract, disputeBond) first.
    function dispute(uint256 id) external nonReentrant {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        if (msg.sender != t.buyer && msg.sender != t.seller) revert NotAuthorized();
        if (s.status != Status.Audited) revert WrongStatus();
        if (block.timestamp > s.disputeDeadline) revert TooLate();

        s.status = Status.Disputed;
        s.disputer = msg.sender;
        if (t.disputeBond > 0) t.token.safeTransferFrom(msg.sender, address(this), t.disputeBond);
        emit DisputeOpened(id, msg.sender);
    }

    /// @notice Arbiter sets the final pass rate and the agreement settles immediately.
    ///         The disputer gets its bond back only if the ruling moved the rate in its favour;
    ///         otherwise the bond goes to the other side.
    function resolveDispute(uint256 id, uint256 finalPassBps, bytes32 rulingHash) external nonReentrant {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        if (msg.sender != t.arbiter) revert NotAuthorized();
        if (s.status != Status.Disputed) revert WrongStatus();
        if (finalPassBps > BPS) revert BadCount();

        bool disputerWon = s.disputer == t.buyer ? finalPassBps < s.passBps : finalPassBps > s.passBps;
        address other = s.disputer == t.buyer ? t.seller : t.buyer;
        address bondWinner = disputerWon ? s.disputer : other;

        s.passBps = finalPassBps;
        s.rulingHash = rulingHash;
        if (t.disputeBond > 0) t.token.safeTransfer(bondWinner, t.disputeBond);
        emit DisputeResolved(id, finalPassBps, bondWinner, rulingHash);

        _settle(id, true);
    }

    // ---------------------------------------------------------------------
    // 4. Settle
    // ---------------------------------------------------------------------

    /// @notice Anyone can trigger settlement once the relevant window has closed.
    ///         - Audited and the dispute window is over: pay at the audited pass rate.
    ///         - Reported but the verifier missed its deadline: the seller's count stands.
    function settle(uint256 id) external nonReentrant {
        State storage s = _state[id];
        if (s.status == Status.Audited) {
            if (block.timestamp <= s.disputeDeadline) revert TooEarly();
            _settle(id, true);
        } else if (s.status == Status.Reported) {
            if (block.timestamp <= s.auditDeadline) revert TooEarly();
            s.passBps = BPS; // no audit arrived, so the seller's claim is paid in full
            _settle(id, false);
        } else {
            revert WrongStatus();
        }
    }

    /// @notice What settlement would pay right now, without moving any money. Handy for the demo.
    function previewSettlement(uint256 id) external view returns (Payout memory p) {
        State storage s = _state[id];
        if (s.status == Status.Audited || s.status == Status.Disputed) {
            p = _compute(id, s.passBps, true);
        } else if (s.status == Status.Reported) {
            p = _compute(id, BPS, false);
        } else if (s.status == Status.Settled) {
            p = _payout[id];
        }
    }

    function _settle(uint256 id, bool audited) internal {
        Terms storage t = _terms[id];
        State storage s = _state[id];
        Payout memory p = _compute(id, s.passBps, audited);

        s.status = Status.Settled;
        _payout[id] = p;

        if (p.sellerPaid > 0) t.token.safeTransfer(t.seller, p.sellerPaid);
        if (p.buyerRefund > 0) t.token.safeTransfer(t.buyer, p.buyerRefund);
        if (p.verifierPaid > 0) t.token.safeTransfer(t.verifier, p.verifierPaid);
        if (p.protocolFee > 0) t.token.safeTransfer(treasury, p.protocolFee);

        emit Settled(id, p.verifiedCount, p.sellerPaid, p.buyerRefund, p.verifierPaid, p.protocolFee, p.slashed);
    }

    /// @dev Payment = claimed count x pass rate x price (the "lower count").
    ///      If the pass rate falls below (100% - tolerance), the seller's stake is slashed to the
    ///      buyer by the value of the disallowed outcomes, capped at the stake.
    function _compute(uint256 id, uint256 passBps, bool audited) internal view returns (Payout memory p) {
        Terms storage t = _terms[id];
        State storage s = _state[id];

        p.verifiedCount = (s.claimedCount * passBps) / BPS;
        uint256 gross = p.verifiedCount * t.pricePerOutcome;
        p.protocolFee = (gross * PROTOCOL_FEE_BPS) / BPS;

        if (passBps + t.toleranceBps < BPS) {
            uint256 shortfallValue = (s.claimedCount - p.verifiedCount) * t.pricePerOutcome;
            p.slashed = shortfallValue < t.sellerStake ? shortfallValue : t.sellerStake;
        }

        if (audited) {
            uint256 billedSamples = s.sampled < t.sampleSize ? s.sampled : t.sampleSize;
            p.verifierPaid = billedSamples * t.verifierFeePerSample;
        }

        p.sellerPaid = gross - p.protocolFee + (t.sellerStake - p.slashed);
        p.buyerRefund = escrowRequired(id) - gross - p.verifierPaid + p.slashed;
    }

    // ---------------------------------------------------------------------
    // Read helpers (use these in Remix or Arbiscan "Read Contract")
    // ---------------------------------------------------------------------

    function getTerms(uint256 id) external view returns (Terms memory) {
        return _terms[id];
    }

    function getState(uint256 id) external view returns (State memory) {
        return _state[id];
    }

    function getPayout(uint256 id) external view returns (Payout memory) {
        return _payout[id];
    }

    function _maybeActivate(uint256 id) internal {
        State storage s = _state[id];
        if (s.funded && s.staked) {
            s.status = Status.Active;
            emit Activated(id);
        }
    }
}
