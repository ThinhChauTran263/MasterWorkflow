<!-- @principles-v2 @skill-12-database -->
# 12 — Databases, Schemas & Migrations
- **Experts & Techniques:** Martin Kleppmann (*Designing Data-Intensive Applications*: data integrity, transactions, isolation, access modeling), Markus Winand (*Use The Index, Luke!*: composite index column order, reading `EXPLAIN` plans).
- **Core rules:**
  - **12#1 Safe, backward-compatible migrations (Expand & Contract):** Never directly rename/drop columns in a way that crashes running app versions; add new columns/tables first, backfill, then drop old columns in a later step.
  - **12#2 Invariants live in the DB:** Foreign keys, `NOT NULL`, `UNIQUE`, and `CHECK` constraints must be enforced at the schema layer rather than trusting application code alone.
  - **12#3 Zero N+1 queries & indexed hot queries:** Inspect query plans against realistic data volume before finalizing.
  - **12#4 Transactions and isolation on purpose:** wrap coupled writes in one transaction and choose the isolation level for the anomaly you must prevent (lost update, write skew) (Martin Kleppmann).
  - **12#5 Index for the query:** order composite index columns by the query's equality filters first, then range or sort columns, and confirm with `EXPLAIN` (Markus Winand).
- **Mandatory workflow:** Design schema + constraints → write migration with clear rollback/forward path → run migration on a real test DB → check `EXPLAIN` on primary queries → write integration tests for transactions & constraints.
- **12#QG Quality gates:** Migration runs cleanly from scratch and on sample data; zero N+1 queries on main flows; data integrity holds when mid-transaction errors occur.
- **Anti-patterns:** Unpaginated `SELECT *` on large tables; table-locking migrations on production without flagging blast radius; omitting transactions across coupled writes.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
