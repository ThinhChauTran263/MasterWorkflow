# prompt-template.en.md — 6-Part Prompt Template for Assigning Work to an AI Agent

> **How to use:** Copy the template below, fill in the `<...>` placeholders, then send it to the agent. The agent must read `AGENTS.md`, load the relevant principle files and pass the **Hard Locks** before editing code.

---

## 1. Objective
- **Desired outcome:** <short, measurable description of the final result you want>
- **Context:** <related project / module / feature>
- **Current phase:** <Explore | Plan | Code | Test | Review | Verification>
- **Principle files to load:** `AGENTS.md` + `.agents/rules/01-general.md` + <child file for the domain>

## 2. Mandatory workflow: Explore → Test-first → Code → Self-review
1. **PRE-FLIGHT CHECK:** Run `pwd`, `git status` and the recent `git log`; log the SHA-256 of `AGENTS.md` and of the loaded principle files; output the list of principle files read and the rules that apply to this task.
2. **Explore:** Open and read the real related code/documentation; do not guess about files you have not opened; summarize the current state and the risks.
3. **Plan:** Lay out the plan as small steps, each step being 1 verifiable unit.
4. **Test-first (Red):** Write/run a test that describes the desired behavior; record the **FAIL** output before making changes.
5. **Code (Green):** Implement the smallest change that makes the test pass; do not change anything outside the scope.
6. **Self-review:** Run the real tests, and run the real app if there is a UI; after **every** diff, output the **VIOLATION DETECTOR** with `PASS`/`FAIL` for each rule, with evidence.
7. **Closing:** Re-verify the SHA-256 checksum before committing; commit only when every rule is `PASS`; push only after the Independent Verifier returns `APPROVED`.

## 3. Pass/Fail criteria
- [ ] **Pass:** <criterion 1 — observable behavior>
- [ ] **Pass:** <criterion 2>
- [ ] **Pass:** All existing tests + new tests are green and not flaky.
- [ ] **Pass:** Every applicable rule in the VIOLATION DETECTOR is `PASS`.
- [ ] **Fail:** <condition that makes the task count as failed, e.g. a regression, data loss, a security flaw>
- [ ] **Fail:** Any rule is `FAIL` without an explicit human override.

## 4. Evidence to submit
- The `[PRE-FLIGHT CHECK]` output and the `[CHECKSUM]` log at session start / before commit.
- The commands run + the real test output (failing before → passing after).
- The `git diff` / `git diff --stat` of the change.
- The `[VIOLATION DETECTOR]` `PASS`/`FAIL` log for each rule, for every diff.
- Screenshots / logs of the real app run (if there is a UI).
- The `[INDEPENDENT VERIFIER VERDICT]` with `APPROVED` before push.

## 5. Clues
- **Related files / directories:** <paths>
- **Build / test / run commands:** <commands>
- **Documentation, issues, error logs:** <link or excerpt>
- **Repo conventions:** <notes on style, architecture, tools>

## 6. Constraints & Escape Hatch
- **Hard invariants (must not be broken):** <e.g. public API, data schema, existing behavior>
- **Out of scope:** <what must not be changed>
- **Limits:** <time, dependencies that must not be added, environment>
- **Hard Locks:** If any rule is `FAIL`, or a checksum is `MISMATCH`, the agent performs a **HARD STOP**: no commit, push or merge; it reports the exact violated rule and waits for an explicit human override.
- **Escape Hatch:** If it loops, gets stuck beyond its control, or lacks information needed for a decision, the agent stops and reports the cause, what it has tried and the question a human must decide — it does not loosen the criteria on its own.


---

## 7. Real Prompt Examples for the 47 Roles

> Each role in `roles-catalog.en.md` has one short, copy-pasteable sample prompt. Adjust file names/endpoints/commands to match your repo, place the sample prompt into **Section 1 (Objective)** of the 6-part template above, and always keep the workflow in Section 2 and the Hard Locks in Section 6. Domains `21`–`25` are loaded in addition for the corresponding specialized roles.

