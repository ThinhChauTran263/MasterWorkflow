<!-- @principles-v2 @skill-03-test -->
# 03 — Testing & TDD
- **Experts & Techniques:** Kent Beck (Canon TDD Red→Green→Refactor, Tidy First, ban on cheating by deleting tests), Martin Fowler (Test Pyramid, Sociable vs Solitary tests), Gerard Meszaros (xUnit Test Patterns: Arrange–Act–Assert, clear roles for stub/mock/fake), Lisa Crispin (Agile Testing Quadrants, continuous functional & non-functional testing).
- **Core rules:**
  - **03#1 Locked tests:** Strictly forbidden to delete, skip, or weaken tests to force broken code to pass.
  - **03#2** Tests assert **observable behavior from requirements**, not tightly coupled internal implementation details.
  - **03#3** Follow the pyramid: many ultra-fast unit tests, sufficient integration tests at real boundaries (DB/API), few but solid E2E tests for core flows.
  - **03#4** Every fixed bug must have 1 regression test reproducing the bug before the fix.
  - **03#5 Arrange–Act–Assert, named doubles:** structure each test as Arrange–Act–Assert and use stub, mock and fake only for their stated roles (Gerard Meszaros); prefer sociable tests through real collaborators and keep solitary tests for slow or external boundaries (Martin Fowler).
  - **03#6 Tidy First:** make structural cleanups in their own commit before the behaviour change (Kent Beck).
  - **03#7 Cover all quadrants:** plan non-functional checks (performance, security, usability) next to functional tests (Lisa Crispin's Agile Testing Quadrants).
- **Mandatory workflow:** Run existing suite → write the simplest test describing the spec → confirm **FAIL (Red)** → minimal code to **PASS (Green)** → refactor while green → check edge cases (empty, boundary, duplicate, network error).
- **03#QG Quality gates:** 100% tests green, repeatable with no flakiness, zero warnings; evidence of failing-before → passing-after logs.
- **Anti-patterns:** Over-mocking to the point where tests only test the mocks themselves; tests depending on execution order or unfixed system clocks; editing assertions to match buggy output.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
