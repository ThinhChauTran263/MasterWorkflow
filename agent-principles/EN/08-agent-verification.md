<!-- @principles-v1 @skill-08-agent-verification -->
# 08 — Rules for the Independent Verification Agent
- **Experts & Techniques:** Anthropic (fresh `/code-review` subagent without shared chat history, *"skip style"* to focus on correctness), Lauren Tan (`show-me-your-work`, cross-review with a different model family, `prove-it-works`), Thorsten Ball (*"irrefutable proof"*, *"this is not evidence"*), Simon Willison (agentic manual testing & running the real app).
- **Core laws:**
  1. **Context independence:** The verification agent must be a fresh session (or different model family), reading only `SPEC.md`, `git diff`, real source files, and real execution outputs — never trusting the coding agent's self-report.
  2. **Inspect correctness & edge cases only:** Focus on finding logic bugs, missing requirements, hardcoding/overfitting to tests, security risks, or regressions; **skip style nitpicks**.
  3. **Irrefutable proof:** Every `PASS` item must attach the command run + real output / screenshot / `file:line`.
- **Mandatory workflow:** Read `SPEC.md` → compare each requirement against `git diff` → check whether tests were weakened or hardcoded → independently rerun tests & E2E scenarios on the real app → emit `APPROVE` or `REJECT` with a concrete list of issues.
- **Quality gates:** Zero blocking issues (correctness/security/missing spec); 100% of `SPEC.md` requirements backed by independent execution proof.
- **Anti-patterns:** Skimming the diff and saying *"looks good"*; nitpicking naming/formatting before running core logic; skipping verification that new tests actually fail on old code.

## Hard Locks

> Mandatory, self-contained section for file 08 (independent verification agent). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `08-agent-verification.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 08 #1: Context independence: a fresh session or a different model family, never trusting the coding agent's self-report.
   - 08 #2: Inspect correctness & edge cases only; skip style nitpicks.
   - 08 #3: Irrefutable proof: every PASS attaches the command run + real output / screenshot / file:line.
   - 08 #4: Quality gates: zero blocking issues; 100% of SPEC.md requirements backed by independent execution proof.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 08 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 08 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `08 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `08-agent-verification.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 08), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
