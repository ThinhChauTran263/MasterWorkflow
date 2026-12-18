<!-- @principles-v1 @skill-12-database -->
# 12 — Databases, Schemas & Migrations
- **Experts & Techniques:** Martin Kleppmann (*Designing Data-Intensive Applications*: data integrity, transactions, isolation, access modeling), Markus Winand (*Use The Index, Luke!*: composite index column order, reading `EXPLAIN` plans).
- **Core laws:**
  1. **Safe, backward-compatible migrations (Expand & Contract):** Never directly rename/drop columns in a way that crashes running app versions; add new columns/tables first, backfill, then drop old columns in a later step.
  2. **Invariants live in the DB:** Foreign keys, `NOT NULL`, `UNIQUE`, and `CHECK` constraints must be enforced at the schema layer rather than trusting application code alone.
  3. **Zero N+1 queries & indexed hot queries:** Inspect query plans against realistic data volume before finalizing.
- **Mandatory workflow:** Design schema + constraints → write migration with clear rollback/forward path → run migration on a real test DB → check `EXPLAIN` on primary queries → write integration tests for transactions & constraints.
- **Quality gates:** Migration runs cleanly from scratch and on sample data; zero N+1 queries on main flows; data integrity holds when mid-transaction errors occur.
- **Anti-patterns:** Unpaginated `SELECT *` on large tables; table-locking migrations on production without flagging blast radius; omitting transactions across coupled writes.

## Hard Locks

> Mandatory, self-contained section for file 12 (databases & migrations). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `12-database.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 12 #1: Safe, backward-compatible migrations (Expand & Contract).
   - 12 #2: Invariants live in the DB: foreign keys, NOT NULL, UNIQUE, CHECK enforced at the schema layer.
   - 12 #3: Zero N+1 queries & indexed hot queries.
   - 12 #4: Quality gates: migrations run cleanly from scratch and on sample data; data integrity holds when mid-transaction errors occur.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 12 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 12 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `12 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `12-database.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 12), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
