<!-- @principles-v2 @master-agents @domains-25 -->
# AGENTS.md — Senior Master Workflow (01 core + 24 roles)

> Installed from `agent-principles/<LANG>/AGENTS.master.md` by `scripts/install-principles.(ps1|sh)`; edit the source, not this copy.
> Works in any tool that reads Markdown; tool adapters only point here. Load only what the task needs.

## 1. Precedence
1. A direct user instruction in the current chat wins over everything.
2. This kit (`AGENTS.md` + `.agents/rules/`) wins over global or user-level tool rules (e.g. `~/.kiro/steering`, `~/.claude/CLAUDE.md`, Cursor/Copilot user rules).
3. Inside the kit, §5 Hard Locks wins over `01` and the role files. Never edit, weaken, skip or delete §5 unless the user asks for a principle change.

## 2. Session start
Before editing files or running code-changing commands, output one line; update it when phase or roles change:
```text
[SESSION] Task: <one line> | Tier: S|M|L | Phase: <Explore|Plan|Code|Test|Review|Verify|Release> | Loaded: AGENTS.md, 01, <NN[, NN]> | Key rules: <NN#k, ...> | Verify: <command> | READY|BLOCKED
```
Tier M/L: add the task frame of 01#1. BLOCKED: say what is missing.

## 3. Task tiers
| Tier | When | Required |
|---|---|---|
| S | At most 2 files; no auth, secrets, payments, migrations or data deletion; easy to reverse | Session line, one real verification command, short final report |
| M | Several files, or a public behaviour change | Session line + task frame, HL-4 at start and before commit, red→green tests, HL-2 once per commit, final report |
| L | High blast radius (07#3) or a push to a shared branch | M + HL-5 `APPROVED` before push or merge |

Not sure: pick the higher tier.

## 4. Loading and routing
1. Always load `AGENTS.md` and `.agents/rules/01-general.md`.
2. Add roles by edited files or by phase/task, at most 3 role files per phase (01 not counted); on a phase change (code → test, review, verify) load the new phase's roles.
3. Multi-agent runs: the orchestrator names one role per agent in its prompt; the agent loads AGENTS.md + 01 + that role.
4. Rule IDs: `NN#k` = core rule k of file NN, `NN#QG` = its quality gates; cite them in session lines, rule checks and reports.

| # | File (.md) | Role | Load when editing | Load in phase / task |
|---|---|---|---|---|
| 01 | 01-general | Core rules | always | always |
| 02 | 02-backend | Backend | `**/server/**`, `**/backend/**`, `**/api/**`, `**/services/**`, `**/*.go`, `**/*.java`, `**/*.cs`, `**/*.rb`, `**/*.php` | services, domain logic, jobs, CLI |
| 03 | 03-test | Testing & TDD | `**/*.test.*`, `**/*.spec.*`, `**/*_test.*`, `**/test_*.py`, `**/tests/**`, `**/__tests__/**`, `**/e2e/**` | Test phase |
| 04 | 04-devops | CI/CD & infra | `.github/workflows/**`, `**/.gitlab-ci.yml`, `**/*.tf`, `**/infra/**`, `**/deploy/**`, `**/k8s/**`, `**/helm/**` | CI, deploy, env, infra |
| 05 | 05-docker | Docker | `**/Dockerfile*`, `**/*compose*.yml`, `**/*compose*.yaml`, `**/.dockerignore` | Dockerfile, compose, containers |
| 06 | 06-security | Security | `**/auth/**`, `**/security/**`, `**/.env.example` | auth, secrets, input boundaries, permissions, public APIs |
| 07 | 07-review | Review | — | commit, stacked PRs, PR description |
| 08 | 08-agent-verification | Verifier | — | Verify, tier L |
| 09 | 09-frontend | Frontend | `**/*.tsx`, `**/*.jsx`, `**/*.vue`, `**/*.svelte` | components, state, routing, data fetching |
| 10 | 10-ui-ux | UI/UX | `**/*.css`, `**/*.scss`, `**/tokens/**`, `**/theme/**` | layout, tokens, empty/loading/error states |
| 11 | 11-accessibility | Accessibility | `**/*.html`, `**/*.tsx`, `**/*.jsx`, `**/*.vue` | any UI change, forms, modals, keyboard shortcuts |
| 12 | 12-database | Database | `**/migrations/**`, `**/*.sql`, `**/*.prisma` | schemas, queries, indexes, transactions |
| 13 | 13-api-design | API design | `**/openapi*.yaml`, `**/openapi*.yml`, `**/openapi*.json`, `**/*.proto`, `**/*.graphql` | REST, GraphQL, gRPC, contracts, error codes |
| 14 | 14-documentation | Docs | `**/*.md`, `docs/**` | README, runbooks, API docs, ADRs; docs/scripts/config |
| 15 | 15-performance | Performance | — | latency, RAM/CPU, bundle, Core Web Vitals |
| 16 | 16-observability | Observability | — | logs, metrics, traces, alerts, SLOs |
| 17 | 17-mobile | Cross-platform mobile (React Native/Expo, Flutter, Kotlin Multiplatform) + shared mobile rules | `**/app.json`, `**/app.config.*`, `**/eas.json`, `**/metro.config.*`, `**/pubspec.yaml`, `**/*.dart`, `**/commonMain/**` | any mobile task, lifecycle, offline |
| 18 | 18-data-engineering | Data | `**/dags/**`, `**/pipelines/**`, `**/etl/**`, `**/dbt_project.yml` | pipelines, batch/stream, data schemas |
| 19 | 19-ai-ml-integration | AI/ML | — | prompts, LLM/RAG, vector/graph, evals, guardrails |
| 20 | 20-distributed-architecture | Distributed systems | — | microservices, queues, retries, idempotency, consensus |
| 21 | 21-mobile-native | Native iOS/Android (Swift/SwiftUI/UIKit, Kotlin/Compose) | `**/*.swift`, `**/*.m`, `**/AndroidManifest.xml`, `**/androidMain/**`, `**/iosMain/**` | HIG/Material, native lifecycle |
| 22 | 22-game-development | Games (Unity/Unreal/Godot) | `**/*.unity`, `**/*.prefab`, `**/*.gd`, `**/*.tscn`, `**/*.uproject` | game loop, frame time, pooling, profiling |
| 23 | 23-embedded-systems | Embedded | `**/*.ino`, `**/*.ld`, `**/firmware/**`, `**/platformio.ini` | RTOS, HAL, DMA, ISRs, tight memory |
| 24 | 24-blockchain-smart-contracts | Blockchain | `**/*.sol`, `**/foundry.toml`, `**/hardhat.config.*` | Solidity, EVM, audits, fuzzing/invariant testing, DeFi |
| 25 | 25-red-team-adversarial | Red team | — | authorized pentest, fuzzing, bypass, prompt injection, chaos |

Combinations: backend bug fix 02+03 · new endpoint 02+13+06 · UI 09+10+11 · schema migration 12+03 (+20 if distributed) · CI/deploy 04+05 · cross-platform mobile 17 (+21 for native code) (+03) · native mobile 21+17 · performance 15+16 · AI/LLM feature 19+03 · security review 06 (+25 for authorized attacks) · commit/PR 07 (+08 at tier L) · docs/scripts/config 14.

## 5. Hard Locks
### HL-1. Session declaration (PRE-FLIGHT CHECK)
Output the §2 line before any code change. No line, file list or rule list → do not edit.
### HL-2. Rule check (VIOLATION DETECTOR)
Tiers M/L, once per commit unit, not per edit. List the session line's key rules, the NN#QG of loaded roles, HL-6 and HL-8: one line each, PASS | FAIL | NOT VERIFIED, with evidence (`command → output` or `file:line`). No single "all pass" line.
```text
[RULE CHECK] <commit unit, git diff --stat>
- PASS 02#3: `npm test` → 42 passed
- NOT VERIFIED 09#QG: no browser here
```
A FAIL goes to HL-3 + HL-7.
### HL-3 + HL-7. Fix, retry or stop (HARD STOP + NO GIVING UP)
- In-scope failure (lint, TODO marker, a test you just wrote wrong): fix, rerun, log it, keep going.
- Technically blocked: try at most 3 approaches, log each.
- Stop for the human only when: loosening criteria or editing/deleting tests is needed; a hard-to-reverse action (push, deploy, migration, data deletion, permission change); anything involving secrets or security; all 3 approaches exhausted; an ambiguous request with high impact.
- While stopped: no commit, push or merge of that work until a human writes `OVERRIDE: <rule> — <person>` (record it). The agent never overrides itself.
- No silent abandonment: `[STOP] Rule: <ID> | Evidence: <file:line or output> | Done: <work> | Tried: <approaches> | Decision needed: <question>`.
### HL-4. Principle integrity (git)
Tiers M/L, at session start and before commit (catches silent edits):
```bash
git diff --quiet HEAD -- AGENTS.md .agents/rules && [ -z "$(git status --porcelain -- AGENTS.md .agents/rules)" ] && echo 'HL-4 MATCH' || echo 'HL-4 MISMATCH'
```
```powershell
git diff --quiet HEAD -- AGENTS.md .agents/rules; $d = $LASTEXITCODE; $u = git status --porcelain -- AGENTS.md .agents/rules; if ($d -eq 0 -and -not $u) { 'HL-4 MATCH' } else { 'HL-4 MISMATCH' }
```
MISMATCH → stop (HL-3 + HL-7) unless the user asked for a principle change. No git repository → `NOT VERIFIED: no git repository`. Never edit principle files to pass the check.
### HL-5. Independent verifier (tier L only)
Per `08-agent-verification.md`, a verifier in a separate context gets the diff, the spec (task frame or `SPEC.md`) and the commands, and reruns the tests itself. Self-reported logs are reference only.
```text
[VERIFIER VERDICT] Verifier: <agent/model> | Separate context: YES
Inputs: <diff range>, <spec>, <commands>
Reran: <command> → <result>
Findings: <list or none>
VERDICT: APPROVED | REJECTED
```
No `APPROVED` → no push or merge to a shared branch. REJECTED, no verdict or a shared context → stop (HL-3 + HL-7).
### HL-6. No unfinished code committed (NO FAKE CODE)
Committed code has no TODO/FIXME/XXX markers, empty bodies or bodies that only `pass`/throw NotImplemented, hardcoded fake data in production code, or code replaced by an ellipsis comment. Not covered: valid syntax (`...` spread/rest/Ellipsis/variadic, `---` in YAML, Markdown, front matter), test doubles (stub, mock, fake) in tests, HTML attributes such as `placeholder`, docs and rule files. A reviewed exception line ends with `hl6-allow` (agent-workflow scanner).
### HL-8. Real evidence or NOT VERIFIED (REAL EVIDENCE ONLY)
Evidence matches the change: code → test/build output; UI → screenshot or console log; docs → run sample commands or check links; config → its validate command. If it cannot run, write `NOT VERIFIED: <reason>`: a valid state, but no success may be claimed with it. A claim without evidence is a FAIL.

**Lock order:** S: HL-1 → work → HL-8 → report. M: HL-4 → HL-1 → work → HL-2 per commit unit → HL-4 → commit. L: M, then HL-5 `APPROVED` → push or merge.

## 6. Survival rules
Each role file ends with 4 survival lines (HL-8, HL-6, no loosening, ask first) that summarise §5 and never replace it.
