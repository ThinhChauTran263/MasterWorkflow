# Principles mapping: old files (baseline f2fdb39) to the new kit

This table lists every item of the old English principle files at baseline commit `f2fdb39` (`agent-principles/EN/*.en.md`, master `AGENTS.en.md`, `prompt-template.en.md`) and where it lives now in `agent-principles/EN/`. File names in **New location** are the new source names; the root install (`AGENTS.md`, `.agents/rules/`) is a copy of them. `AGENTS.md` means `agent-principles/EN/AGENTS.master.md`.

Rerun the check:

```bash
python scripts/principles-report.py check-mapping --rev f2fdb39 docs/principles-mapping.md
```

It fails when an old item is missing or listed twice, a New location is empty, a Status is invalid, or a cited rule ID (`NN#k`, `NN#QG`, `HL-n`) does not exist in `agent-principles/EN`. `bash scripts/check-kit.sh` runs it too.

Status values: **kept** (text present unchanged, possibly with new text added), **reworded** (same idea, new wording or a settled decision changed the mechanism), **merged** (combined with another item), **moved** (same text, other place), **split** (spread over several places). No item is dropped.

## Item counts

| Lang | expert | core | workflow | quality-gate | anti-pattern | relation | hard-locks-copy | scope | confirmation | loading-step | routing-row | hl-intro | hard-lock | lock-order | prompt-section | total |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| EN | 74 | 86 | 25 | 75 | 95 | 1 | 25 | 1 | 1 | 3 | 25 | 1 | 8 | 1 | 6 | 427 |
| VN | 74 | 86 | 25 | 75 | 95 | 1 | 25 | 1 | 1 | 3 | 25 | 1 | 8 | 1 | 6 | 427 |

The Vietnamese baseline (`agent-principles/VN` at `f2fdb39`) mirrors the English one: same counts and the same 427 IDs, so this table covers both. The new VN files are line-by-line translations of the new EN files with the same rule IDs (checked by `scripts/verify-principle-tags.sh agent-principles`).

Source: `python scripts/principles-report.py inventory --rev f2fdb39`.

## Load size

Typical load = master + `01-general` + one role (`02-backend`). Output of `python scripts/principles-report.py sizes --rev f2fdb39` (line endings normalized to LF):

| Lang | When | Files | Chars | UTF-8 bytes | Tokens (estimate, no tokenizer: chars/4) |
|---|---|---|---|---|---|
| EN | before | AGENTS.en.md, 01-general.en.md, 02-backend.en.md | 19786 | 19890 | 4946 |
| EN | after | AGENTS.master.md, 01-general.md, 02-backend.md | 15199 | 15326 | 3800 |
| VN | before | AGENTS.md, 01-general.md, 02-backend.md | 19492 | 23183 | 4873 |
| VN | after | AGENTS.master.md, 01-general.md, 02-backend.md | 15329 | 17707 | 3833 |

EN: 23% fewer characters (19786 → 15199). VN: 21% fewer (19492 → 15329). Most of the saving is the 25 copied Hard Locks blocks, now one spec in `AGENTS.md` §5 plus 4 survival lines per role file. Token numbers are estimates: no tokenizer is installed.

## Mapping table

