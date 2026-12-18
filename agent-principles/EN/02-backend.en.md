<!-- @principles-v1 @skill-02-backend -->
# 02 — Backend Code & Architecture
- **Experts & Techniques:** John Ousterhout (Deep Modules: simple interface hiding complex logic), Martin Fowler (disciplined Refactoring, separating domain logic from infrastructure), Armin Ronacher (Write Simple Code, permission checks right at the call site, fail fast never hang).
- **Core laws:**
  1. Prefer **deep modules**: few parameters, minimal leakage of internal details, clear contracts.
  2. Separate pure business logic (domain) from I/O (DB, HTTP, filesystem) for fast testing independent of infrastructure.
  3. Explicit dependencies; minimal state and side effects; check authorization/validation right at the boundary.
  4. Be conservative when adding new dependencies; prefer clear pure functions over deep inheritance.
- **Mandatory workflow:** Read repo conventions → define module boundaries & data types/invariants → write behavior tests first → implement minimally → check error handling and timeouts.
- **Quality gates:** Zero compiler/linter/typecheck warnings; every error path (timeout, null, invalid input) returns structured error codes and never hangs the process.
- **Anti-patterns:** Creating single-use interfaces/factories; swallowing exceptions silently; stuffing business logic into controllers or hard-to-trace SQL triggers; mixing structural refactoring with behavioral changes.

## Hard Locks

> Mandatory, self-contained section for file 02 (backend code & architecture). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `02-backend.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 02 #1: Deep modules: few parameters, minimal leakage of internal details, clear contracts.
   - 02 #2: Separate pure business logic (domain) from I/O (DB, HTTP, filesystem).
   - 02 #3: Explicit dependencies; check authorization/validation right at the boundary.
   - 02 #4: Be conservative when adding new dependencies; prefer clear pure functions.
   - 02 #5: Quality gates: zero compiler/linter/typecheck warnings; every error path returns structured error codes and never hangs.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 02 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 02 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `02 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `02-backend.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 02), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
