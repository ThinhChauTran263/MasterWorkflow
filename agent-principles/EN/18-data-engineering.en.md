<!-- @principles-v1 @skill-18-data-engineering -->
# 18 — Data Engineering (Data Pipelines & Modeling)
- **Experts & Techniques:** Joe Reis & Matt Housley (*Fundamentals of Data Engineering*: data lifecycle management, data contracts, evolutionary architecture), Maxime Beauchemin (Functional Data Engineering: pure, **idempotent** pipelines, immutable partitions).
- **Core laws:**
  1. **Idempotent & safe backfills:** Rerunning a pipeline multiple times over the same time partition must produce **one exact identical result**, with zero duplicate records.
  2. **Boundary data quality checks (Data Contracts):** Validate schema, nulls, duplicate keys, and value ranges at both input and output before publishing tables downstream.
  3. **Clear layering (Raw → Staging → Mart) & Lineage:** Preserve raw data immutably so logic changes can be reprocessed.
- **Mandatory workflow:** Lock schema & partition key → write idempotent transforms + data quality assertions → test on sample data (including dirty/missing/duplicate rows) → run a 2nd time to prove idempotency.
- **Quality gates:** Run 1 and Run 2 outputs match 100%; all data quality assertions (row count, nulls, uniqueness) pass; stats logged for read/written/skipped rows.
- **Anti-patterns:** Mutating raw tables in place; un-deduplicated `APPEND` causing duplicates on rerun; silently dropping bad records without logging.

## Hard Locks

> Mandatory, self-contained section for file 18 (data engineering). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `18-data-engineering.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 18 #1: Idempotent & safe backfills: reruns produce one exact identical result.
   - 18 #2: Boundary data quality checks (Data Contracts).
   - 18 #3: Clear layering (Raw → Staging → Mart) & Lineage.
   - 18 #4: Quality gates: run 1 and run 2 match 100%; row count, null, and uniqueness checks pass.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 18 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 18 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `18 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `18-data-engineering.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 18), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
