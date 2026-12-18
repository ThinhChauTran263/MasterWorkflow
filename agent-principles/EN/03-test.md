<!-- @principles-v1 @skill-03-test -->
# 03 — Testing & TDD
- **Experts & Techniques:** Kent Beck (Canon TDD Red→Green→Refactor, Tidy First, ban on cheating by deleting tests), Martin Fowler (Test Pyramid, Sociable vs Solitary tests), Gerard Meszaros (xUnit Test Patterns: Arrange–Act–Assert, clear roles for stub/mock/fake), Lisa Crispin (Agile Testing Quadrants, continuous functional & non-functional testing).
- **Core laws:**
  1. **Locked tests:** Strictly forbidden to delete, skip, or weaken tests to force broken code to pass.
  2. Tests assert **observable behavior from requirements**, not tightly coupled internal implementation details.
  3. Follow the pyramid: many ultra-fast unit tests, sufficient integration tests at real boundaries (DB/API), few but solid E2E tests for core flows.
  4. Every fixed bug must have 1 regression test reproducing the bug before the fix.
- **Mandatory workflow:** Run existing suite → write the simplest test describing the spec → confirm **FAIL (Red)** → minimal code to **PASS (Green)** → refactor while green → check edge cases (empty, boundary, duplicate, network error).
- **Quality gates:** 100% tests green, repeatable with no flakiness, zero warnings; evidence of failing-before → passing-after logs.
- **Anti-patterns:** Over-mocking to the point where tests only test the mocks themselves; tests depending on execution order or unfixed system clocks; editing assertions to match buggy output.

## Hard Locks

> Mandatory, self-contained section for file 03 (testing & TDD). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `03-test.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 03 #1: Locked tests: do not delete, skip, or weaken tests to force broken code to pass.
   - 03 #2: Tests assert observable behavior from requirements, not implementation details.
   - 03 #3: Follow the test pyramid: many unit, sufficient integration, few core-flow E2E.
   - 03 #4: Every fixed bug has 1 regression test reproducing the bug before the fix.
   - 03 #5: Quality gates: 100% tests green, no flakiness, no warnings; failing-before → passing-after logs.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 03 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 03 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `03 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `03-test.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 03), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
