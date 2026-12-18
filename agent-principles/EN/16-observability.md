<!-- @principles-v2 @skill-16-observability -->
# 16 — Observability & SRE
- **Experts & Techniques:** Charity Majors (*Observability Engineering*: context-rich structured events, high-cardinality debugging), Betsy Beyer & Google SRE (4 Golden Signals: Latency, Traffic, Errors, Saturation; SLOs and Error Budgets).
- **Core rules:**
  - **16#1 Structured Logging with Correlation IDs:** Emit consistent JSON/key-value logs always carrying `request_id`/`trace_id` for cross-service tracing; never log secrets/PII.
  - **16#2 Measure the 4 Golden Signals & user symptoms:** Prioritize metrics reflecting real user experience (error rate, p95/p99 latency, traffic, resource saturation).
  - **16#3 Actionable alerts only:** Page/alert only on user impact or SLO error-budget burn, always paired with a runbook.
  - **16#4 Wide, high-cardinality events:** emit one context-rich event per request or unit of work with fields such as user, tenant, build and feature flag, so any slice can be queried while debugging (Charity Majors).
- **Mandatory workflow:** Identify critical failure points of the new feature → add structured logs, metrics, and trace spans at I/O boundaries → verify emitted log/metric format on the running app.
- **16#QG Quality gates:** When triggering a simulated error, logs/traces pinpoint the root cause within minutes; no log spam inside hot loops.
- **Anti-patterns:** Scattered context-free `console.log`/`System.out.println`; logging tokens/passwords; paging all night on 70% CPU when users are unaffected.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
