<!-- @principles-v2 @skill-24-blockchain-smart-contracts -->
# 24 — Blockchain & Smart Contracts (Solidity / EVM / Security Auditing)
- **Experts & Techniques:** Trail of Bits (security analysis tools such as Slither, Echidna fuzzing, audit guides and smart contract security checklists, emphasizing threat modeling and property testing), OpenZeppelin (audited contract libraries: Ownable/AccessControl, ReentrancyGuard, ERC-20/ERC-721 standards, safe upgrade patterns; Checks-Effects-Interactions), Dan Guido (Trail of Bits: systematic attacker thinking, risk-based auditing, prioritizing the highest-impact vulnerabilities before an immutable deployment).
- **Core rules:**
  - **24#1 Treat every external call as hostile:** Apply Checks-Effects-Interactions; prevent reentrancy (`ReentrancyGuard` or update state before external calls); never ignore the return value of `call`/token transfer functions.
  - **24#2 Strict access control:** Every sensitive state-changing function (mint, withdraw, upgrade, pause, change permissions) must have an explicit permission check; use audited libraries (OpenZeppelin) instead of hand-rolling permission/crypto mechanisms.
  - **24#3 Economics & on-chain data are untrusted:** Consider oracle price manipulation, flash loans, front-running/MEV, rounding errors, and overflows; every assumption about prices, transaction ordering, and callers must be verified.
  - **24#4 Deployment is permanent:** Deployed contracts usually cannot be changed; full tests, static analysis, fuzzing/invariant testing, and an independent audit are mandatory before mainnet; upgrade/emergency pause plans must be designed with controlled permissions from the start.
- **Mandatory workflow:** Identify assets, actors, and the threat model (who can do what, what can be lost) → design minimal contracts using audited libraries → write unit tests and attack-scenario tests (reentrancy, unauthorized access, price manipulation, overflows) → run Slither/static analysis and fuzzing/invariant tests → deploy to a testnet/local fork and run real transactions → independent audit and fix every finding → keep test output, analysis reports, and addresses/tx hashes as evidence.
- **24#QG Quality gates:** All tests pass with real output, including attack tests; no unresolved high/medium findings from static analysis; fuzzing/invariant tests find no violations; every sensitive function has an access check; an audit report or independent review exists before mainnet.
- **Anti-patterns:** Calling external contracts before updating state (opening the door to reentrancy); using `tx.origin` for authentication; using a pool's spot price as a price oracle; rewriting ERC-20/permission logic instead of using audited libraries; deploying to mainnet without testing on a testnet/fork; `delegatecall` to an untrusted address.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
