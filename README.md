# Verifiable Outcomes

**A neutral escrow-and-audit protocol for pay-per-outcome AI agents, deployed on Arbitrum One.**

Columbia Business School · Blockchain and Cryptocurrencies · Final project (Fall 2026)

AI support vendors increasingly bill per "resolved" conversation, and the vendor is usually the one counting. Verifiable Outcomes makes payment follow an independent audit instead of the seller's own report. The buyer escrows payment, the seller stakes collateral, an independent verifier audits a random sample of the seller's claimed outcomes, and the contract pays only for what the audit supports.

## Deployed contracts (Arbitrum One, chain ID 42161)

| Contract | Address | Status |
|---|---|---|
| **VerifiableOutcomes** (escrow) | [`0x0f9723a5ba63da1EFbF90E0A97f5D399f335b084`](https://arbiscan.io/address/0x0f9723a5ba63da1EFbF90E0A97f5D399f335b084) | Verified on Arbiscan, Sourcify, Blockscout |
| **MockUSDC** (demo stablecoin, mUSDC) | [`0x2E37fBA0B579E906ae6847bf4D7045e2dC1B80fF`](https://arbiscan.io/address/0x2E37fBA0B579E906ae6847bf4D7045e2dC1B80fF) | Verified on Arbiscan, Sourcify, Blockscout |

> **Viewing the demo on Arbiscan:** open the escrow's **Events** tab (16 events). The demo wallets used MetaMask's EIP-7702 smart-account feature, so most calls were routed through the *MetaMask: Delegation Manager* and the escrow's Transactions tab shows only one direct call.

## How it works

1. **Agree terms.** The buyer creates an agreement: seller, verifier, arbiter, stablecoin, price per outcome, max outcomes, seller stake, dispute bond, sample size, tolerance, deadlines, and a hash of the written outcome definition.
2. **Fund and stake.** The buyer deposits `price × maxOutcomes` plus the audit budget. The seller locks collateral. The agreement becomes Active.
3. **Claim.** The seller posts its claimed count and a hash of its outcome log. The contract fixes a random sample seed at that moment, so the seller cannot choose which conversations get audited.
4. **Audit.** The verifier posts how many sampled conversations it checked, how many passed, and a hash of its audit report.
5. **Dispute (optional).** Either side can challenge the audit by posting a bond. A named arbiter sets the final pass rate, and the losing side's bond goes to the winner.
6. **Settle.** The seller is paid `claimedCount × passRate × price`, minus a 1% protocol fee. The verifier is paid per audited conversation, and unused escrow is refunded to the buyer. If the pass rate falls below `100% − tolerance` (95% in the demo), the seller's stake is slashed to the buyer, capped at the stake. If no audit arrives by the deadline, the seller's claim stands, so the buyer cannot stall payment.

Only hashes and counts go on-chain. Conversation content and customer data stay off-chain.

### Agreement states

`Created → Active → Reported → Audited → (Disputed) → Settled`, plus `Cancelled` (either side can walk away before both have deposited).

### Functions

| Function | Caller | Purpose |
|---|---|---|
| `createAgreement(Terms)` | Buyer | Writes the agreement terms |
| `fund(id)` | Buyer | Deposits escrow (requires a token `approve` first) |
| `stake(id)` | Seller | Locks collateral (requires a token `approve` first) |
| `cancel(id)` | Buyer or seller | Exits before Active and returns deposits |
| `reportOutcomes(id, count, logHash)` | Seller | Posts the claim and fixes the sample seed |
| `postAudit(id, sampled, passed, reportHash)` | Verifier | Posts the audit result |
| `dispute(id)` | Buyer or seller | Challenges the audit (posts bond) |
| `resolveDispute(id, finalPassBps, rulingHash)` | Arbiter | Final ruling, then settles |
| `settle(id)` | Anyone | Settles after the dispute or audit window |
| `previewSettlement`, `getTerms`, `getState`, `getPayout`, `escrowRequired` | Anyone | Read-only helpers |

## On-chain demo

Both agreements used the same terms: $1 per resolved conversation, up to 1,000 outcomes, $200 seller stake, $50 dispute bond, $1 audit fee per sampled conversation, 50-conversation sample, 5% tolerance. All amounts are in mUSDC, a mock stablecoin with no value.

| | Scenario A: honest seller | Scenario B: inflated count + dispute |
|---|---|---|
| Claimed | 1,000 | 1,000 |
| Audit | 49 / 50 pass (98%) | 40 / 50 pass (80%) |
| Dispute | None | Seller disputed; arbiter upheld 80% |
| Outcomes paid | 980 | 800 |
| Seller received | $970.20 + $200 stake back | $792.00, stake slashed |
| Buyer refunded | $20 | $400 ($200 unused + $200 slashed stake) + seller's $50 bond |
| Verifier paid | $50 | $50 |
| Protocol fee | $9.80 | $8.00 |
| Transaction | [Settle](https://arbiscan.io/tx/0xc239f2f3634081faaff59425db800f50c84b04adfff607241d2b9b6094048ef1) | [Resolve dispute](https://arbiscan.io/tx/0x10a5dc11dfd424669a4a3bfa32d862e0b3dd9efb063977b3b047b22201db35cf) |

Demo wallets: Buyer `0x699d971100D138795aA2d83b678c3B3A8d69ce11` · Seller `0x89d98F868C5F63281dDCD6bcF60d5165c4b2Cf19` · Verifier `0x689422138CF21A8Dd6C55E779F9b7a852e78990D` · Deployer/arbiter/treasury `0x79Ba920670117958806e51b72BCf4D4e5050c661`

## Repository layout

```
contracts/    Source as deployed (VerifiableOutcomes.sol, MockUSDC.sol)
flattened/    Single-file versions used for Arbiscan verification
test/         Local compile script + scenario tests (A, B, missed audit, access control)
```

## Build and test

Deployed with Remix and MetaMask using Solidity **0.8.26**, optimizer **off**, EVM **cancun**, OpenZeppelin Contracts **5.6.1**.

To reproduce the tests locally:

```bash
npm install                      # solc 0.8.26 + OpenZeppelin 5.6.1
node test/compile.js             # writes test/build.json
pip install "web3[tester]"
python3 test/test_scenarios.py   # runs Scenarios A, B, a missed-audit case and access checks
```

## Known limitations (v1)

- **Sample randomness** comes from a block hash, which a block producer could in principle influence. The roadmap replaces it with commit-reveal or a randomness oracle.
- **One verifier and one arbiter** are named per agreement. The roadmap moves to staked, randomly drawn verifiers and arbitration panels.
- **Oracle problem.** The contract proves the record wasn't changed and that an independent audit agrees with it. It cannot judge whether a support conversation was actually good.
- **Demo only.** The contracts are unaudited and use a mock stablecoin. They have not been reviewed for production use.

## License

MIT
