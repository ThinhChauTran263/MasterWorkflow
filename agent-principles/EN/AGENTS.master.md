<!-- @principles-v1 @master-agents @domains-25 -->
# AGENTS.en.md — AI Agent Operational Principles Map (25 Domains)

> **Scope:** Drop into the root directory of **any project**. Read this file first to keep the context window lean.
> **Mandatory startup confirmation:** Before editing any file or running code-changing commands, output this exact line:
> `Confirmed: Read AGENTS.en.md | Current phase: <phase name> | Loaded: 01-general.en.md + <child file>.`

## Principles Loading Workflow (Progressive Disclosure)
1. Read `AGENTS.en.md` first, then **always load `.agents/rules/01-general.en.md`**.
2. Identify the current work phase/domain and **open only the relevant child files** in the table below.
3. When switching phases (for example, from coding to testing, Docker, review, or verification), load the child file for the new phase.

## Routing Table of 25 Child Files (`.agents/rules/`)

| # | Child file | Domain covered | When mandatory to open |
| :-: | :--- | :--- | :--- |
| 01 | `01-general.en.md` | Core operational laws | **Always open at the start of every session** |
| 02 | `02-backend.en.md` | Backend Code & Architecture | Writing/editing services, domain logic, jobs, CLI |
| 03 | `03-test.en.md` | Testing & TDD | Writing/editing unit, integration, E2E tests |
| 04 | `04-devops.en.md` | CI/CD, Pipeline & Infrastructure | Editing CI workflows, deploy, env, infra |
| 05 | `05-docker.en.md` | Docker & Containers | Writing/editing Dockerfile, compose, containers |
| 06 | `06-security.en.md` | Security by Design | Auth, secrets, input boundaries, permissions, public APIs |
| 07 | `07-review.en.md` | PR & Code Review | Creating commits, splitting stacked PRs, writing PR descriptions |
| 08 | `08-agent-verification.en.md` | Independent Verification Agent | Running another subagent/model to verify results before finalizing |
| 09 | `09-frontend.en.md` | Frontend & UI Architecture | Components, state, routing, data fetching |
| 10 | `10-ui-ux.en.md` | UI/UX Design & Design Systems | Layout, tokens, empty/loading/error states |
| 11 | `11-accessibility.en.md` | Accessibility (a11y) | Any UI change, forms, modals, keyboard shortcuts |
| 12 | `12-database.en.md` | Databases & Migrations | Schemas, queries, indexes, transactions, migrations |
| 13 | `13-api-design.en.md` | API Design | REST, GraphQL, gRPC, schema contracts, error codes |
| 14 | `14-documentation.en.md` | Technical Documentation & ADRs | README, runbooks, API docs, architecture ADRs |
| 15 | `15-performance.en.md` | Performance & Optimization | Optimizing latency, RAM/CPU, bundles, Core Web Vitals |
| 16 | `16-observability.en.md` | Logging, Metrics, Tracing & SRE | Structured logs, metrics, traces, alerts, SLOs |
| 17 | `17-mobile.en.md` | Mobile Development (Android/iOS) | Android/iOS/cross-platform apps, lifecycle, offline |
| 18 | `18-data-engineering.en.md` | Data Engineering (ETL/Pipelines) | Data pipelines, batch/stream, data schemas |
| 19 | `19-ai-ml-integration.en.md` | AI/ML Integration, RAG & Evals | Prompts, LLM/RAG, vector/graph, evals, guardrails |
| 20 | `20-distributed-architecture.en.md` | Distributed Systems Architecture | Microservices, queues, retries, idempotency, consensus |
| 21 | `21-mobile-native.en.md` | Native Mobile Development (iOS/Android) | iOS apps (Swift/SwiftUI/UIKit), Android (Kotlin/Compose), HIG/Material, lifecycle |
| 22 | `22-game-development.en.md` | Game Development (Unity/Unreal/Godot) | Gameplay, game loop, frame time, object pooling, engine profiling |
| 23 | `23-embedded-systems.en.md` | Embedded Systems (Firmware/RTOS/Microcontrollers) | Firmware, RTOS, HAL, DMA, interrupts/ISRs, memory-constrained systems |
| 24 | `24-blockchain-smart-contracts.en.md` | Blockchain & Smart Contracts | Solidity, EVM, security auditing, formal verification, DeFi safety |
| 25 | `25-red-team-adversarial.en.md` | Red Team & Adversarial Security Testing | Red teaming, penetration testing, fuzzing, bypass testing, prompt injection, chaos/fault injection |

## Hard Locks

> **Mandatory for every session and every principle file:** The 8 Hard Lock mechanisms below are the standard specification with the highest authority. The agent **MUST NOT** edit, weaken, ignore, or delete this section. Each child file `01`..`25` also contains a concise, self-contained version of these 8 mechanisms; if there is any difference, the version in `AGENTS.en.md` takes precedence.