### A. Technical Leadership & Management

#### 1. Tech Lead
> Act as the **Tech Lead**. Load `AGENTS.md`, `01-general`, `02-backend`, `07-review`, `14-documentation`.
> Task: write the plan and a short ADR for the "Sign in with Google OAuth" feature in the Spring Boot backend, stating the rejected options and why, then split it into small PRs of fewer than 40 changed lines.
> Verification gate: the ADR has a "Rejected options" section, every PR in the plan has its own verification criterion, and every rule in the VIOLATION DETECTOR is `PASS`.

#### 2. Staff / Principal Engineer
> Act as a **Staff / Principal Engineer**. Load `AGENTS.md`, `01-general`, `02-backend`, `07-review`, `14-documentation`, `20-distributed-architecture`.
> Task: survey the cross-service HTTP calls in the repo, point out the different retry/timeout approaches that exist, then propose a shared library with timeouts, exponential backoff and jitter.
> Verification gate: the report lists every call site with its real file path; the library has unit tests for retry, timeout and the attempt limit; the RFC spells out the rollout strategy.

#### 3. Engineering Manager
> Act as the **Engineering Manager**. Load `AGENTS.md`, `01-general`, `07-review`, `08-agent-verification`, `16-observability`.
> Task: analyze the PR history of the last 8 weeks with `gh pr list --state merged --json number,createdAt,mergedAt,additions,deletions`, compute the average review lead time and propose a small-PR rule to bring lead time under 1 day.
> Verification gate: the lead-time figures come from real PR data (with the command that was run); the proposal has a weekly tracking metric and an alert threshold if the production error rate rises.

#### 4. Technical Program Manager (TPM)
> Act as the **Technical Program Manager (TPM)**. Load `AGENTS.md`, `01-general`, `07-review`, `14-documentation`, `20-distributed-architecture`.
> Task: plan the migration from REST to gRPC between the 3 services `order`, `inventory` and `payment`, including rollout order, cross-team dependencies, risks and a rollback option for each step.
> Verification gate: the plan has a dependency table, milestones, an owner for each item and measurable completion criteria for each phase.

#### 5. Product Manager (technical)
> Act as the **Product Manager (technical)**. Load `AGENTS.md`, `01-general`, `08-agent-verification`, `10-ui-ux`, `14-documentation`.
> Task: write the spec for a "save search filters" feature, with user stories, acceptance criteria in Given/When/Then form, empty/error/loading states and a success metric.
> Verification gate: every acceptance criterion can be verified by a test or by using the real UI; the out-of-scope items are stated explicitly.

### B. Architecture

#### 6. Solutions Architect
> Act as the **Solutions Architect**. Load `AGENTS.md`, `01-general`, `02-backend`, `06-security`, `13-api-design`, `14-documentation`, `20-distributed-architecture`.
> Task: design the VNPay payment gateway integration for the ordering system: webhook flow, signature verification, idempotency, and handling of late or duplicate webhooks.
> Verification gate: a flow diagram + an API contract with clear error codes; tests for webhooks with an invalid signature and for repeated webhooks; an ADR records the trade-offs.

#### 7. Cloud Architect
> Act as the **Cloud Architect**. Load `AGENTS.md`, `02-backend`, `06-security`, `15-performance`, `16-observability`, `20-distributed-architecture`.
> Task: review the current infrastructure configuration and propose a Kubernetes deployment architecture for the backend with autoscaling on CPU and latency, health checks, resource limits and secret separation.
> Verification gate: the manifests pass `kubeconform` or `kubectl --dry-run=server`; there is a plan to measure p95 latency before/after, and no secret is stored in plaintext.

