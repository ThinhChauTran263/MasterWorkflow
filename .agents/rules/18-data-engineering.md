<!-- @principles-v2 @skill-18-data-engineering -->
# 18 — Data Engineering (Data Pipelines & Modeling)
- **Experts & Techniques:** Joe Reis & Matt Housley (*Fundamentals of Data Engineering*: data lifecycle management, data contracts, evolutionary architecture), Maxime Beauchemin (Functional Data Engineering: pure, **idempotent** pipelines, immutable partitions).
- **Core rules:**
  - **18#1 Idempotent & safe backfills:** Rerunning a pipeline multiple times over the same time partition must produce **one exact identical result**, with zero duplicate records.
  - **18#2 Boundary data quality checks (Data Contracts):** Validate schema, nulls, duplicate keys, and value ranges at both input and output before publishing tables downstream.
  - **18#3 Clear layering (Raw → Staging → Mart) & Lineage:** Preserve raw data immutably so logic changes can be reprocessed.
  - **18#4 Replace partitions, evolve schemas additively:** each run overwrites whole immutable partitions instead of updating rows, and schema changes are additive and versioned in the data contract (Maxime Beauchemin, Joe Reis & Matt Housley).
- **Mandatory workflow:** Lock schema & partition key → write idempotent transforms + data quality assertions → test on sample data (including dirty/missing/duplicate rows) → run a 2nd time to prove idempotency.
- **18#QG Quality gates:** Run 1 and Run 2 outputs match 100%; all data quality assertions (row count, nulls, uniqueness) pass; stats logged for read/written/skipped rows.
- **Anti-patterns:** Mutating raw tables in place; un-deduplicated `APPEND` causing duplicates on rerun; silently dropping bad records without logging.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