### HL-1. PRE-FLIGHT CHECK
Before **any** code change, the agent **MUST** output the exact list of principle files it read and the specific rules from those files that apply to the current task.
Mandatory output format:
```text
[PRE-FLIGHT CHECK]
Task: <short description of the current task>
Principle files read:
- AGENTS.en.md (SHA-256: <hash>)
- .agents/rules/01-general.en.md (SHA-256: <hash>)
- .agents/rules/<relevant child file>.en.md (SHA-256: <hash>)
Applicable rules:
- AGENTS.en.md §HL-1..HL-8: Hard Locks
- 01-general.en.md §Core laws #<n>: <rule excerpt>
- <child file>.en.md §Core laws #<n>: <rule excerpt>
Result: READY | BLOCKED
```
If the list of files or the list of applicable rules is missing → the agent **MUST NOT** change code.

### HL-2. VIOLATION DETECTOR
After **every** diff, the agent **MUST** self-scan the diff against each applicable rule and explicitly output `PASS` or `FAIL` for **each** rule (with evidence) before proceeding.
Mandatory output format:
```text
[VIOLATION DETECTOR] diff #<n> (<short git diff --stat>)
- [PASS] <file> §<rule>: <evidence: command + real output / file:line>
- [FAIL] <file> §<rule>: <violation evidence: file:line + content>
- [...] Quality gates of <child file>: PASS | FAIL — <evidence>
Total: <PASS count>/<total rules> PASS — Conclusion: ALL PASS | VIOLATION
```
Merging results into a single "all pass" line is forbidden; proceeding without outputting the result for each rule is forbidden.

### HL-3. HARD STOP
If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated and wait for explicit human override.
Mandatory output format:
```text
[HARD STOP]
Rule violated: <file> §<rule>
Evidence: <file:line / output>
Status: commit=BLOCKED | push=BLOCKED | merge=BLOCKED
Waiting for explicit human override. The agent must not continue on its own.
```
Only when a human replies with an explicit override (for example `OVERRIDE: <rule> — <approving person>`) may the agent continue, and it must record that override in the report. The agent must not grant an override to itself.

### HL-4. Principle File Checksum/Hash
Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file at **session start**, and re-verify it **before commit**, so the agent cannot silently edit, weaken, or ignore any principle file.
Session-start command (write the result to `.agents/locks/principles.en.sha256`):
```bash
mkdir -p .agents/locks && sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256
```
Verification command before commit:
```bash
sha256sum -c .agents/locks/principles.en.sha256
```
Mandatory log format:
```text
[CHECKSUM] session start | before commit
- AGENTS.en.md: <sha256 at session start> | <sha256 before commit> | MATCH | MISMATCH
- .agents/rules/01-general.en.md: <sha256 at session start> | <sha256 before commit> | MATCH | MISMATCH
- .agents/rules/<loaded child file>.en.md: <sha256 at session start> | <sha256 before commit> | MATCH | MISMATCH
```
Any `MISMATCH` or missing hash = `FAIL` → HARD STOP. The agent **MUST NOT** edit principle files or the hash file during the session to make the hash match again, unless a human explicitly requests a change to the principles.

### HL-5. Independent Verifier Agent Contract
Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log, the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict.
Mandatory inputs handed to the verifier:
- `git diff` and `git status`
- the `[PRE-FLIGHT CHECK]` log
- the rule-by-rule `[VIOLATION DETECTOR]` log
- the `[CHECKSUM]` log at session start and before commit
- the real test/command output
Mandatory verdict:
```text
[INDEPENDENT VERIFIER VERDICT]
Verifier: <agent/model name> | Separate context: YES | NO
Diff inspected: YES | NO
Rules: ALL PASS | FAIL REMAINS (<list>)
Checksum: MATCH | MISMATCH
Real tests: <command + output summary>
VERDICT: APPROVED | REJECTED
```
Without an explicit `APPROVED` → `git push` is forbidden. `REJECTED`, a missing verdict, or a verifier that shares context with the coding agent → HARD STOP.

### HL-6. NO FAKE CODE / NO HASH CODE
The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.

### HL-7. NO GIVING UP
The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress clearly, never just quit. It may halt only after proving a hard blocker outside its control and reporting every approach attempted.

### HL-8. REAL EVIDENCE ONLY
The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots, or real verification command output); any claim without proof is a `FAIL` violation → HARD STOP.

**Mandatory lock order:** Checksum at session start (HL-4) → PRE-FLIGHT CHECK (HL-1) → work; after every diff: VIOLATION DETECTOR (HL-2) → if any `FAIL`, HARD STOP (HL-3) → re-verify Checksum before commit (HL-4) → commit only when every rule is `PASS` → Independent Verifier `APPROVED` (HL-5) → only then is `git push` allowed.
