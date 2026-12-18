<!-- @principles-v1 @skill-13-api-design -->
# 13 — API Design (REST / GraphQL / gRPC)
- **Experts & Techniques:** Roy Fielding (consistent resource-oriented REST & HTTP semantics), Phil Sturgeon (contract-first APIs, non-breaking versioning, standardized errors RFC 9457), Lee Byron (non-breaking GraphQL schema evolution, strict typing).
- **Core laws:**
  1. **Contract-first & Consistent:** Explicitly define request/response schemas (OpenAPI / GraphQL / Protobuf); keep naming, timestamps (ISO-8601 UTC), and pagination structure uniform across the system.
  2. **Backward Compatibility:** Add only optional fields; deprecate old fields on a schedule before removal.
  3. **Idempotency & Standard Error Codes:** Support idempotency keys on critical writes (orders, payments); return proper HTTP status codes with machine-readable error bodies.
- **Mandatory workflow:** Lock schema contract → write contract/integration tests (happy path + 400/401/403/404/409/429) → implement handler → verify with real requests (`curl`/test client).
- **Quality gates:** Schema matches implementation 100%; no internal DB structure leaked into payloads; payload size limits and pagination enforced on all list endpoints.
- **Anti-patterns:** Returning HTTP `200 OK` with `{ "error": true }`; mutating data via `GET`; returning entire tables without `limit`/cursor; changing field types in use without versioning.

## Hard Locks

> Mandatory, self-contained section for file 13 (API design). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `13-api-design.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 13 #1: Contract-first & consistent: explicit schemas, ISO-8601 UTC, uniform pagination.
   - 13 #2: Backward Compatibility.
   - 13 #3: Idempotency keys for critical writes; proper HTTP status and machine-readable error codes.
   - 13 #4: Quality gates: schema matches implementation 100%; no internal DB structure leaked; payload limits and pagination.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 13 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 13 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `13 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `13-api-design.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 13), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
