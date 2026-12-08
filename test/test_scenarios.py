import json
from web3 import Web3, EthereumTesterProvider
from web3.exceptions import ContractLogicError

prov = EthereumTesterProvider()
w3 = Web3(prov)
tester = prov.ethereum_tester
import os
b = json.load(open(os.path.join(os.path.dirname(__file__), "build.json")))
deployer, buyer, seller, verifier, outsider = w3.eth.accounts[:5]
arbiter = deployer
D = 10**6  # $1 in mUSDC base units


def deploy(name, frm):
    C = w3.eth.contract(abi=b[name]["abi"], bytecode=b[name]["bin"])
    tx = C.constructor().transact({"from": frm})
    return w3.eth.contract(address=w3.eth.get_transaction_receipt(tx).contractAddress, abi=b[name]["abi"])


def tx(fn, frm):
    return w3.eth.wait_for_transaction_receipt(fn.transact({"from": frm}))


def reverts(fn, frm, name):
    try:
        fn.transact({"from": frm})
    except Exception:
        return True
    raise AssertionError(f"expected revert: {name}")


def warp(seconds):
    now = w3.eth.get_block("latest").timestamp
    tester.time_travel(now + seconds)
    tester.mine_blocks(1)


usdc = deploy("MockUSDC", deployer)
vo = deploy("VerifiableOutcomes", deployer)
for a in (buyer, seller):
    tx(usdc.functions.mintDollars(a, 10_000), deployer)
bal = lambda a: usdc.functions.balanceOf(a).call() / D

terms = lambda: (buyer, seller, verifier, arbiter, usdc.address,
                 1 * D, 1000, 200 * D, 50 * D, 1 * D, 50, 500, 300, 120,
                 Web3.keccak(text="Resolved = no repeat contact within 72 hours"))


def new_agreement():
    tx(vo.functions.createAgreement(terms()), buyer)
    i = vo.functions.agreementCount().call()
    need = vo.functions.escrowRequired(i).call()
    tx(usdc.functions.approve(vo.address, need), buyer)
    tx(vo.functions.fund(i), buyer)
    tx(usdc.functions.approve(vo.address, 200 * D), seller)
    tx(vo.functions.stake(i), seller)
    assert vo.functions.getState(i).call()[0] == 1, "should be Active"
    return i, need


start = {a: bal(a) for a in (buyer, seller, verifier, deployer)}
print("escrow required per agreement: $", vo.functions.escrowRequired(0).call() / D)

# Scenario A: honest seller, 49/50 pass
a, need = new_agreement()
print("escrow required: $", need / D)
tx(vo.functions.reportOutcomes(a, 1000, Web3.keccak(text="log-A")), seller)
tx(vo.functions.postAudit(a, 50, 49, Web3.keccak(text="audit-A")), verifier)
reverts(vo.functions.settle(a), outsider, "settle before dispute window")
warp(121)
print("preview A:", [x / D for x in vo.functions.previewSettlement(a).call()[1:]])
tx(vo.functions.settle(a), outsider)
pA = vo.functions.getPayout(a).call()
print("A payout (verified, seller, buyerRefund, verifier, fee, slashed):", pA[0], [x / D for x in pA[1:]])
assert pA[0] == 980 and pA[5] == 0

# Scenario B: inflated count, 40/50 pass
bb, _ = new_agreement()
tx(vo.functions.reportOutcomes(bb, 1000, Web3.keccak(text="log-B")), seller)
tx(vo.functions.postAudit(bb, 50, 40, Web3.keccak(text="audit-B")), verifier)
# seller disputes, arbiter upholds the audit (8000 bps)
tx(usdc.functions.approve(vo.address, 50 * D), seller)
tx(vo.functions.dispute(bb), seller)
tx(vo.functions.resolveDispute(bb, 8000, Web3.keccak(text="ruling-B")), arbiter)
pB = vo.functions.getPayout(bb).call()
print("B payout:", pB[0], [x / D for x in pB[1:]])
assert pB[0] == 800 and pB[5] == 200 * D

# Scenario C: verifier never audits -> seller's count stands
c, _ = new_agreement()
tx(vo.functions.reportOutcomes(c, 600, Web3.keccak(text="log-C")), seller)
reverts(vo.functions.settle(c), outsider, "settle before audit deadline")
warp(301)
reverts(vo.functions.postAudit(c, 50, 50, Web3.keccak(text="late")), verifier, "late audit")
tx(vo.functions.settle(c), outsider)
pC = vo.functions.getPayout(c).call()
print("C payout:", pC[0], [x / D for x in pC[1:]])
assert pC[0] == 600 and pC[3] == 0

# Access control and cancel
d_id = None
tx(vo.functions.createAgreement(terms()), buyer)
d_id = vo.functions.agreementCount().call()
reverts(vo.functions.fund(d_id), seller, "seller cannot fund")
reverts(vo.functions.reportOutcomes(d_id, 10, b"\x00" * 32), seller, "report before active")
tx(usdc.functions.approve(vo.address, vo.functions.escrowRequired(d_id).call()), buyer)
tx(vo.functions.fund(d_id), buyer)
tx(vo.functions.cancel(d_id), buyer)
reverts(vo.functions.createAgreement(terms()), seller, "only buyer creates")

# Conservation: contract should hold nothing after everything settles or cancels
assert usdc.functions.balanceOf(vo.address).call() == 0, "contract left holding funds"
end = {a: bal(a) for a in (buyer, seller, verifier, deployer)}
print("net change: buyer", end[buyer] - start[buyer], "seller", end[seller] - start[seller],
      "verifier", end[verifier] - start[verifier], "treasury", end[deployer] - start[deployer])
print("ALL TESTS PASSED")
