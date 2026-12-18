<!-- @principles-v1 @skill-04-devops -->
# 04 — CI/CD, Pipeline & Infrastructure
- **Experts & Techniques:** DHH / 37signals (simple, self-reliant infrastructure, avoiding unnecessary complexity), Gene Kim & Jez Humble (Continuous Delivery, repeatable deployment pipelines, fast feedback), Mitchell Hashimoto (Harness Engineering: permanently blocking recurring agent mistakes via scripts/CI).
- **Core laws:**
  1. Every build, test, lint, and deploy step must run via **1 identical repeatable command** between local machine and CI.
  2. Shift quality gates left: fast checks run pre-commit/early CI, heavy checks run before merge.
  3. Separate environment configuration from code (env vars / secrets manager); every deployment must have an immediate rollback path.
- **Mandatory workflow:** Inspect current CI workflows → add/update automated checks → test locally before pushing → verify green pipeline on PR.
- **Quality gates:** Deterministic pipeline (no manual state dependencies); lockfile pins versions; PR size check and branch protection (`CODEOWNERS` + required checks) in place.
- **Anti-patterns:** Editing config directly on servers (*ClickOps*); hardcoding personal machine paths or secrets into workflows; disabling CI steps just to merge faster.

## Hard Locks

> Mandatory, self-contained section for file 04 (CI/CD, pipelines & infrastructure). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `04-devops.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 04 #1: Build, test, lint, and deploy run via 1 identical repeatable command between local and CI.
   - 04 #2: Shift-left: fast checks run early, heavy checks run before merge.
   - 04 #3: Separate environment configuration from code; every deployment has an immediate rollback path.
   - 04 #4: Quality gates: deterministic pipeline; lockfile pins versions; branch protection (CODEOWNERS + required checks).
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 04 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 04 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `04 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `04-devops.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 04), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
