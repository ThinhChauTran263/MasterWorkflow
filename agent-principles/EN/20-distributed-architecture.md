<!-- @principles-v1 @skill-20-distributed-architecture -->
# 20 — Distributed Systems Architecture
- **Experts & Techniques:** Gregor Hohpe (*Enterprise Integration Patterns*: async messaging, message queues, dead-letter queues, idempotent receivers), Sam Newman (*Building Microservices*: tight domain boundaries, splitting services only on real need, independent deployment).
- **Core laws:**
  1. **Design for failure at any moment:** Networks can always slow down, drop, or duplicate packets — every inter-service call needs **timeouts, retries with exponential backoff + jitter, circuit breakers**, and **idempotency**.
  2. **Clear boundaries & Modular Monolith first:** Do not split into microservices prematurely without clear domain boundaries and scaling/team needs; never share DB tables directly across services.
  3. **Right-sized consistency:** Distinguish where strong consistency is required vs eventual consistency (Outbox pattern, sagas, dead-letter queues so events are never lost).
- **Mandatory workflow:** Map data flow & single points of failure (SPOFs) → define communication contracts and retry/idempotency policies → write tests simulating network failure, timeouts, and duplicate messages → record ADRs for architectural trade-offs.
- **Quality gates:** Zero network calls missing timeouts; consumers processing the same message twice produce zero duplicate side effects; failure of a secondary service does not cascade-crash the whole system.
- **Anti-patterns:** Deep synchronous call chains A→B→C→D without timeouts/circuit breakers; immediate retries without backoff causing retry storms; splitting microservices while still tightly locking a shared database.

## Hard Locks

> Mandatory, self-contained section for file 20 (distributed systems architecture). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `20-distributed-architecture.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 20 #1: Design for failure: timeouts, retries with exponential backoff + jitter, circuit breakers, idempotency.
   - 20 #2: Clear boundaries & Modular Monolith first; never share DB tables directly across services.
   - 20 #3: Right-sized consistency: Outbox, sagas, dead-letter queues.
   - 20 #4: Quality gates: zero network calls missing timeouts; consumers processing a message twice produce no duplicate side effects.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 20 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 20 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `20 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `20-distributed-architecture.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 20), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
