<!-- @principles-v1 @skill-07-review -->
# 07 — PR & Code Review Standards
- **Experts & Techniques:** Gergely Orosz (smaller PRs to relieve code review bottlenecks, blast-radius-tiered review), Addy Osmani (100% ownership of AI-written code — never commit what you cannot explain), Kent Beck (separating `structural` vs `behavioral` commits), Boris Cherny (lock Plan first, run `code-simplifier` / review before PR).
- **Core laws:**
  1. **Stacked Narrow PRs:** Each PR contains only 1 logical unit, targeting **< 40 meaningful changed lines** (excluding auto-generated files/fixtures).
  2. **Surgical Changes:** Every line in `git diff` must trace directly to the request; do not casually reformat unrelated files.
  3. **Blast Radius Classification:** Clearly mark Low / Medium / High (core files, auth, payments, DB migrations require thorough human review).
- **Mandatory workflow:** Run `git diff --stat` to self-check change size → inspect every diff line (strip dead code, comments violating the 99% ban, debug logs) → fill all 5 PR contract sections (Why, What, Blast Radius, Verification Evidence, Rollback).
- **Quality gates:** Clean diff, green CI, PR description contains real execution evidence, commits separate structure from behavior.
- **Anti-patterns:** Thousand-line PRs bundling multiple features; empty PR descriptions or just *"fix bug"*; pushing unread generated code for someone else to find bugs in.

## Hard Locks

> Mandatory, self-contained section for file 07 (PRs & Code Review). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `07-review.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 07 #1: Stacked Narrow PRs: each PR is 1 logical unit, targeting < 40 meaningful changed lines.
   - 07 #2: Surgical Changes: every line in git diff traces directly to the request.
   - 07 #3: Blast Radius classification: Low / Medium / High.
   - 07 #4: Quality gates: clean diff, green CI, PR description contains real execution evidence, commits separate structure from behavior.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 07 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 07 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `07 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `07-review.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 07), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