#### 8. Enterprise Architect
> Act as the **Enterprise Architect**. Load `AGENTS.md`, `02-backend`, `06-security`, `12-database`, `14-documentation`, `20-distributed-architecture`.
> Task: map the internal systems (CRM, ERP, data warehouse) and the customer-data flows between them, then propose a common integration standard and a roadmap to reduce point-to-point connections.
> Verification gate: the map records the data source of each flow, the data owner and the classification of sensitive data; the phased roadmap has completion criteria.

### C. Product Development

#### 9. Backend Engineer
> Act as a **Backend Engineer**. Load `AGENTS.md`, `02-backend`, `03-test`, `06-security`, `12-database`, `13-api-design`.
> Task: add the endpoint `GET /api/v1/orders?status=&page=&size=` in Spring Boot, with pagination, an order-ownership check and parameter validation.
> Verification gate: integration tests for 200, 400 (invalid parameters), 401 and 403 (someone else's order) are green with `mvn -B test`; the query uses an index, checked with `EXPLAIN`.

#### 10. Frontend Engineer
> Act as a **Frontend Engineer**. Load `AGENTS.md`, `03-test`, `09-frontend`, `10-ui-ux`, `11-accessibility`, `15-performance`.
> Task: build the `OrderFilterBar.vue` component (Vue 3 + TypeScript) that syncs filters with the query string and has loading, empty and error states.
> Verification gate: `npm test` is green for all states; navigation works fully by keyboard; an axe check shows no serious issues; screenshots of the real UI are attached.

#### 11. Full-Stack Engineer
> Act as a **Full-Stack Engineer**. Load `AGENTS.md`, `03-test`, `06-security`, `09-frontend`, `12-database`, `13-api-design`.
> Task: implement a "change password" feature end to end: a migration adding the `password_changed_at` column, the `POST /api/v1/account/password` API, and a Vue form that shows validation errors.
> Verification gate: `mvn -B test` and `npm test` are both green; a wrong current password returns 400; other login sessions are invalidated after the change; the real flow in the browser is recorded.

#### 12. Product Engineer
> Act as a **Product Engineer**. Load `AGENTS.md`, `01-general`, `08-agent-verification`, `09-frontend`, `10-ui-ux`, `16-observability`.
> Task: shorten the onboarding flow from 5 steps to 3 and add an analytics event for each step to measure the completion rate.
> Verification gate: the new flow runs for real in the browser; analytics events appear in the logs with the correct names and properties; no regressions in the existing tests.

#### 13. Desktop / Enterprise Applications Developer
> Act as a **Desktop / Enterprise Applications Developer**. Load `AGENTS.md`, `02-backend`, `03-test`, `06-security`, `10-ui-ux`, `12-database`.
> Task: add Excel report export to a Java desktop application (JavaFX), running in the background so the UI does not freeze, and store user settings in a local SQLite database.
> Verification gate: tests confirm the generated Excel file has the right rows/columns; the UI stays responsive while exporting 50,000 rows; the settings file stores no plaintext passwords.

#### 14. Mobile Engineer
> Act as a **Mobile Engineer**. Load `AGENTS.md`, `03-test`, `06-security`, `15-performance`, `17-mobile`, `21-mobile-native`.
> Task: add a notifications list screen to the Android app (Kotlin + Jetpack Compose) with pull-to-refresh, pagination and offline caching with Room.
> Verification gate: ViewModel unit tests and Room tests are green with `./gradlew test`; tokens are stored in EncryptedSharedPreferences/Keystore; the app runs for real on an emulator, with screenshots.

### D. Systems, Hardware & Specialized

#### 15. Embedded Systems Engineer
> Act as an **Embedded Systems Engineer**. Load `AGENTS.md`, `02-backend`, `03-test`, `04-devops`, `06-security`, `15-performance`, `23-embedded-systems`.
> Task: write a driver that reads a temperature sensor over I2C on an STM32, with a timeout when the bus hangs and a CRC check on the received data.
> Verification gate: the firmware builds with no new warnings; host-side unit tests cover the timeout and bad-CRC handling; a RAM/Flash usage report from the map file.

#### 16. Firmware Engineer
> Act as a **Firmware Engineer**. Load `AGENTS.md`, `03-test`, `04-devops`, `06-security`, `15-performance`, `23-embedded-systems`.
> Task: implement secure OTA firmware updates with two A/B partitions, firmware image signature verification and automatic rollback if booting fails.
> Verification gate: a test shows an image with an invalid signature is rejected; a power-loss simulation during writing confirms the device still boots; real boot logs from the device or an emulated board.

#### 17. Systems / Kernel Engineer
> Act as a **Systems / Kernel Engineer**. Load `AGENTS.md`, `02-backend`, `03-test`, `04-devops`, `06-security`, `15-performance`.
> Task: fix a race condition in the lock-free queue of a Rust service when several producers write concurrently, and add a test that reproduces the bug.
> Verification gate: the regression test FAILS before the fix and PASSES after it; `cargo test` and a run under ThreadSanitizer or `loom` report no races.

#### 18. Compiler Engineer
> Act as a **Compiler Engineer**. Load `AGENTS.md`, `02-backend`, `03-test`, `08-agent-verification`, `15-performance`.
> Task: add a constant-folding pass for integer expressions to an in-house compiler, ensuring semantics do not change when there is a division by zero.
> Verification gate: golden tests for the IR before/after optimization; a dedicated division-by-zero test still reports the error as before; the whole compiler test suite is green.

#### 19. Game Developer
> Act as a **Game Developer**. Load `AGENTS.md`, `02-backend`, `03-test`, `10-ui-ux`, `15-performance`, `22-game-development`.
> Task: add a bullet system that uses object pooling in Unity to avoid allocating on every shot, and fix bullets passing through walls at low frame rates.
> Verification gate: the Profiler shows 0 GC allocations per frame during continuous firing; a PlayMode test for collisions at low frame rates is green; a video of real gameplay is recorded.

#### 20. Graphics / Shader Engineer
> Act as a **Graphics / Shader Engineer**. Load `AGENTS.md`, `02-backend`, `03-test`, `15-performance`, `22-game-development`.
> Task: optimize the water shader in Unity URP by reducing texture samples and moving expensive computations to the vertex shader where appropriate.
> Verification gate: before/after screenshots show equivalent visual results; the GPU time of the pass is measured with a profiling tool and is lower than the original.

#### 21. Blockchain / Smart Contract Engineer
> Act as a **Blockchain / Smart Contract Engineer**. Load `AGENTS.md`, `02-backend`, `03-test`, `06-security`, `07-review`, `08-agent-verification`, `24-blockchain-smart-contracts`.
> Task: write a Solidity contract for a token vesting program with a cliff, check for reentrancy and admin-privilege flaws, and work only on a testnet or a local environment.
> Verification gate: `forge test` is green, including tests for the cliff, withdrawing more than the balance and unauthorized admin calls; `slither` reports no high-severity findings; a before/after gas report.

### E. Quality, Release & Reliability

#### 22. QA Engineer
> Act as a **QA Engineer**. Load `AGENTS.md`, `01-general`, `03-test`, `04-devops`, `08-agent-verification`, `11-accessibility`.
> Task: write a test plan for the payment feature covering valid cases, boundary cases, network errors, duplicate payments and an accessibility check of the form.
> Verification gate: every test case has clear steps and an expected result; real execution results are recorded with screenshots; bugs found have reproduction steps.

#### 23. SDET (Software Development Engineer in Test)
> Act as an **SDET**. Load `AGENTS.md`, `03-test`, `07-review`, `08-agent-verification`, `15-performance`.
> Task: build a Playwright end-to-end suite for the login, add-to-cart and checkout flow, replacing fixed `waitForTimeout` calls with waits on state.
> Verification gate: the suite is green on 20 consecutive CI runs (not flaky); the run time is recorded; failing tests save a trace and a screenshot.

#### 24. Release Engineer
> Act as a **Release Engineer**. Load `AGENTS.md`, `03-test`, `07-review`, `08-agent-verification`, `14-documentation`, `16-observability`.
> Task: standardize the release process for version `v1.4.0`: generate the changelog from commits, tag the release, run smoke tests after deploy and prepare the rollback step.
> Verification gate: the changelog matches the real commit list; the post-deploy smoke tests have output; the rollback procedure is rehearsed on staging and the result is recorded.

#### 25. Build Engineer
> Act as a **Build Engineer**. Load `AGENTS.md`, `03-test`, `06-security`, `07-review`, `15-performance`.
> Task: reduce the build time of a multi-module Maven project by enabling parallel builds, using a dependency cache on CI and removing repeated build steps.
> Verification gate: build time before/after is measured at least 3 times in the same environment; the produced artifacts pass the same tests; no security check is disabled.

#### 26. Site Reliability Engineer (SRE)
> Act as a **Site Reliability Engineer (SRE)**. Load `AGENTS.md`, `04-devops`, `15-performance`, `16-observability`, `20-distributed-architecture`.
> Task: define SLOs for the ordering API (99.9% successful requests, p95 under 300 ms) and create multi-window error-budget burn-rate alerts.
> Verification gate: the alert rules pass `promtool check rules`; a fault-injection test on staging makes the alert fire at the right threshold; a runbook is linked from the alert.

#### 27. DevOps Engineer
> Act as a **DevOps Engineer**. Load `AGENTS.md`, `03-test`, `06-security`, `14-documentation`, `16-observability`, `20-distributed-architecture`.
> Task: move the manual deploy pipeline to GitHub Actions with build, test, security scan and automatic staging deploy, while production requires manual approval.
> Verification gate: the pipeline runs for real on a test branch and is green; no secret is printed to the logs; the production deploy step is blocked when the test or security-scan job fails.

#### 28. Platform Engineer
> Act as a **Platform Engineer**. Load `AGENTS.md`, `02-backend`, `06-security`, `13-api-design`, `14-documentation`, `16-observability`.
> Task: create an internal service template (golden path) with a Spring Boot project structure, Dockerfile, CI pipeline, health check and standard logging so a new team can start a service in minutes.
> Verification gate: a sample service is created from the template and builds and runs successfully; the health endpoint returns 200; the getting-started guide is followed step by step.

#### 29. Performance Engineer
> Act as a **Performance Engineer**. Load `AGENTS.md`, `03-test`, `04-devops`, `12-database`, `15-performance`, `16-observability`.
> Task: find why the p95 of `GET /api/v1/products` rose from 120 ms to 800 ms after the latest release, then fix the root cause.
> Verification gate: a profile or `EXPLAIN ANALYZE` identifies the bottleneck; k6 load-test results before/after on the same data show p95 back under 150 ms.

#### 30. Chaos Engineer
> Act as a **Chaos Engineer**. Load `AGENTS.md`, `03-test`, `08-agent-verification`, `16-observability`, `20-distributed-architecture`.
> Task: design and run a chaos experiment on staging: cut the connection between the `order` and `inventory` services for 60 seconds and observe retries, timeouts and the circuit breaker.
> Verification gate: the steady-state hypothesis is written down before the run; scope and abort conditions are clear; error/latency metrics during and after the experiment are collected; the system fully recovers.

#### 31. Incident Commander
> Act as the **Incident Commander**. Load `AGENTS.md`, `04-devops`, `14-documentation`, `16-observability`, `20-distributed-architecture`.
> Task: coordinate an incident where the 5xx error rate spikes after a deploy: set the severity, assign roles, draft status updates and decide whether to roll back or fix forward.
> Verification gate: the incident timeline has accurate timestamps; decisions are based on real monitoring data; a blameless postmortem draft lists corrective actions with owners.

### F. Security

#### 32. Security Engineer / Application Security (AppSec)
> Act as a **Security Engineer / AppSec**. Load `AGENTS.md`, `03-test`, `06-security`, `07-review`, `08-agent-verification`, `25-red-team-adversarial`.
> Task: review the endpoint `GET /api/v1/users/{id}/invoices` for an IDOR flaw, write a test that reproduces user A reading user B's invoices, then fix it with an ownership check.
> Verification gate: the IDOR test FAILS on the old code and PASSES after the fix; legitimate access still returns 200; testing happens only on a local or authorized staging environment.

#### 33. DevSecOps Engineer
> Act as a **DevSecOps Engineer**. Load `AGENTS.md`, `03-test`, `06-security`, `07-review`, `16-observability`.
> Task: add secret scanning (gitleaks) and dependency/image scanning (Trivy) to the CI pipeline, blocking PRs when a secret or a Critical vulnerability is found.
> Verification gate: a test PR containing a fake secret is blocked; a clean PR passes; a time-limited exception process is documented.

#### 34. Privacy Engineer
> Act as a **Privacy Engineer**. Load `AGENTS.md`, `02-backend`, `06-security`, `12-database`, `16-observability`, `18-data-engineering`.
> Task: review the user sign-up data flow, remove unnecessary PII, mask email addresses and phone numbers in logs, and build a mechanism that deletes user data on request.
> Verification gate: searching the logs after a real run of the flow finds no full email addresses/phone numbers; tests confirm the user's data is deleted or anonymized in every related table.

### G. Data & AI

#### 35. Database Administrator (DBA)
> Act as a **Database Administrator (DBA)**. Load `AGENTS.md`, `06-security`, `12-database`, `15-performance`, `16-observability`.
> Task: add an index for a slow query on the `orders` table (filtered by `customer_id` and `created_at`) and rehearse a restore from the latest backup in a test environment.
> Verification gate: `EXPLAIN ANALYZE` before/after shows the index is used and the time drops; the restore rehearsal succeeds with row counts matching the original; the migration follows Expand & Contract.

#### 36. Data Engineer
> Act as a **Data Engineer**. Load `AGENTS.md`, `03-test`, `12-database`, `16-observability`, `18-data-engineering`.
> Task: build a daily pipeline that loads order data from PostgreSQL into the data warehouse, idempotent so reruns create no duplicates, with input data-quality checks.
> Verification gate: running the pipeline twice in a row gives the same row count; tests catch records with missing keys or wrong types; logs show rows read/written and run time.

#### 37. Analytics Engineer
> Act as an **Analytics Engineer**. Load `AGENTS.md`, `03-test`, `12-database`, `14-documentation`, `18-data-engineering`.
> Task: build the dbt model `fct_daily_revenue` from order and payment data, define net revenue after refunds and add data tests.
> Verification gate: `dbt build` is green, including `unique`, `not_null` and relationship tests; the metric definition is documented; the figures are reconciled against a manual check query.

#### 38. Data Scientist
> Act as a **Data Scientist**. Load `AGENTS.md`, `01-general`, `08-agent-verification`, `15-performance`, `18-data-engineering`, `19-ai-ml-integration`.
> Task: analyze the 30-day user churn rate and test the hypothesis that users who do not complete onboarding churn more, avoiding leakage of future data.
> Verification gate: rerunning the notebook from scratch gives the same results; sample size, confidence intervals and limitations are stated; conclusions do not go beyond the data.

#### 39. Machine Learning Engineer
> Act as a **Machine Learning Engineer**. Load `AGENTS.md`, `03-test`, `15-performance`, `16-observability`, `18-data-engineering`, `19-ai-ml-integration`.
> Task: package a support-ticket classification model as an inference service with model versioning, input validation, batch inference and latency monitoring.
> Verification gate: tests show malformed input returns a 4xx error; inference p95 latency is measured; the service's predictions match the original model on a sample set.

#### 40. Applied Scientist / Research Scientist
> Act as an **Applied Scientist / Research Scientist**. Load `AGENTS.md`, `08-agent-verification`, `14-documentation`, `15-performance`, `19-ai-ml-integration`.
> Task: compare two retrieval methods for the RAG system (BM25 and embeddings) on the same evaluation question set, measuring recall@10 and MRR.
> Verification gate: the experiment records the seed, data version and configuration; results include a comparison table and error analysis; the report states limitations and how to reproduce it.

#### 41. Applied AI / Prompt Engineer
> Act as an **Applied AI / Prompt Engineer**. Load `AGENTS.md`, `06-security`, `08-agent-verification`, `15-performance`, `19-ai-ml-integration`.
> Task: improve the prompt that classifies support requests into 6 categories, add few-shot examples and a fixed JSON output format, and guard against prompt injection from ticket content.
> Verification gate: run an eval set of at least 100 labeled tickets before/after and report accuracy; output always parses as JSON; tickets containing malicious instructions do not change the behavior.

### H. Documentation, Community, Design & IT Operations

#### 42. Technical Writer
> Act as a **Technical Writer**. Load `AGENTS.md`, `08-agent-verification`, `11-accessibility`, `13-api-design`, `14-documentation`.
> Task: write a quick-start guide for the `/api/v1/orders` API: authentication, creating an order, looking up an order, with `curl` examples and an error-code table.
> Verification gate: every `curl` command in the guide is run for real against the test environment and returns the documented result; illustrative images have alt text.

#### 43. DevRel / Developer Advocate
> Act as a **DevRel / Developer Advocate**. Load `AGENTS.md`, `10-ui-ux`, `13-api-design`, `14-documentation`.
> Task: build a sample project that integrates the payment SDK in 10 minutes, with a step-by-step README, and record the points where developers easily make mistakes.
> Verification gate: a newcomer following the README on a clean machine gets the sample project running; common errors and their fixes are recorded from the real trial run.

#### 44. Forward Deployed Engineer
> Act as a **Forward Deployed Engineer**. Load `AGENTS.md`, `01-general`, `06-security`, `13-api-design`, `14-documentation`, `20-distributed-architecture`.
> Task: integrate a customer's system with the internal API: write a converter from the CSV exported by the customer's ERP to the API format, handling character encoding and missing fields.
> Verification gate: running the converter on the customer's real sample file (anonymized) loses no records; bad records are reported with their line numbers; credentials are not in the code.

#### 45. UX / Design Engineer
> Act as a **UX / Design Engineer**. Load `AGENTS.md`, `09-frontend`, `10-ui-ux`, `11-accessibility`, `15-performance`.
> Task: redesign the account settings page according to the design system: group the settings, unify spacing and typography, and add save-success and save-failure states.
> Verification gate: before/after screenshots on desktop and mobile; color contrast meets WCAG AA; keyboard navigation has a clearly visible focus.

#### 46. Network Engineer
> Act as a **Network Engineer**. Load `AGENTS.md`, `04-devops`, `06-security`, `15-performance`, `16-observability`, `20-distributed-architecture`.
> Task: diagnose intermittent connection failures between the application cluster and the database over the VPN, checking MTU, latency, packet loss and firewall rules.
> Verification gate: real `ping`, `traceroute`, `mtr` and MTU-check results are recorded; the cause is confirmed by reproducing it; the configuration change has a rollback plan.

#### 47. IT Support / Systems Administrator
> Act as an **IT Support / Systems Administrator**. Load `AGENTS.md`, `04-devops`, `06-security`, `14-documentation`, `16-observability`.
> Task: handle a ticket where several employees cannot sign in to the internal system after a password-policy change, find the cause and restore access safely.
> Verification gate: real authentication logs identify the cause; a test account signs in successfully after the fix; no password resets or permission grants beyond what is needed; prevention guidance is documented.
