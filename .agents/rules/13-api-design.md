<!-- @principles-v2 @skill-13-api-design -->
# 13 — API Design (REST / GraphQL / gRPC)
- **Experts & Techniques:** Roy Fielding (consistent resource-oriented REST & HTTP semantics), Phil Sturgeon (contract-first APIs, non-breaking versioning, standardized errors RFC 9457), Lee Byron (non-breaking GraphQL schema evolution, strict typing).
- **Core rules:**
  - **13#1 Contract-first & Consistent:** Explicitly define request/response schemas (OpenAPI / GraphQL / Protobuf); keep naming, timestamps (ISO-8601 UTC), and pagination structure uniform across the system.
  - **13#2 Backward Compatibility:** Add only optional fields; deprecate old fields on a schedule before removal.
  - **13#3 Idempotency & Standard Error Codes:** Support idempotency keys on critical writes (orders, payments); return proper HTTP status codes with machine-readable error bodies.
  - **13#4 HTTP semantics and Problem Details:** model resources as nouns and use methods by their semantics (GET safe, PUT/DELETE idempotent); error bodies follow RFC 9457 Problem Details (Roy Fielding, Phil Sturgeon).
- **Mandatory workflow:** Lock schema contract → write contract/integration tests (happy path + 400/401/403/404/409/429) → implement handler → verify with real requests (`curl`/test client).
- **13#QG Quality gates:** Schema matches implementation 100%; no internal DB structure leaked into payloads; payload size limits and pagination enforced on all list endpoints.
- **Anti-patterns:** Returning HTTP `200 OK` with `{ "error": true }`; mutating data via `GET`; returning entire tables without `limit`/cursor; changing field types in use without versioning.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
