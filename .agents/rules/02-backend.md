<!-- @principles-v2 @skill-02-backend -->
# 02 — Backend Code & Architecture
- **Experts & Techniques:** John Ousterhout (Deep Modules: simple interface hiding complex logic), Martin Fowler (disciplined Refactoring, separating domain logic from infrastructure), Armin Ronacher (Write Simple Code, permission checks right at the call site, fail fast never hang).
- **Core rules:**
  - **02#1** Prefer **deep modules**: few parameters, minimal leakage of internal details, clear contracts.
  - **02#2** Separate pure business logic (domain) from I/O (DB, HTTP, filesystem) for fast testing independent of infrastructure.
  - **02#3** Explicit dependencies; minimal state and side effects; check authorization/validation right at the boundary.
  - **02#4** Be conservative when adding new dependencies; prefer clear pure functions over deep inheritance.
- **Mandatory workflow:** Read repo conventions → define module boundaries & data types/invariants → write behavior tests first → implement minimally → check error handling and timeouts.
- **02#QG Quality gates:** Zero compiler/linter/typecheck warnings; every error path (timeout, null, invalid input) returns structured error codes and never hangs the process.
- **Anti-patterns:** Creating single-use interfaces/factories; swallowing exceptions silently; stuffing business logic into controllers or hard-to-trace SQL triggers; mixing structural refactoring with behavioral changes.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