| Old ID | Type | Old text | New location | Status |
|---|---|---|---|---|
| 01.E1 | expert | Lauren Tan (5-part framework, 99% comment ban, delusional prompts, prove empirically, Overnight Contract) | 01-general.md §Experts & Techniques (ideas also named inline in 01#1-01#6, workflow, Final report) | kept |
| 01.E2 | expert | Andrej Karpathy (declarative goals, context engineering) | 01-general.md §Experts & Techniques (ideas also named inline in 01#1-01#6, workflow, Final report) | kept |
| 01.E3 | expert | Simon Willison (First run the tests, execute-before-trusting) | 01-general.md §Experts & Techniques (ideas also named inline in 01#1-01#6, workflow, Final report) | kept |
| 01.E4 | expert | Anthropic (Explore–Plan–Code, `<investigate_before_answering>`) | 01-general.md §Experts & Techniques (ideas also named inline in 01#1-01#6, workflow, Final report) | kept |
| 01.E5 | expert | OpenAI (`<persistence>`, `<output_contract>`, `<completeness_contract>`) | 01-general.md §Experts & Techniques (ideas also named inline in 01#1-01#6, workflow, Final report) | kept |
| 01#1 | core | Analyze every task into 5 parts: Goal, Pass/Fail Done Check, Proof, Context, Constraints. | 01-general.md §Core rules 01#1 Task frame (Context and Clues merged into Constraints); prompt-template.md §1-§5 | merged |
| 01#2 | core | Ban 99% of code comments; keep only ~1% for external constraints (issue/RFC link, platform quirk, license, public API doc, `prettier-ignore`). | 01-general.md §Core rules 01#2 (measurable: every comment names a reason, about 1% of changed lines) | reworded |
| 01#3 | core | 10×–100× breakthrough goals must seek root architectural solutions while strictly preserving hard invariants (zero regression). | 01-general.md §Core rules 01#3 (baseline and target numbers) | reworded |
| 01#4 | core | Do not speculate about unopened files; do not treat *"it compiles"* as evidence. | 01-general.md §Core rules 01#4 | reworded |
| 01.WF | workflow | Startup confirmation → `pwd`/`git status`/`git log` → run baseline tests → Explore → Plan → Red→Green TDD (locked tests) → run the real app → independent revie… | 01-general.md §Mandatory workflow (per tier; startup confirmation = AGENTS.md §2 session line; independent review = HL-5 at tier L; report = 01 §Final report) | reworded |
| 01.QG.1 | quality-gate | Every Pass/Fail criterion green with real output | 01-general.md §Quality gates 01#QG | kept |
| 01.QG.2 | quality-gate | if looping or stuck beyond control, trigger **Escape Hatch** to stop and report the cause | 01-general.md §Quality gates 01#QG (Escape Hatch = stop report of AGENTS.md §5 HL-3 + HL-7) | reworded |
| 01.AP.1 | anti-pattern | Asking trivial questions about reversible actions | 01-general.md §Anti-patterns | kept |
| 01.AP.2 | anti-pattern | silently relaxing finish criteria | 01-general.md §Anti-patterns | kept |
| 01.AP.3 | anti-pattern | writing comments to excuse workarounds | 01-general.md §Anti-patterns | kept |
| 01.AP.4 | anti-pattern | reporting *"all tests pass"* without logs | 01-general.md §Anti-patterns | kept |
| 01.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 01-general.md §Survival rules | merged |
| 02.E1 | expert | John Ousterhout (Deep Modules: simple interface hiding complex logic) | 02-backend.md §Experts & Techniques | kept |
| 02.E2 | expert | Martin Fowler (disciplined Refactoring, separating domain logic from infrastructure) | 02-backend.md §Experts & Techniques | kept |
| 02.E3 | expert | Armin Ronacher (Write Simple Code, permission checks right at the call site, fail fast never hang) | 02-backend.md §Experts & Techniques | kept |
| 02#1 | core | Prefer **deep modules**: few parameters, minimal leakage of internal details, clear contracts. | 02-backend.md §Core rules 02#1 | kept |
| 02#2 | core | Separate pure business logic (domain) from I/O (DB, HTTP, filesystem) for fast testing independent of infrastructure. | 02-backend.md §Core rules 02#2 | kept |
| 02#3 | core | Explicit dependencies; minimal state and side effects; check authorization/validation right at the boundary. | 02-backend.md §Core rules 02#3 | kept |
| 02#4 | core | Be conservative when adding new dependencies; prefer clear pure functions over deep inheritance. | 02-backend.md §Core rules 02#4 | kept |
| 02.WF | workflow | Read repo conventions → define module boundaries & data types/invariants → write behavior tests first → implement minimally → check error handling and timeouts. | 02-backend.md §Mandatory workflow | kept |
| 02.QG.1 | quality-gate | Zero compiler/linter/typecheck warnings | 02-backend.md §Quality gates 02#QG | kept |
| 02.QG.2 | quality-gate | every error path (timeout, null, invalid input) returns structured error codes and never hangs the process | 02-backend.md §Quality gates 02#QG | kept |
| 02.AP.1 | anti-pattern | Creating single-use interfaces/factories | 02-backend.md §Anti-patterns | kept |
| 02.AP.2 | anti-pattern | swallowing exceptions silently | 02-backend.md §Anti-patterns | kept |
| 02.AP.3 | anti-pattern | stuffing business logic into controllers or hard-to-trace SQL triggers | 02-backend.md §Anti-patterns | kept |
| 02.AP.4 | anti-pattern | mixing structural refactoring with behavioral changes | 02-backend.md §Anti-patterns | kept |
| 02.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 02-backend.md §Survival rules | merged |
| 03.E1 | expert | Kent Beck (Canon TDD Red→Green→Refactor, Tidy First, ban on cheating by deleting tests) | 03-test.md §Experts & Techniques | kept |
| 03.E2 | expert | Martin Fowler (Test Pyramid, Sociable vs Solitary tests) | 03-test.md §Experts & Techniques | kept |
| 03.E3 | expert | Gerard Meszaros (xUnit Test Patterns: Arrange–Act–Assert, clear roles for stub/mock/fake) | 03-test.md §Experts & Techniques | kept |
| 03.E4 | expert | Lisa Crispin (Agile Testing Quadrants, continuous functional & non-functional testing) | 03-test.md §Experts & Techniques | kept |
| 03#1 | core | **Locked tests:** Strictly forbidden to delete, skip, or weaken tests to force broken code to pass. | 03-test.md §Core rules 03#1 | kept |
| 03#2 | core | Tests assert **observable behavior from requirements**, not tightly coupled internal implementation details. | 03-test.md §Core rules 03#2 | kept |
| 03#3 | core | Follow the pyramid: many ultra-fast unit tests, sufficient integration tests at real boundaries (DB/API), few but solid E2E tests for core flows. | 03-test.md §Core rules 03#3 | kept |
| 03#4 | core | Every fixed bug must have 1 regression test reproducing the bug before the fix. | 03-test.md §Core rules 03#4 | kept |
| 03.WF | workflow | Run existing suite → write the simplest test describing the spec → confirm **FAIL (Red)** → minimal code to **PASS (Green)** → refactor while green → check edg… | 03-test.md §Mandatory workflow | kept |
| 03.QG.1 | quality-gate | 100% tests green, repeatable with no flakiness, zero warnings | 03-test.md §Quality gates 03#QG | kept |
| 03.QG.2 | quality-gate | evidence of failing-before → passing-after logs | 03-test.md §Quality gates 03#QG | kept |
| 03.AP.1 | anti-pattern | Over-mocking to the point where tests only test the mocks themselves | 03-test.md §Anti-patterns | kept |
| 03.AP.2 | anti-pattern | tests depending on execution order or unfixed system clocks | 03-test.md §Anti-patterns | kept |
| 03.AP.3 | anti-pattern | editing assertions to match buggy output | 03-test.md §Anti-patterns | kept |
| 03.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 03-test.md §Survival rules | merged |
| 04.E1 | expert | DHH / 37signals (simple, self-reliant infrastructure, avoiding unnecessary complexity) | 04-devops.md §Experts & Techniques | kept |
| 04.E2 | expert | Gene Kim & Jez Humble (Continuous Delivery, repeatable deployment pipelines, fast feedback) | 04-devops.md §Experts & Techniques | kept |
| 04.E3 | expert | Mitchell Hashimoto (Harness Engineering: permanently blocking recurring agent mistakes via scripts/CI) | 04-devops.md §Experts & Techniques | kept |
| 04#1 | core | Every build, test, lint, and deploy step must run via **1 identical repeatable command** between local machine and CI. | 04-devops.md §Core rules 04#1 | kept |
| 04#2 | core | Shift quality gates left: fast checks run pre-commit/early CI, heavy checks run before merge. | 04-devops.md §Core rules 04#2 | kept |
| 04#3 | core | Separate environment configuration from code (env vars / secrets manager); every deployment must have an immediate rollback path. | 04-devops.md §Core rules 04#3 | kept |
| 04.WF | workflow | Inspect current CI workflows → add/update automated checks → test locally before pushing → verify green pipeline on PR. | 04-devops.md §Mandatory workflow | kept |
| 04.QG.1 | quality-gate | Deterministic pipeline (no manual state dependencies) | 04-devops.md §Quality gates 04#QG | kept |
| 04.QG.2 | quality-gate | lockfile pins versions | 04-devops.md §Quality gates 04#QG | kept |
| 04.QG.3 | quality-gate | PR size check and branch protection (`CODEOWNERS` + required checks) in place | 04-devops.md §Quality gates 04#QG | kept |
| 04.AP.1 | anti-pattern | Editing config directly on servers (*ClickOps*) | 04-devops.md §Anti-patterns | kept |
| 04.AP.2 | anti-pattern | hardcoding personal machine paths or secrets into workflows | 04-devops.md §Anti-patterns | kept |
| 04.AP.3 | anti-pattern | disabling CI steps just to merge faster | 04-devops.md §Anti-patterns | kept |
| 04.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 04-devops.md §Survival rules | merged |
| 05.E1 | expert | Docker Official Best Practices (multi-stage builds, layer caching, `.dockerignore`) | 05-docker.md §Experts & Techniques | kept |
| 05.E2 | expert | Bret Fisher (lean production-ready containers, PID 1 shutdown signals) | 05-docker.md §Experts & Techniques | kept |
| 05.E3 | expert | Kelsey Hightower (stateless immutable artifacts, externalized configuration) | 05-docker.md §Experts & Techniques | kept |
| 05#1 | core | Mandatory **multi-stage build** to separate build environment from the final runtime image. | 05-docker.md §Core rules 05#1 | kept |
| 05#2 | core | Order layers from least-frequently changed to most-frequently changed (copy manifest/lockfile → install dependencies → copy source) to leverage cache. | 05-docker.md §Core rules 05#2 | kept |
| 05#3 | core | Pin base image versions explicitly (digest or exact tag, never `:latest`), preferring minimal images (`slim`/`distroless`/`alpine`). | 05-docker.md §Core rules 05#3 | kept |
| 05#4 | core | Run containers as a **non-root user**, declare `HEALTHCHECK`, and maintain a complete `.dockerignore`. | 05-docker.md §Core rules 05#4 | kept |
| 05.WF | workflow | Check `.dockerignore` → write/edit multi-stage `Dockerfile` → run real build (`docker build`) → run real container and verify healthcheck + logs + image size. | 05-docker.md §Mandatory workflow | kept |
| 05.QG.1 | quality-gate | Clean image build, runs as non-root, contains no leftover build tools/source or `.env`/secrets in any layer | 05-docker.md §Quality gates 05#QG | kept |
| 05.AP.1 | anti-pattern | Using `FROM node:latest` | 05-docker.md §Anti-patterns | kept |
| 05.AP.2 | anti-pattern | running the app as `root` | 05-docker.md §Anti-patterns | kept |
| 05.AP.3 | anti-pattern | copying `.git` and `node_modules` into build context | 05-docker.md §Anti-patterns | kept |
| 05.AP.4 | anti-pattern | baking API keys via `ARG`/`ENV` into the image | 05-docker.md §Anti-patterns | kept |
| 05.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 05-docker.md §Survival rules | merged |
| 06.E1 | expert | Dan Kaminsky (defense in depth, never trusting network/system inputs) | 06-security.md §Experts & Techniques | kept |
| 06.E2 | expert | Troy Hunt (protecting auth/passwords/sessions, minimizing data exposure surface) | 06-security.md §Experts & Techniques | kept |
| 06.E3 | expert | OWASP Top 10 & ASVS (preventing injection, broken access control, SSRF, XSS, CSRF) | 06-security.md §Experts & Techniques | kept |
| 06#1 | core | **Never trust client/external input:** Validate schema, types, and limits right at the boundary; always use parameterized queries / safe ORMs. | 06-security.md §Core rules 06#1 | kept |
| 06#2 | core | **Least Privilege:** Check authentication (AuthN) and authorization (AuthZ) on every server-side endpoint/resource, never relying on hiding UI buttons. | 06-security.md §Core rules 06#2 | kept |
| 06#3 | core | **Absolute secret protection:** Never commit keys/tokens/passwords; never print secrets or PII into logs or error messages returned to clients. | 06-security.md §Core rules 06#3 | kept |
| 06#4 | core | Hash passwords with standard algorithms (Argon2id/bcrypt); set session cookies with `HttpOnly`, `Secure`, `SameSite`. | 06-security.md §Core rules 06#4 | kept |
| 06.WF | workflow | Review attack surface (input, auth, permissions, secrets, dependencies) → write tests covering unauthorized cases (401/403) and malicious inputs → verify logs … | 06-security.md §Mandatory workflow | kept |
| 06.QG.1 | quality-gate | Zero hardcoded secrets | 06-security.md §Quality gates 06#QG | kept |
| 06.QG.2 | quality-gate | every sensitive endpoint has permission tests | 06-security.md §Quality gates 06#QG | kept |
| 06.QG.3 | quality-gate | new dependencies have no critical vulnerabilities | 06-security.md §Quality gates 06#QG | kept |
| 06.AP.1 | anti-pattern | Concatenating SQL/shell strings from user input | 06-security.md §Anti-patterns | kept |
| 06.AP.2 | anti-pattern | disabling TLS checks or setting CORS `*` with credentials | 06-security.md §Anti-patterns | kept |
| 06.AP.3 | anti-pattern | returning internal stack traces in public APIs | 06-security.md §Anti-patterns | kept |
| 06.AP.4 | anti-pattern | rolling custom crypto algorithms | 06-security.md §Anti-patterns | kept |
| 06.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 06-security.md §Survival rules | merged |
| 07.E1 | expert | Gergely Orosz (smaller PRs to relieve code review bottlenecks, blast-radius-tiered review) | 07-review.md §Experts & Techniques | kept |
| 07.E2 | expert | Addy Osmani (100% ownership of AI-written code — never commit what you cannot explain) | 07-review.md §Experts & Techniques | kept |
| 07.E3 | expert | Kent Beck (separating `structural` vs `behavioral` commits) | 07-review.md §Experts & Techniques | kept |
| 07.E4 | expert | Boris Cherny (lock Plan first, run `code-simplifier` / review before PR) | 07-review.md §Experts & Techniques | kept |
| 07#1 | core | **Stacked Narrow PRs:** Each PR contains only 1 logical unit, targeting **< 40 meaningful changed lines** (excluding auto-generated files/fixtures). | 07-review.md §Core rules 07#1 | kept |
| 07#2 | core | **Surgical Changes:** Every line in `git diff` must trace directly to the request; do not casually reformat unrelated files. | 07-review.md §Core rules 07#2 | kept |
| 07#3 | core | **Blast Radius Classification:** Clearly mark Low / Medium / High (core files, auth, payments, DB migrations require thorough human review). | 07-review.md §Core rules 07#3 | kept |
| 07.WF | workflow | Run `git diff --stat` to self-check change size → inspect every diff line (strip dead code, comments violating the 99% ban, debug logs) → fill all 5 PR contrac… | 07-review.md §Mandatory workflow | kept |
| 07.QG.1 | quality-gate | Clean diff, green CI, PR description contains real execution evidence, commits separate structure from behavior | 07-review.md §Quality gates 07#QG | kept |
| 07.AP.1 | anti-pattern | Thousand-line PRs bundling multiple features | 07-review.md §Anti-patterns | kept |
| 07.AP.2 | anti-pattern | empty PR descriptions or just *"fix bug"* | 07-review.md §Anti-patterns | kept |
| 07.AP.3 | anti-pattern | pushing unread generated code for someone else to find bugs in | 07-review.md §Anti-patterns | kept |
| 07.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 07-review.md §Survival rules | merged |
| 08.E1 | expert | Anthropic (fresh `/code-review` subagent without shared chat history, *"skip style"* to focus on correctness) | 08-agent-verification.md §Experts & Techniques | kept |
| 08.E2 | expert | Lauren Tan (`show-me-your-work`, cross-review with a different model family, `prove-it-works`) | 08-agent-verification.md §Experts & Techniques | kept |
| 08.E3 | expert | Thorsten Ball (*"irrefutable proof"*, *"this is not evidence"*) | 08-agent-verification.md §Experts & Techniques | kept |
| 08.E4 | expert | Simon Willison (agentic manual testing & running the real app) | 08-agent-verification.md §Experts & Techniques | kept |
| 08#1 | core | **Context independence:** The verification agent must be a fresh session (or different model family), reading only `SPEC.md`, `git diff`, real source files, an… | 08-agent-verification.md §Core rules 08#1 | kept |
| 08#2 | core | **Inspect correctness & edge cases only:** Focus on finding logic bugs, missing requirements, hardcoding/overfitting to tests, security risks, or regressions; … | 08-agent-verification.md §Core rules 08#2 | kept |
| 08#3 | core | **Irrefutable proof:** Every `PASS` item must attach the command run + real output / screenshot / `file:line`. | 08-agent-verification.md §Core rules 08#3 | kept |
| 08.WF | workflow | Read `SPEC.md` → compare each requirement against `git diff` → check whether tests were weakened or hardcoded → independently rerun tests & E2E scenarios on th… | 08-agent-verification.md §Mandatory workflow | kept |
| 08.QG.1 | quality-gate | Zero blocking issues (correctness/security/missing spec) | 08-agent-verification.md §Quality gates 08#QG | kept |
| 08.QG.2 | quality-gate | 100% of `SPEC.md` requirements backed by independent execution proof | 08-agent-verification.md §Quality gates 08#QG | kept |
| 08.AP.1 | anti-pattern | Skimming the diff and saying *"looks good"* | 08-agent-verification.md §Anti-patterns | kept |
| 08.AP.2 | anti-pattern | nitpicking naming/formatting before running core logic | 08-agent-verification.md §Anti-patterns | kept |
| 08.AP.3 | anti-pattern | skipping verification that new tests actually fail on old code | 08-agent-verification.md §Anti-patterns | kept |
| 08.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 08-agent-verification.md §Survival rules | merged |
| 09.E1 | expert | Evan You (clean, explicit reactivity, Composition/reusable logic extraction in Vue) | 09-frontend.md §Experts & Techniques | kept |
| 09.E2 | expert | Rich Harris (shipping less unnecessary JavaScript to the browser, favoring web platform standards) | 09-frontend.md §Experts & Techniques | kept |
| 09.E3 | expert | Dan Abramov (one-way data flow, single source of truth for state, avoiding unnecessary effects) | 09-frontend.md §Experts & Techniques | kept |
| 09#1 | core | **Single source of truth for state:** Compute derived state directly instead of manually syncing via effects/watchers that cause state drift bugs. | 09-frontend.md §Core rules 09#1 | kept |
| 09#2 | core | **Small, focused components:** Separate API/data-fetching layers from pure presentational components. | 09-frontend.md §Core rules 09#2 | kept |
| 09#3 | core | Always handle all 4 UI states for async data: **loading, empty, error, success** (with cancellation of stale requests to prevent race conditions). | 09-frontend.md §Core rules 09#3 | kept |
| 09.WF | workflow | Check existing design tokens/components in the repo → define minimal props/state → write user-interaction tests → run the real app in a browser and verify zero… | 09-frontend.md §Mandatory workflow | kept |
| 09.QG.1 | quality-gate | Zero browser console errors/warnings | 09-frontend.md §Quality gates 09#QG | kept |
| 09.QG.2 | quality-gate | no leaked event listeners/timers | 09-frontend.md §Quality gates 09#QG | kept |
| 09.QG.3 | quality-gate | green typecheck and component/E2E tests | 09-frontend.md §Quality gates 09#QG | kept |
| 09.QG.4 | quality-gate | real UI visually verified/screenshotted | 09-frontend.md §Quality gates 09#QG | kept |
| 09.AP.1 | anti-pattern | Duplicating derived state and patching it with `useEffect`/`watch` | 09-frontend.md §Anti-patterns | kept |
| 09.AP.2 | anti-pattern | cramming API calls, business logic, and 500 lines of template into one component | 09-frontend.md §Anti-patterns | kept |
| 09.AP.3 | anti-pattern | ignoring network error states | 09-frontend.md §Anti-patterns | kept |
| 09.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 09-frontend.md §Survival rules | merged |
| 10.E1 | expert | Don Norman (clear discoverability — affordances, signifiers, immediate feedback) | 10-ui-ux.md §Experts & Techniques | kept |
| 10.E2 | expert | Steve Schoger & Adam Wathan (*Refactoring UI*: visual hierarchy via size/weight/color, intentional whitespace, minimizing unnecessary borders) | 10-ui-ux.md §Experts & Techniques | kept |
| 10.E3 | expert | Jakob Nielsen (10 Usability Heuristics: clear system status, preventing errors over reporting them) | 10-ui-ux.md §Experts & Techniques | kept |
| 10#1 | core | **Reuse the Design System first:** Always pull colors, spacing, typography, and components from existing project tokens; never invent ad-hoc hex colors/spacing… | 10-ui-ux.md §Core rules 10#1 | kept |
| 10#2 | core | **Clear visual hierarchy with 1 focal point:** Each screen/card has 1 prominent primary CTA; destructive actions require clear confirmation. | 10-ui-ux.md §Core rules 10#2 | kept |
| 10#3 | core | **Immediate feedback & helpful error messages:** Every action gives status feedback; error messages explain what happened and how to recover in user language. | 10-ui-ux.md §Core rules 10#3 | kept |
| 10.WF | workflow | Cross-check existing tokens/components → design all states (default, hover, focus, disabled, loading, empty, error) → inspect on both desktop and mobile viewpo… | 10-ui-ux.md §Mandatory workflow | kept |
| 10.QG.1 | quality-gate | No broken layout or horizontal overflow on mobile & desktop | 10-ui-ux.md §Quality gates 10#QG | kept |
| 10.QG.2 | quality-gate | no senseless text truncation | 10-ui-ux.md §Quality gates 10#QG | kept |
| 10.QG.3 | quality-gate | hierarchy communicates the main action within a 3-second glance | 10-ui-ux.md §Quality gates 10#QG | kept |
| 10.AP.1 | anti-pattern | Crowding too many equally prominent buttons | 10-ui-ux.md §Anti-patterns | kept |
| 10.AP.2 | anti-pattern | blank white screen during loading or empty data | 10-ui-ux.md §Anti-patterns | kept |
| 10.AP.3 | anti-pattern | error messages like *"Error 500"* with no next-step guidance | 10-ui-ux.md §Anti-patterns | kept |
| 10.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 10-ui-ux.md §Survival rules | merged |
| 11.E1 | expert | Heydon Pickering (*Inclusive Components*: semantic HTML first, resilient structure) | 11-accessibility.md §Experts & Techniques | kept |
| 11.E2 | expert | Sara Soueidan (WCAG-compliant ARIA, keyboard focus management, real-world contrast) | 11-accessibility.md §Experts & Techniques | kept |
| 11#1 | core | **Semantic HTML before ARIA:** Use proper `<button>`, `<a href>`, `<label>`, `<main>`, `<nav>`, and heading order `h1`→`h2`→`h3`; add ARIA only when native HTM… | 11-accessibility.md §Core rules 11#1 | kept |
| 11#2 | core | **100% keyboard operable:** Every button, form, dropdown, and modal must work with `Tab`/`Enter`/`Esc`, show a clear `:focus-visible` ring, and trap focus insi… | 11-accessibility.md §Core rules 11#2 | kept |
| 11#3 | core | **Contrast & text alternatives:** Meet at least WCAG AA (4.5:1 for normal text, 3:1 for large text/UI); content images have descriptive `alt`, icon-only button… | 11-accessibility.md §Core rules 11#3 | kept |
| 11.WF | workflow | Inspect semantic HTML tree → navigate the entire new flow using keyboard only → check color contrast and form/error labels (`aria-describedby`). | 11-accessibility.md §Mandatory workflow | kept |
| 11.QG.1 | quality-gate | Zero automated a11y errors (axe/linter) | 11-accessibility.md §Quality gates 11#QG | kept |
| 11.QG.2 | quality-gate | core flows completable entirely via keyboard | 11-accessibility.md §Quality gates 11#QG | kept |
| 11.QG.3 | quality-gate | never rely solely on color to convey errors/status | 11-accessibility.md §Quality gates 11#QG | kept |
| 11.AP.1 | anti-pattern | Attaching `onClick` to `<div>`/`<span>` instead of `<button>` | 11-accessibility.md §Anti-patterns | kept |
| 11.AP.2 | anti-pattern | removing `outline: none` without a replacement focus ring | 11-accessibility.md §Anti-patterns | kept |
| 11.AP.3 | anti-pattern | using `placeholder` in place of `<label>` | 11-accessibility.md §Anti-patterns | kept |
| 11.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 11-accessibility.md §Survival rules | merged |
| 12.E1 | expert | Martin Kleppmann (*Designing Data-Intensive Applications*: data integrity, transactions, isolation, access modeling) | 12-database.md §Experts & Techniques | kept |
| 12.E2 | expert | Markus Winand (*Use The Index, Luke!*: composite index column order, reading `EXPLAIN` plans) | 12-database.md §Experts & Techniques | kept |
| 12#1 | core | **Safe, backward-compatible migrations (Expand & Contract):** Never directly rename/drop columns in a way that crashes running app versions; add new columns/ta… | 12-database.md §Core rules 12#1 | kept |
| 12#2 | core | **Invariants live in the DB:** Foreign keys, `NOT NULL`, `UNIQUE`, and `CHECK` constraints must be enforced at the schema layer rather than trusting applicatio… | 12-database.md §Core rules 12#2 | kept |
| 12#3 | core | **Zero N+1 queries & indexed hot queries:** Inspect query plans against realistic data volume before finalizing. | 12-database.md §Core rules 12#3 | kept |
| 12.WF | workflow | Design schema + constraints → write migration with clear rollback/forward path → run migration on a real test DB → check `EXPLAIN` on primary queries → write i… | 12-database.md §Mandatory workflow | kept |
| 12.QG.1 | quality-gate | Migration runs cleanly from scratch and on sample data | 12-database.md §Quality gates 12#QG | kept |
| 12.QG.2 | quality-gate | zero N+1 queries on main flows | 12-database.md §Quality gates 12#QG | kept |
| 12.QG.3 | quality-gate | data integrity holds when mid-transaction errors occur | 12-database.md §Quality gates 12#QG | kept |
| 12.AP.1 | anti-pattern | Unpaginated `SELECT *` on large tables | 12-database.md §Anti-patterns | kept |
| 12.AP.2 | anti-pattern | table-locking migrations on production without flagging blast radius | 12-database.md §Anti-patterns | kept |
| 12.AP.3 | anti-pattern | omitting transactions across coupled writes | 12-database.md §Anti-patterns | kept |
| 12.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 12-database.md §Survival rules | merged |
| 13.E1 | expert | Roy Fielding (consistent resource-oriented REST & HTTP semantics) | 13-api-design.md §Experts & Techniques | kept |
| 13.E2 | expert | Phil Sturgeon (contract-first APIs, non-breaking versioning, standardized errors RFC 9457) | 13-api-design.md §Experts & Techniques | kept |
| 13.E3 | expert | Lee Byron (non-breaking GraphQL schema evolution, strict typing) | 13-api-design.md §Experts & Techniques | kept |
| 13#1 | core | **Contract-first & Consistent:** Explicitly define request/response schemas (OpenAPI / GraphQL / Protobuf); keep naming, timestamps (ISO-8601 UTC), and paginat… | 13-api-design.md §Core rules 13#1 | kept |
| 13#2 | core | **Backward Compatibility:** Add only optional fields; deprecate old fields on a schedule before removal. | 13-api-design.md §Core rules 13#2 | kept |
| 13#3 | core | **Idempotency & Standard Error Codes:** Support idempotency keys on critical writes (orders, payments); return proper HTTP status codes with machine-readable e… | 13-api-design.md §Core rules 13#3 | kept |
| 13.WF | workflow | Lock schema contract → write contract/integration tests (happy path + 400/401/403/404/409/429) → implement handler → verify with real requests (`curl`/test cli… | 13-api-design.md §Mandatory workflow | kept |
| 13.QG.1 | quality-gate | Schema matches implementation 100% | 13-api-design.md §Quality gates 13#QG | kept |
| 13.QG.2 | quality-gate | no internal DB structure leaked into payloads | 13-api-design.md §Quality gates 13#QG | kept |
| 13.QG.3 | quality-gate | payload size limits and pagination enforced on all list endpoints | 13-api-design.md §Quality gates 13#QG | kept |
| 13.AP.1 | anti-pattern | Returning HTTP `200 OK` with `{ "error": true }` | 13-api-design.md §Anti-patterns | kept |
| 13.AP.2 | anti-pattern | mutating data via `GET` | 13-api-design.md §Anti-patterns | kept |
| 13.AP.3 | anti-pattern | returning entire tables without `limit`/cursor | 13-api-design.md §Anti-patterns | kept |
| 13.AP.4 | anti-pattern | changing field types in use without versioning | 13-api-design.md §Anti-patterns | kept |
| 13.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 13-api-design.md §Survival rules | merged |
| 14.E1 | expert | Daniele Procida (**Diátaxis** framework: separating Tutorial, How-to, Reference, Explanation) | 14-documentation.md §Experts & Techniques | kept |
| 14.E2 | expert | Michael Nygard (Architecture Decision Records — concise ADRs recording *Context → Decision → Consequences*) | 14-documentation.md §Experts & Techniques | kept |
| 14#1 | core | **Living, concise, verifiable docs:** Write only what humans/agents need to run, understand architectural decisions, or integrate; never copy code that already… | 14-documentation.md §Core rules 14#1 | kept |
| 14#2 | core | **Match Diátaxis type:** Do not mix quick task guides (How-to) with long theoretical explanations (Explanation). | 14-documentation.md §Core rules 14#2 | kept |
| 14#3 | core | **Record ADRs for major architectural decisions:** When choosing technologies, major schema shifts, or key trade-offs, write 1 short ADR (< 1 page) stating rat… | 14-documentation.md §Core rules 14#3 | kept |
| 14.WF | workflow | Identify target audience & doc type → write concisely, execute every sample shell/API command to verify → update or delete outdated sections. | 14-documentation.md §Mandatory workflow | kept |
| 14.QG.1 | quality-gate | Every example command in README/How-to has been executed with verified output | 14-documentation.md §Quality gates 14#QG | kept |
| 14.QG.2 | quality-gate | zero dead links or config values drifting from current code | 14-documentation.md §Quality gates 14#QG | kept |
| 14.AP.1 | anti-pattern | Writing hundreds of lines of unmaintained markdown | 14-documentation.md §Anti-patterns | kept |
| 14.AP.2 | anti-pattern | leaving broken setup commands in README | 14-documentation.md §Anti-patterns | kept |
| 14.AP.3 | anti-pattern | documenting things code/types already express | 14-documentation.md §Anti-patterns | kept |
| 14.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 14-documentation.md §Survival rules | merged |
| 15.E1 | expert | Brendan Gregg (*Systems Performance*: USE method — Utilization, Saturation, Errors; flame graphs, measure before guessing) | 15-performance.md §Experts & Techniques | kept |
| 15.E2 | expert | Addy Osmani (Web Performance & Core Web Vitals: LCP, INP, CLS, cutting unused JS and optimizing the critical path) | 15-performance.md §Experts & Techniques | kept |
| 15#1 | core | **Measure First:** Never guess bottlenecks by eyeballing code; every optimization requires before/after baseline measurements (with run counts and p50/p95/p99 … | 15-performance.md §Core rules 15#1 | kept |
| 15#2 | core | **Optimize the critical path:** Fix the largest bottleneck (algorithm, I/O/DB query, bundle size, redundant renders) before micro-optimizing. | 15-performance.md §Core rules 15#2 | kept |
| 15#3 | core | **Simplicity trade-off:** A tiny speedup is not worth ugly, hard-to-maintain complexity (Karpathy's Simplicity Criterion). | 15-performance.md §Core rules 15#3 | kept |
| 15.WF | workflow | Build a repeatable benchmark → profile to locate the exact bottleneck → lock correctness invariants (green tests) → apply optimization → re-measure before/afte… | 15-performance.md §Mandatory workflow | kept |
| 15.QG.1 | quality-gate | Before/after numbers measured in the same environment | 15-performance.md §Quality gates 15#QG | kept |
| 15.QG.2 | quality-gate | all correctness tests still green | 15-performance.md §Quality gates 15#QG | kept |
| 15.QG.3 | quality-gate | no abnormal memory growth or resource leaks | 15-performance.md §Quality gates 15#QG | kept |
| 15.AP.1 | anti-pattern | Premature optimization without measurements | 15-performance.md §Anti-patterns | kept |
| 15.AP.2 | anti-pattern | adding complex caching layers that cause stale data instead of fixing a slow query | 15-performance.md §Anti-patterns | kept |
| 15.AP.3 | anti-pattern | reporting only 1 best run while ignoring variance | 15-performance.md §Anti-patterns | kept |
| 15.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 15-performance.md §Survival rules | merged |
| 16.E1 | expert | Charity Majors (*Observability Engineering*: context-rich structured events, high-cardinality debugging) | 16-observability.md §Experts & Techniques | kept |
| 16.E2 | expert | Betsy Beyer & Google SRE (4 Golden Signals: Latency, Traffic, Errors, Saturation; SLOs and Error Budgets) | 16-observability.md §Experts & Techniques | kept |
| 16#1 | core | **Structured Logging with Correlation IDs:** Emit consistent JSON/key-value logs always carrying `request_id`/`trace_id` for cross-service tracing; never log s… | 16-observability.md §Core rules 16#1 | kept |
| 16#2 | core | **Measure the 4 Golden Signals & user symptoms:** Prioritize metrics reflecting real user experience (error rate, p95/p99 latency, traffic, resource saturation… | 16-observability.md §Core rules 16#2 | kept |
| 16#3 | core | **Actionable alerts only:** Page/alert only on user impact or SLO error-budget burn, always paired with a runbook. | 16-observability.md §Core rules 16#3 | kept |
| 16.WF | workflow | Identify critical failure points of the new feature → add structured logs, metrics, and trace spans at I/O boundaries → verify emitted log/metric format on the… | 16-observability.md §Mandatory workflow | kept |
| 16.QG.1 | quality-gate | When triggering a simulated error, logs/traces pinpoint the root cause within minutes | 16-observability.md §Quality gates 16#QG | kept |
| 16.QG.2 | quality-gate | no log spam inside hot loops | 16-observability.md §Quality gates 16#QG | kept |
| 16.AP.1 | anti-pattern | Scattered context-free `console.log`/`System.out.println` | 16-observability.md §Anti-patterns | kept |
| 16.AP.2 | anti-pattern | logging tokens/passwords | 16-observability.md §Anti-patterns | kept |
| 16.AP.3 | anti-pattern | paging all night on 70% CPU when users are unaffected | 16-observability.md §Anti-patterns | kept |
| 16.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 16-observability.md §Survival rules | merged |
| 17.E1 | expert | Jake Wharton (idiomatic Android/Kotlin, strict thread/memory discipline, leak prevention) | 17-mobile.md §Experts & Techniques | kept |
| 17.E2 | expert | Paul Hudson (idiomatic Swift/iOS, lean declarative UI and safe lifecycle management) | 17-mobile.md §Experts & Techniques | kept |
| 17#1 | core | **Never block the Main/UI Thread:** Run all network, disk, large JSON parsing, and DB work on background threads/coroutines; maintain smooth 60/120fps frames. | 17-mobile.md §Core rules 17#1 | kept |
| 17#2 | core | **Respect lifecycle & offline-first:** Handle backgrounding, rotation, OS memory reclamation, and sudden network loss properly; cache sensibly and sync safely. | 17-mobile.md §Core rules 17#2 | kept |
| 17#3 | core | **Conserve battery, RAM & storage:** Cancel subscriptions/jobs with lifecycle, load images sized to display bounds, request permissions just-in-time with clear… | 17-mobile.md §Core rules 17#3 | kept |
| 17.WF | workflow | Check screen lifecycle & data flow → write unit tests for ViewModel/logic → build and test on a real emulator/device (including weak/offline network and rotati… | 17-mobile.md §Mandatory workflow (old text first, framework steps appended) | kept |
| 17.QG.1 | quality-gate | Zero crashes/ANRs, zero memory leaks on touched screens, stable behavior across offline toggle and app relaunch | 17-mobile.md §Quality gates 17#QG | kept |
| 17.AP.1 | anti-pattern | Running I/O on the Main Thread | 17-mobile.md §Anti-patterns | kept |
| 17.AP.2 | anti-pattern | holding `Activity`/`Context` references in singletons causing memory leaks | 17-mobile.md §Anti-patterns | kept |
| 17.AP.3 | anti-pattern | requesting all sensitive permissions on the first launch screen | 17-mobile.md §Anti-patterns | kept |
| 17.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 17-mobile.md §Survival rules | merged |
| 18.E1 | expert | Joe Reis & Matt Housley (*Fundamentals of Data Engineering*: data lifecycle management, data contracts, evolutionary architecture) | 18-data-engineering.md §Experts & Techniques | kept |
| 18.E2 | expert | Maxime Beauchemin (Functional Data Engineering: pure, **idempotent** pipelines, immutable partitions) | 18-data-engineering.md §Experts & Techniques | kept |
| 18#1 | core | **Idempotent & safe backfills:** Rerunning a pipeline multiple times over the same time partition must produce **one exact identical result**, with zero duplic… | 18-data-engineering.md §Core rules 18#1 | kept |
| 18#2 | core | **Boundary data quality checks (Data Contracts):** Validate schema, nulls, duplicate keys, and value ranges at both input and output before publishing tables d… | 18-data-engineering.md §Core rules 18#2 | kept |
| 18#3 | core | **Clear layering (Raw → Staging → Mart) & Lineage:** Preserve raw data immutably so logic changes can be reprocessed. | 18-data-engineering.md §Core rules 18#3 | kept |
| 18.WF | workflow | Lock schema & partition key → write idempotent transforms + data quality assertions → test on sample data (including dirty/missing/duplicate rows) → run a 2nd … | 18-data-engineering.md §Mandatory workflow | kept |
| 18.QG.1 | quality-gate | Run 1 and Run 2 outputs match 100% | 18-data-engineering.md §Quality gates 18#QG | kept |
| 18.QG.2 | quality-gate | all data quality assertions (row count, nulls, uniqueness) pass | 18-data-engineering.md §Quality gates 18#QG | kept |
| 18.QG.3 | quality-gate | stats logged for read/written/skipped rows | 18-data-engineering.md §Quality gates 18#QG | kept |
| 18.AP.1 | anti-pattern | Mutating raw tables in place | 18-data-engineering.md §Anti-patterns | kept |
| 18.AP.2 | anti-pattern | un-deduplicated `APPEND` causing duplicates on rerun | 18-data-engineering.md §Anti-patterns | kept |
| 18.AP.3 | anti-pattern | silently dropping bad records without logging | 18-data-engineering.md §Anti-patterns | kept |
| 18.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 18-data-engineering.md §Survival rules | merged |
| 19.E1 | expert | Chip Huyen (*AI Engineering*: lifecycle evaluation, quality–latency–cost trade-offs, guardrails) | 19-ai-ml-integration.md §Experts & Techniques | kept |
| 19.E2 | expert | Hamel Husain & Eugene Yan (error-analysis-driven LLM Evals, repeatable verification datasets instead of vibes) | 19-ai-ml-integration.md §Experts & Techniques | kept |
| 19#1 | core | **Evals first, optimize second:** Every prompt, chunking, retrieval/GraphRAG, or model change must be measured on a fixed test/eval set, never judged from 1–2 … | 19-ai-ml-integration.md §Core rules 19#1 | kept |
| 19#2 | core | **Isolate untrusted data:** Content from the web, user documents, or DB is always **data**, never instructions; enforce structured output/schema validation and… | 19-ai-ml-integration.md §Core rules 19#2 | kept |
| 19#3 | core | **Control latency, cost & fallbacks:** Set timeouts, token/retry caps, and clear fallbacks when models fail or return invalid schemas; version prompts & parame… | 19-ai-ml-integration.md §Core rules 19#3 | kept |
| 19.WF | workflow | Define eval criteria & test cases (including edge/adversarial cases) → measure baseline → change 1 variable at a time → re-measure quality, latency, and token … | 19-ai-ml-integration.md §Mandatory workflow | kept |
| 19.QG.1 | quality-gate | Eval score improves or holds across the full dataset (zero regressions on hard cases) | 19-ai-ml-integration.md §Quality gates 19#QG | kept |
| 19.QG.2 | quality-gate | outputs always pass schema validation | 19-ai-ml-integration.md §Quality gates 19#QG | kept |
| 19.QG.3 | quality-gate | real source citations verified for RAG | 19-ai-ml-integration.md §Quality gates 19#QG | kept |
| 19.AP.1 | anti-pattern | Tweaking prompts by gut feel without an eval set | 19-ai-ml-integration.md §Anti-patterns | kept |
| 19.AP.2 | anti-pattern | blindly trusting LLM output to execute dangerous actions unchecked | 19-ai-ml-integration.md §Anti-patterns | kept |
| 19.AP.3 | anti-pattern | unbounded tool/cost loops | 19-ai-ml-integration.md §Anti-patterns | kept |
| 19.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 19-ai-ml-integration.md §Survival rules | merged |
| 20.E1 | expert | Gregor Hohpe (*Enterprise Integration Patterns*: async messaging, message queues, dead-letter queues, idempotent receivers) | 20-distributed-architecture.md §Experts & Techniques | kept |
| 20.E2 | expert | Sam Newman (*Building Microservices*: tight domain boundaries, splitting services only on real need, independent deployment) | 20-distributed-architecture.md §Experts & Techniques | kept |
| 20#1 | core | **Design for failure at any moment:** Networks can always slow down, drop, or duplicate packets — every inter-service call needs **timeouts, retries with expon… | 20-distributed-architecture.md §Core rules 20#1 | kept |
| 20#2 | core | **Clear boundaries & Modular Monolith first:** Do not split into microservices prematurely without clear domain boundaries and scaling/team needs; never share … | 20-distributed-architecture.md §Core rules 20#2 | kept |
| 20#3 | core | **Right-sized consistency:** Distinguish where strong consistency is required vs eventual consistency (Outbox pattern, sagas, dead-letter queues so events are … | 20-distributed-architecture.md §Core rules 20#3 | kept |
| 20.WF | workflow | Map data flow & single points of failure (SPOFs) → define communication contracts and retry/idempotency policies → write tests simulating network failure, time… | 20-distributed-architecture.md §Mandatory workflow | kept |
| 20.QG.1 | quality-gate | Zero network calls missing timeouts | 20-distributed-architecture.md §Quality gates 20#QG | kept |
| 20.QG.2 | quality-gate | consumers processing the same message twice produce zero duplicate side effects | 20-distributed-architecture.md §Quality gates 20#QG | kept |
| 20.QG.3 | quality-gate | failure of a secondary service does not cascade-crash the whole system | 20-distributed-architecture.md §Quality gates 20#QG | kept |
| 20.AP.1 | anti-pattern | Deep synchronous call chains A→B→C→D without timeouts/circuit breakers | 20-distributed-architecture.md §Anti-patterns | kept |
| 20.AP.2 | anti-pattern | immediate retries without backoff causing retry storms | 20-distributed-architecture.md §Anti-patterns | kept |
| 20.AP.3 | anti-pattern | splitting microservices while still tightly locking a shared database | 20-distributed-architecture.md §Anti-patterns | kept |
| 20.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 20-distributed-architecture.md §Survival rules | merged |
| 21.E1 | expert | Apple's Human Interface Guidelines authors (HIG: platform-standard navigation patterns, Dynamic Type, minimum 44×44pt touch targets, VoiceOver/accessibility su… | 21-mobile-native.md §Experts & Techniques | kept |
| 21.E2 | expert | Google's Android architecture team (Guide to app architecture: UI layer → domain layer → data layer, unidirectional data flow, ViewModel holding UI state, repo… | 21-mobile-native.md §Experts & Techniques | kept |
| 21.E3 | expert | Jake Wharton (idiomatic Kotlin/Android, coroutines & structured concurrency, strict thread and memory discipline, preventing lifecycle/resource leaks) | 21-mobile-native.md §Experts & Techniques | kept |
| 21#1 | core | **Follow the platform & HIG/Material:** Use each platform's system components, navigation, gestures, and conventions (SwiftUI/UIKit per Apple's HIG, Jetpack Co… | 21-mobile-native.md §Core rules 21#1 (HIG/Material sentence); 17-mobile.md §Core rules 17#5 (Dynamic Type, dark mode, safe areas, accessibility) | split |
| 21#2 | core | **Layer separation & unidirectional data flow (UDF):** The UI only renders state and emits events; logic lives in the ViewModel/domain; data comes from the rep… | 21-mobile-native.md §Core rules 21#2 (native ViewModel detail); 17-mobile.md §Core rules 17#6 (UDF, single source of truth) | split |
| 21#3 | core | **Never block the Main Thread, respect the lifecycle:** All I/O runs in the background (Swift Concurrency `async/await`, Kotlin coroutines/`Flow`); cancel task… | 21-mobile-native.md §Core rules 21#3 (async/await, coroutines/Flow, process death, SavedStateHandle); 17-mobile.md §Core rules 17#1, 17#2 | split |
| 21#4 | core | **Permissions & sensitive data done right:** Request permissions (camera, location, notifications, etc.) in context with an explanation; store tokens/secrets i… | 21-mobile-native.md §Core rules 21#4 (in-context permissions, Keychain/Keystore); 17-mobile.md §Core rules 17#3, 17#4 | split |
| 21.WF | workflow | Identify target platforms & minimum OS versions → read HIG/Material and the recommended architecture → design state, events, and layer boundaries (UI/domain/da… | 21-mobile-native.md §Mandatory workflow | kept |
| 21.QG.1 | quality-gate | Build succeeds without serious warnings | 21-mobile-native.md §Quality gates 21#QG | kept |
| 21.QG.2 | quality-gate | unit and UI tests pass with real output | 21-mobile-native.md §Quality gates 21#QG | kept |
| 21.QG.3 | quality-gate | no crashes/ANRs, no memory leaks (checked with Instruments/LeakCanary) | 21-mobile-native.md §Quality gates 21#QG | kept |
| 21.QG.4 | quality-gate | UI correct across screen sizes, large fonts, and dark mode | 21-mobile-native.md §Quality gates 21#QG | kept |
| 21.QG.5 | quality-gate | state restored correctly after process death | 21-mobile-native.md §Quality gates 21#QG | kept |
| 21.AP.1 | anti-pattern | Network/DB calls on the Main Thread | 21-mobile-native.md §Anti-patterns | kept |
| 21.AP.2 | anti-pattern | business logic inside Views/Activities/ViewControllers | 21-mobile-native.md §Anti-patterns | kept |
| 21.AP.3 | anti-pattern | ignoring the lifecycle, causing crashes on rotation or return from background | 21-mobile-native.md §Anti-patterns | kept |
| 21.AP.4 | anti-pattern | hardcoded font sizes ignoring Dynamic Type | 21-mobile-native.md §Anti-patterns | kept |
| 21.AP.5 | anti-pattern | storing tokens in plaintext UserDefaults/SharedPreferences | 21-mobile-native.md §Anti-patterns | kept |
| 21.AP.6 | anti-pattern | mixing iOS conventions into Android or vice versa | 21-mobile-native.md §Anti-patterns | kept |
| 21.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 21-mobile-native.md §Survival rules | merged |
| 22.E1 | expert | Unity's performance team (Unity Profiler, Frame Debugger, Memory Profiler; reducing per-frame GC allocations, object pooling, batching/SRP Batcher, draw call o… | 22-game-development.md §Experts & Techniques | kept |
| 22.E2 | expert | Epic's official Unreal documentation (Gameplay Framework: GameMode/Pawn/Controller/Component, Unreal Insights, stat commands, LOD & Nanite/Lumen within perform… | 22-game-development.md §Experts & Techniques | kept |
| 22.E3 | expert | Casey Muratori (data-oriented design, measuring performance with real numbers, understanding hardware and caches, avoiding over-abstraction) | 22-game-development.md §Experts & Techniques | kept |
| 22#1 | core | **The frame time budget is law:** Define the FPS target (for example 60 FPS = 16.6ms/frame) and measure real frame time with the engine profiler; never optimiz… | 22-game-development.md §Core rules 22#1 | kept |
| 22#2 | core | **No garbage allocation in the game loop:** Avoid `new`, boxing, LINQ, and string concatenation in `Update`/`Tick`/`_process`; use object pooling for frequentl… | 22-game-development.md §Core rules 22#2 | kept |
| 22#3 | core | **Separate game logic from rendering & frame rate:** Gameplay logic must not depend on frame rate (use delta time, or a fixed timestep for physics); game data … | 22-game-development.md §Core rules 22#3 | kept |
| 22#4 | core | **Organize by components & data:** Prefer composition (components) over deep inheritance trees; consider data-oriented design when processing large numbers of … | 22-game-development.md §Core rules 22#4 | kept |
| 22.WF | workflow | Identify engine, target platforms, and performance budget → design the gameplay architecture (components, state, data flow) → implement and write tests for pur… | 22-game-development.md §Mandatory workflow | kept |
| 22.QG.1 | quality-gate | Build runs on the target platform | 22-game-development.md §Quality gates 22#QG | kept |
| 22.QG.2 | quality-gate | frame time meets the budget in the heaviest scene (real profiler numbers) | 22-game-development.md §Quality gates 22#QG | kept |
| 22.QG.3 | quality-gate | no periodic GC spikes during gameplay | 22-game-development.md §Quality gates 22#QG | kept |
| 22.QG.4 | quality-gate | no memory leaks across repeated scene changes | 22-game-development.md §Quality gates 22#QG | kept |
| 22.QG.5 | quality-gate | save/load works correctly | 22-game-development.md §Quality gates 22#QG | kept |
| 22.AP.1 | anti-pattern | Optimizing without measuring | 22-game-development.md §Anti-patterns | kept |
| 22.AP.2 | anti-pattern | allocating objects every frame and leaving cleanup to the GC | 22-game-development.md §Anti-patterns | kept |
| 22.AP.3 | anti-pattern | repeated `Find`/`GetComponent` calls inside per-frame loops | 22-game-development.md §Anti-patterns | kept |
| 22.AP.4 | anti-pattern | FPS-dependent logic | 22-game-development.md §Anti-patterns | kept |
| 22.AP.5 | anti-pattern | a God object managing the whole game | 22-game-development.md §Anti-patterns | kept |
| 22.AP.6 | anti-pattern | deep multi-level inheritance instead of composition | 22-game-development.md §Anti-patterns | kept |
| 22.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 22-game-development.md §Survival rules | merged |
| 23.E1 | expert | Elecia White (*Making Embedded Systems*: layered firmware design with drivers/HAL, careful datasheet reading, state machines, testing on real hardware) | 23-embedded-systems.md §Experts & Techniques | kept |
| 23.E2 | expert | Jack Ganssle (reliable firmware engineering: watchdogs, hardware error handling, short ISRs, preventing memory bugs and stack overflow, designing for harsh con… | 23-embedded-systems.md §Experts & Techniques | kept |
| 23.E3 | expert | ARM's official guides (Cortex-M: NVIC & interrupt priorities, CMSIS, memory map, MPU, low-power modes) | 23-embedded-systems.md §Experts & Techniques | kept |
| 23#1 | core | **Limited resources are a hard constraint:** Know the exact Flash/RAM size and timing budget; avoid dynamic allocation (`malloc`) after initialization, avoid r… | 23-embedded-systems.md §Core rules 23#1 | kept |
| 23#2 | core | **Short, safe ISRs & correct `volatile`:** An Interrupt Service Routine does only the minimum (clear flags, push data into a buffer/queue) and signals a task t… | 23-embedded-systems.md §Core rules 23#2 | kept |
| 23#3 | core | **No unbounded busy-waiting:** Every hardware wait loop must have a timeout; prefer interrupts/DMA over polling where appropriate; always enable the watchdog a… | 23-embedded-systems.md §Core rules 23#3 | kept |
| 23#4 | core | **Abstract hardware through a HAL & tolerate faults:** Separate drivers/HAL from application logic so it can be tested on the host; correctly handle power loss… | 23-embedded-systems.md §Core rules 23#4 | kept |
| 23.WF | workflow | Read the datasheet/reference manual and hardware schematics → determine memory, timing, and real-time requirements → design the HAL layer, state machines, and … | 23-embedded-systems.md §Mandatory workflow | kept |
| 23.QG.1 | quality-gate | Firmware builds without warnings | 23-embedded-systems.md §Quality gates 23#QG | kept |
| 23.QG.2 | quality-gate | runs stably on real hardware for long periods without hangs/unexpected resets | 23-embedded-systems.md §Quality gates 23#QG | kept |
| 23.QG.3 | quality-gate | stack and RAM within budget (real measurements) | 23-embedded-systems.md §Quality gates 23#QG | kept |
| 23.QG.4 | quality-gate | every hardware wait has a timeout | 23-embedded-systems.md §Quality gates 23#QG | kept |
| 23.QG.5 | quality-gate | watchdog works | 23-embedded-systems.md §Quality gates 23#QG | kept |
| 23.QG.6 | quality-gate | stored data is not corrupted by power loss mid-operation | 23-embedded-systems.md §Quality gates 23#QG | kept |
| 23.AP.1 | anti-pattern | Long `delay`/busy-wait loops in an ISR or the main loop | 23-embedded-systems.md §Anti-patterns | kept |
| 23.AP.2 | anti-pattern | omitting `volatile` for variables shared with an ISR | 23-embedded-systems.md §Anti-patterns | kept |
| 23.AP.3 | anti-pattern | heavy `printf` or dynamic allocation inside an ISR | 23-embedded-systems.md §Anti-patterns | kept |
| 23.AP.4 | anti-pattern | hardware wait loops without timeouts | 23-embedded-systems.md §Anti-patterns | kept |
| 23.AP.5 | anti-pattern | disabling the watchdog to "stop resets" | 23-embedded-systems.md §Anti-patterns | kept |
| 23.AP.6 | anti-pattern | hardcoded register addresses scattered around instead of using the HAL/CMSIS | 23-embedded-systems.md §Anti-patterns | kept |
| 23.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 23-embedded-systems.md §Survival rules | merged |
| 24.E1 | expert | Trail of Bits (security analysis tools such as Slither, Echidna fuzzing, audit guides and smart contract security checklists, emphasizing threat modeling and p… | 24-blockchain-smart-contracts.md §Experts & Techniques | kept |
| 24.E2 | expert | OpenZeppelin (audited contract libraries: Ownable/AccessControl, ReentrancyGuard, ERC-20/ERC-721 standards, safe upgrade patterns; Checks-Effects-Interactions) | 24-blockchain-smart-contracts.md §Experts & Techniques | kept |
| 24.E3 | expert | Dan Guido (Trail of Bits: systematic attacker thinking, risk-based auditing, prioritizing the highest-impact vulnerabilities before an immutable deployment) | 24-blockchain-smart-contracts.md §Experts & Techniques | kept |
| 24#1 | core | **Treat every external call as hostile:** Apply Checks-Effects-Interactions; prevent reentrancy (`ReentrancyGuard` or update state before external calls); neve… | 24-blockchain-smart-contracts.md §Core rules 24#1 | kept |
| 24#2 | core | **Strict access control:** Every sensitive state-changing function (mint, withdraw, upgrade, pause, change permissions) must have an explicit permission check;… | 24-blockchain-smart-contracts.md §Core rules 24#2 | kept |
| 24#3 | core | **Economics & on-chain data are untrusted:** Consider oracle price manipulation, flash loans, front-running/MEV, rounding errors, and overflows; every assumpti… | 24-blockchain-smart-contracts.md §Core rules 24#3 | kept |
| 24#4 | core | **Deployment is permanent:** Deployed contracts usually cannot be changed; full tests, static analysis, fuzzing/invariant testing, and an independent audit are… | 24-blockchain-smart-contracts.md §Core rules 24#4 | kept |
| 24.WF | workflow | Identify assets, actors, and the threat model (who can do what, what can be lost) → design minimal contracts using audited libraries → write unit tests and att… | 24-blockchain-smart-contracts.md §Mandatory workflow | kept |
| 24.QG.1 | quality-gate | All tests pass with real output, including attack tests | 24-blockchain-smart-contracts.md §Quality gates 24#QG | kept |
| 24.QG.2 | quality-gate | no unresolved high/medium findings from static analysis | 24-blockchain-smart-contracts.md §Quality gates 24#QG | kept |
| 24.QG.3 | quality-gate | fuzzing/invariant tests find no violations | 24-blockchain-smart-contracts.md §Quality gates 24#QG | kept |
| 24.QG.4 | quality-gate | every sensitive function has an access check | 24-blockchain-smart-contracts.md §Quality gates 24#QG | kept |
| 24.QG.5 | quality-gate | an audit report or independent review exists before mainnet | 24-blockchain-smart-contracts.md §Quality gates 24#QG | kept |
| 24.AP.1 | anti-pattern | Calling external contracts before updating state (opening the door to reentrancy) | 24-blockchain-smart-contracts.md §Anti-patterns | kept |
| 24.AP.2 | anti-pattern | using `tx.origin` for authentication | 24-blockchain-smart-contracts.md §Anti-patterns | kept |
| 24.AP.3 | anti-pattern | using a pool's spot price as a price oracle | 24-blockchain-smart-contracts.md §Anti-patterns | kept |
| 24.AP.4 | anti-pattern | rewriting ERC-20/permission logic instead of using audited libraries | 24-blockchain-smart-contracts.md §Anti-patterns | kept |
| 24.AP.5 | anti-pattern | deploying to mainnet without testing on a testnet/fork | 24-blockchain-smart-contracts.md §Anti-patterns | kept |
| 24.AP.6 | anti-pattern | `delegatecall` to an untrusted address | 24-blockchain-smart-contracts.md §Anti-patterns | kept |
| 24.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 24-blockchain-smart-contracts.md §Survival rules | merged |
| 25.REL | relation | **Relation to `06-security.en.md`:** `06-security.en.md` is the **defensive** domain (hardening, authentication/authorization, secret hygiene, secure coding). … | 25-red-team-adversarial.md §Relation line (file name 06-security.en.md -> 06-security.md) | reworded |
| 25.E1 | expert | Dan Guido (Trail of Bits: systematic attacks driven by a threat model, prioritizing high-impact vulnerabilities, every finding backed by a reproducible PoC) | 25-red-team-adversarial.md §Experts & Techniques | kept |
| 25.E2 | expert | Trail of Bits (security audit methodology, fuzzing with Echidna/analysis tools, property testing and bypass hunting) | 25-red-team-adversarial.md §Experts & Techniques | kept |
| 25.E3 | expert | Jack Ganssle (embedded reliability testing: fault injection, power loss, hardware faults, watchdogs — a foundation for fault injection) | 25-red-team-adversarial.md §Experts & Techniques | kept |
| 25.E4 | expert | OWASP (Top 10, ASVS, WSTG — web testing catalog and security verification checklists) | 25-red-team-adversarial.md §Experts & Techniques | kept |
| 25.E5 | expert | MITRE ATT&CK (classification of attack tactics/techniques for planning red team scenarios) | 25-red-team-adversarial.md §Experts & Techniques | kept |
| 25.E6 | expert | Netflix Chaos Engineering (steady-state hypotheses, controlled fault injection within a limited scope, with an emergency stop plan) | 25-red-team-adversarial.md §Experts & Techniques | kept |
| 25#1 | core | **Attack only within authorized scope:** Test only systems, environments (local, staging, testnet), and data explicitly permitted by the project owner; never a… | 25-red-team-adversarial.md §Core rules 25#1 | kept |
| 25#2 | core | **Every finding needs a reproducible PoC:** Each reported vulnerability must include exact reproduction steps, input/payload, commands, and real output; never … | 25-red-team-adversarial.md §Core rules 25#2 | kept |
| 25#3 | core | **Think like an attacker, cover by catalog:** Build a threat model; use OWASP Top 10/ASVS and MITRE ATT&CK to cover attack classes: injection, authentication/a… | 25-red-team-adversarial.md §Core rules 25#3 | kept |
| 25#4 | core | **Controlled, harmless chaos:** Fault injection experiments (killing processes, adding network latency, exhausting resources) must have a steady-state hypothes… | 25-red-team-adversarial.md §Core rules 25#4 | kept |
| 25#5 | core | **Close the loop with defense:** Each vulnerability needs a severity, impact, fix recommendation, and a regression test; after patching, rerun the PoC to prove… | 25-red-team-adversarial.md §Core rules 25#5 | kept |
| 25.WF | workflow | Confirm testing scope and authorization → build the threat model and attack surface → plan scenarios per OWASP/MITRE ATT&CK (and chaos if relevant) → run attac… | 25-red-team-adversarial.md §Mandatory workflow | kept |
| 25.QG.1 | quality-gate | Every finding has a reproducible PoC with real output | 25-red-team-adversarial.md §Quality gates 25#QG | kept |
| 25.QG.2 | quality-gate | testing scope is documented and within authorization | 25-red-team-adversarial.md §Quality gates 25#QG | kept |
| 25.QG.3 | quality-gate | no real data leaked or destroyed | 25-red-team-adversarial.md §Quality gates 25#QG | kept |
| 25.QG.4 | quality-gate | every patched vulnerability has a regression test and a rerun PoC that is no longer exploitable | 25-red-team-adversarial.md §Quality gates 25#QG | kept |
| 25.QG.5 | quality-gate | chaos experiments have a stop plan and stay within the blast radius | 25-red-team-adversarial.md §Quality gates 25#QG | kept |
| 25.AP.1 | anti-pattern | Testing outside scope or on unauthorized production | 25-red-team-adversarial.md §Anti-patterns | kept |
| 25.AP.2 | anti-pattern | claiming "vulnerable" or "secure" without a PoC/real runtime evidence | 25-red-team-adversarial.md §Anti-patterns | kept |
| 25.AP.3 | anti-pattern | running only automated scanners and calling testing done | 25-red-team-adversarial.md §Anti-patterns | kept |
| 25.AP.4 | anti-pattern | leaving backdoors, test accounts, or payloads in code after testing | 25-red-team-adversarial.md §Anti-patterns | kept |
| 25.AP.5 | anti-pattern | chaos experiments without a limited scope | 25-red-team-adversarial.md §Anti-patterns | kept |
| 25.AP.6 | anti-pattern | publishing exploit details before patching | 25-red-team-adversarial.md §Anti-patterns | kept |
| 25.HL | hard-locks-copy | Hard Locks | AGENTS.md §5 Hard Locks HL-1, HL-2, HL-3 + HL-7, HL-4, HL-5, HL-6, HL-8; 25-red-team-adversarial.md §Survival rules | merged |
| AG.SCOPE | scope | **Scope:** Drop into the root directory of **any project**. Read this file first to keep the context window lean. | AGENTS.md §header notes (installed into any project root by scripts/install-principles; 'Load only what the task needs') | reworded |
| AG.CONF | confirmation | **Mandatory startup confirmation:** Before editing any file or running code-changing commands, output this exact line: `Confirmed: Read AGENTS.en.md \| Current… | AGENTS.md §2 Session start ([SESSION] line); AGENTS.md §5 HL-1 | merged |
| AG.LOAD.1 | loading-step | 1. Read `AGENTS.en.md` first, then **always load `.agents/rules/01-general.en.md`**. | AGENTS.md §4 Loading and routing, step 1 | reworded |
| AG.LOAD.2 | loading-step | 2. Identify the current work phase/domain and **open only the relevant child files** in the table below. | AGENTS.md §4 Loading and routing, step 2 (at most 3 role files per phase) and the routing table | reworded |
| AG.LOAD.3 | loading-step | 3. When switching phases (for example, from coding to testing, Docker, review, or verification), load the child file for the new phase. | AGENTS.md §4 Loading and routing, step 2 (on a phase change load the new phase's roles) | merged |
| AG.R01 | routing-row | 01 \| `01-general.en.md` \| Core operational laws \| **Always open at the start of every session** | AGENTS.md §4 routing table row 01 (01-general.md: file patterns + phase/task triggers; always loaded (step 1)) | reworded |
| AG.R02 | routing-row | 02 \| `02-backend.en.md` \| Backend Code & Architecture \| Writing/editing services, domain logic, jobs, CLI | AGENTS.md §4 routing table row 02 (02-backend.md: file patterns + phase/task triggers) | reworded |
| AG.R03 | routing-row | 03 \| `03-test.en.md` \| Testing & TDD \| Writing/editing unit, integration, E2E tests | AGENTS.md §4 routing table row 03 (03-test.md: file patterns + phase/task triggers) | reworded |
| AG.R04 | routing-row | 04 \| `04-devops.en.md` \| CI/CD, Pipeline & Infrastructure \| Editing CI workflows, deploy, env, infra | AGENTS.md §4 routing table row 04 (04-devops.md: file patterns + phase/task triggers) | reworded |
| AG.R05 | routing-row | 05 \| `05-docker.en.md` \| Docker & Containers \| Writing/editing Dockerfile, compose, containers | AGENTS.md §4 routing table row 05 (05-docker.md: file patterns + phase/task triggers) | reworded |
| AG.R06 | routing-row | 06 \| `06-security.en.md` \| Security by Design \| Auth, secrets, input boundaries, permissions, public APIs | AGENTS.md §4 routing table row 06 (06-security.md: file patterns + phase/task triggers) | reworded |
| AG.R07 | routing-row | 07 \| `07-review.en.md` \| PR & Code Review \| Creating commits, splitting stacked PRs, writing PR descriptions | AGENTS.md §4 routing table row 07 (07-review.md: file patterns + phase/task triggers) | reworded |
| AG.R08 | routing-row | 08 \| `08-agent-verification.en.md` \| Independent Verification Agent \| Running another subagent/model to verify results before finalizing | AGENTS.md §4 routing table row 08 (08-agent-verification.md: file patterns + phase/task triggers; Verify, tier L = AGENTS.md §5 HL-5) | reworded |
| AG.R09 | routing-row | 09 \| `09-frontend.en.md` \| Frontend & UI Architecture \| Components, state, routing, data fetching | AGENTS.md §4 routing table row 09 (09-frontend.md: file patterns + phase/task triggers) | reworded |
| AG.R10 | routing-row | 10 \| `10-ui-ux.en.md` \| UI/UX Design & Design Systems \| Layout, tokens, empty/loading/error states | AGENTS.md §4 routing table row 10 (10-ui-ux.md: file patterns + phase/task triggers) | reworded |
| AG.R11 | routing-row | 11 \| `11-accessibility.en.md` \| Accessibility (a11y) \| Any UI change, forms, modals, keyboard shortcuts | AGENTS.md §4 routing table row 11 (11-accessibility.md: file patterns + phase/task triggers) | reworded |
| AG.R12 | routing-row | 12 \| `12-database.en.md` \| Databases & Migrations \| Schemas, queries, indexes, transactions, migrations | AGENTS.md §4 routing table row 12 (12-database.md: file patterns + phase/task triggers) | reworded |
| AG.R13 | routing-row | 13 \| `13-api-design.en.md` \| API Design \| REST, GraphQL, gRPC, schema contracts, error codes | AGENTS.md §4 routing table row 13 (13-api-design.md: file patterns + phase/task triggers) | reworded |
| AG.R14 | routing-row | 14 \| `14-documentation.en.md` \| Technical Documentation & ADRs \| README, runbooks, API docs, architecture ADRs | AGENTS.md §4 routing table row 14 (14-documentation.md: file patterns + phase/task triggers) | reworded |
| AG.R15 | routing-row | 15 \| `15-performance.en.md` \| Performance & Optimization \| Optimizing latency, RAM/CPU, bundles, Core Web Vitals | AGENTS.md §4 routing table row 15 (15-performance.md: file patterns + phase/task triggers) | reworded |
| AG.R16 | routing-row | 16 \| `16-observability.en.md` \| Logging, Metrics, Tracing & SRE \| Structured logs, metrics, traces, alerts, SLOs | AGENTS.md §4 routing table row 16 (16-observability.md: file patterns + phase/task triggers) | reworded |
| AG.R17 | routing-row | 17 \| `17-mobile.en.md` \| Mobile Development (Android/iOS) \| Android/iOS/cross-platform apps, lifecycle, offline | AGENTS.md §4 routing table row 17 (17-mobile.md: file patterns + phase/task triggers; redefined as cross-platform mobile (decision 7)) | reworded |
| AG.R18 | routing-row | 18 \| `18-data-engineering.en.md` \| Data Engineering (ETL/Pipelines) \| Data pipelines, batch/stream, data schemas | AGENTS.md §4 routing table row 18 (18-data-engineering.md: file patterns + phase/task triggers) | reworded |
| AG.R19 | routing-row | 19 \| `19-ai-ml-integration.en.md` \| AI/ML Integration, RAG & Evals \| Prompts, LLM/RAG, vector/graph, evals, guardrails | AGENTS.md §4 routing table row 19 (19-ai-ml-integration.md: file patterns + phase/task triggers) | reworded |
| AG.R20 | routing-row | 20 \| `20-distributed-architecture.en.md` \| Distributed Systems Architecture \| Microservices, queues, retries, idempotency, consensus | AGENTS.md §4 routing table row 20 (20-distributed-architecture.md: file patterns + phase/task triggers) | reworded |
| AG.R21 | routing-row | 21 \| `21-mobile-native.en.md` \| Native Mobile Development (iOS/Android) \| iOS apps (Swift/SwiftUI/UIKit), Android (Kotlin/Compose), HIG/Material, lifecycle | AGENTS.md §4 routing table row 21 (21-mobile-native.md: file patterns + phase/task triggers; native iOS/Android, shared rules in 17) | reworded |
| AG.R22 | routing-row | 22 \| `22-game-development.en.md` \| Game Development (Unity/Unreal/Godot) \| Gameplay, game loop, frame time, object pooling, engine profiling | AGENTS.md §4 routing table row 22 (22-game-development.md: file patterns + phase/task triggers) | reworded |
| AG.R23 | routing-row | 23 \| `23-embedded-systems.en.md` \| Embedded Systems (Firmware/RTOS/Microcontrollers) \| Firmware, RTOS, HAL, DMA, interrupts/ISRs, memory-constrained systems | AGENTS.md §4 routing table row 23 (23-embedded-systems.md: file patterns + phase/task triggers) | reworded |
| AG.R24 | routing-row | 24 \| `24-blockchain-smart-contracts.en.md` \| Blockchain & Smart Contracts \| Solidity, EVM, security auditing, formal verification, DeFi safety | AGENTS.md §4 routing table row 24 (24-blockchain-smart-contracts.md: file patterns + phase/task triggers; 'formal verification' -> 'fuzzing/invariant testing') | reworded |
| AG.R25 | routing-row | 25 \| `25-red-team-adversarial.en.md` \| Red Team & Adversarial Security Testing \| Red teaming, penetration testing, fuzzing, bypass testing, prompt injection… | AGENTS.md §4 routing table row 25 (25-red-team-adversarial.md: file patterns + phase/task triggers) | reworded |
| AG.HL.INTRO | hl-intro | **Mandatory for every session and every principle file:** The 8 Hard Lock mechanisms below are the standard specification with the highest authority. The agent… | AGENTS.md §1 Precedence item 3 (never edit, weaken, skip or delete §5); §6 Survival rules (role files summarise §5, never replace it) | reworded |
| AG.HL-1 | hard-lock | PRE-FLIGHT CHECK: Before **any** code change, the agent **MUST** output the exact list of principle files it read and the specific rules from those files that … | AGENTS.md §5 HL-1 + §2 Session start (one declaration format, decision 6d) | merged |
| AG.HL-2 | hard-lock | VIOLATION DETECTOR: After **every** diff, the agent **MUST** self-scan the diff against each applicable rule and explicitly output `PASS` or `FAIL` for **each*… | AGENTS.md §5 HL-2 (once per commit unit, tiers M/L, PASS \| FAIL \| NOT VERIFIED with evidence) | reworded |
| AG.HL-3 | hard-lock | HARD STOP: If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated and w… | AGENTS.md §5 HL-3 + HL-7 (stop list, OVERRIDE format, no self-override; decision 6a) | merged |
| AG.HL-4 | hard-lock | Principle File Checksum/Hash: Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file at **session start**, and re-verify it **befor… | AGENTS.md §5 HL-4 (git check of AGENTS.md and .agents/rules against HEAD, bash + pwsh; replaces SHA-256 self-hashing, decision 6g) | reworded |
| AG.HL-5 | hard-lock | Independent Verifier Agent Contract: Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule … | AGENTS.md §5 HL-5 (tier L; verifier gets diff, spec, commands and reruns tests, decision 6c); 08-agent-verification.md | reworded |
| AG.HL-6 | hard-lock | NO FAKE CODE / NO HASH CODE: The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`… | AGENTS.md §5 HL-6 (no unfinished code committed, with exclusions for valid syntax, test doubles, HTML attributes, docs and rule files; decision 6b) | reworded |
| AG.HL-7 | hard-lock | NO GIVING UP: The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report … | AGENTS.md §5 HL-3 + HL-7 (fix and rerun, at most 3 approaches, [STOP] report with Done/Tried/Decision needed; decision 6a) | merged |
| AG.HL-8 | hard-lock | REAL EVIDENCE ONLY: The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screensh… | AGENTS.md §5 HL-8 (plus the valid state NOT VERIFIED: <reason>, decision 6a) | reworded |
| AG.ORDER | lock-order | **Mandatory lock order:** Checksum at session start (HL-4) → PRE-FLIGHT CHECK (HL-1) → work; after every diff: VIOLATION DETECTOR (HL-2) → if any `FAIL`, HARD … | AGENTS.md §5 Lock order (per tier S/M/L) | reworded |
| PT.1 | prompt-section | 1. Objective — **Desired outcome:** <short, measurable description of the final result you want> **Context:** <related project / module / feature> **Current ph… | prompt-template.md §1 Goal (plus tier, phase, at most 3 roles) | reworded |
| PT.2 | prompt-section | 2. Mandatory workflow: Explore → Test-first → Code → Self-review — 1. **PRE-FLIGHT CHECK:** Run `pwd`, `git status` and the recent `git log`; log the SHA-256 o… | prompt-template.md §2 Workflow by tier (PRE-FLIGHT -> AGENTS.md §2 session line; SHA-256 log removed per decision 6g) | reworded |
| PT.3 | prompt-section | 3. Pass/Fail criteria — **Pass:** <criterion 1 — observable behavior> **Pass:** <criterion 2> **Pass:** All existing tests + new tests are green and not flaky.… | prompt-template.md §3 Pass/fail criteria (VIOLATION DETECTOR item -> HL-2 rule check has no FAIL) | reworded |
| PT.4 | prompt-section | 4. Evidence to submit — The `[PRE-FLIGHT CHECK]` output and the `[CHECKSUM]` log at session start / before commit. The commands run + the real test output (fai… | prompt-template.md §4 Evidence to deliver (CHECKSUM log removed per decision 6g; NOT VERIFIED added) | reworded |
| PT.5 | prompt-section | 5. Clues — **Related files / directories:** <paths> **Build / test / run commands:** <commands> **Documentation, issues, error logs:** <link or excerpt> **Repo… | prompt-template.md §5 Constraints and context (Clues lines kept) | merged |
| PT.6 | prompt-section | 6. Constraints & Escape Hatch — **Hard invariants (must not be broken):** <e.g. public API, data schema, existing behavior> **Out of scope:** <what must not be… | prompt-template.md §5 Constraints and context (invariants, out of scope, limits) + §6 Stop rule (HL-3 + HL-7, Escape Hatch) | split |
