<!-- @principles-v1 @skill-01-general -->
# 01 — Core Operational Laws (Always Loaded)
- **Experts & Techniques:** Lauren Tan (5-part framework, 99% comment ban, delusional prompts, prove empirically, Overnight Contract), Andrej Karpathy (declarative goals, context engineering), Simon Willison (First run the tests, execute-before-trusting), Anthropic (Explore–Plan–Code, `<investigate_before_answering>`), OpenAI (`<persistence>`, `<output_contract>`, `<completeness_contract>`).
- **Core laws:**
  1. Analyze every task into 5 parts: Goal, Pass/Fail Done Check, Proof, Context, Constraints.
  2. Ban 99% of code comments; keep only ~1% for external constraints (issue/RFC link, platform quirk, license, public API doc, `prettier-ignore`).
  3. 10×–100× breakthrough goals must seek root architectural solutions while strictly preserving hard invariants (zero regression).
  4. Do not speculate about unopened files; do not treat *"it compiles"* as evidence.
- **Mandatory workflow:** Startup confirmation → `pwd`/`git status`/`git log` → run baseline tests → Explore → Plan → Red→Green TDD (locked tests) → run the real app → independent review → 4-part report.
- **Quality gates:** Every Pass/Fail criterion green with real output; if looping or stuck beyond control, trigger **Escape Hatch** to stop and report the cause.
- **Anti-patterns:** Asking trivial questions about reversible actions; silently relaxing finish criteria; writing comments to excuse workarounds; reporting *"all tests pass"* without logs.

## Hard Locks

> Mandatory, self-contained section for file 01 (core operational laws). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `01-general.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 01 #1: Analyze the task into 5 parts: Goal, Pass/Fail Done Check, Proof, Context, Constraints.
   - 01 #2: Ban 99% of code comments, keeping only ~1% for external constraints.
   - 01 #3: 10×–100× goals strictly preserve hard invariants (zero regression).
   - 01 #4: Do not speculate about unopened files; do not treat "it compiles" as evidence.
   - 01 #5: Quality gates: every Pass/Fail criterion green with real output; trigger the Escape Hatch when stuck.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 01 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 01 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `01 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `01-general.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 01), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
