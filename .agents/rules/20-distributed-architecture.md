<!-- @principles-v2 @skill-20-distributed-architecture -->
# 20 — Distributed Systems Architecture
- **Experts & Techniques:** Gregor Hohpe (*Enterprise Integration Patterns*: async messaging, message queues, dead-letter queues, idempotent receivers), Sam Newman (*Building Microservices*: tight domain boundaries, splitting services only on real need, independent deployment).
- **Core rules:**
  - **20#1 Design for failure at any moment:** Networks can always slow down, drop, or duplicate packets — every inter-service call needs **timeouts, retries with exponential backoff + jitter, circuit breakers**, and **idempotency**.
  - **20#2 Clear boundaries & Modular Monolith first:** Do not split into microservices prematurely without clear domain boundaries and scaling/team needs; never share DB tables directly across services.
  - **20#3 Right-sized consistency:** Distinguish where strong consistency is required vs eventual consistency (Outbox pattern, sagas, dead-letter queues so events are never lost).
  - **20#4 Independent deployability:** each service deploys on its own without lockstep releases, and its contract changes stay backward compatible (Sam Newman).
- **Mandatory workflow:** Map data flow & single points of failure (SPOFs) → define communication contracts and retry/idempotency policies → write tests simulating network failure, timeouts, and duplicate messages → record ADRs for architectural trade-offs.
- **20#QG Quality gates:** Zero network calls missing timeouts; consumers processing the same message twice produce zero duplicate side effects; failure of a secondary service does not cascade-crash the whole system.
- **Anti-patterns:** Deep synchronous call chains A→B→C→D without timeouts/circuit breakers; immediate retries without backoff causing retry storms; splitting microservices while still tightly locking a shared database.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
