<!-- @principles-v2 @skill-15-performance -->
# 15 — Performance & Optimization
- **Experts & Techniques:** Brendan Gregg (*Systems Performance*: USE method — Utilization, Saturation, Errors; flame graphs, measure before guessing), Addy Osmani (Web Performance & Core Web Vitals: LCP, INP, CLS, cutting unused JS and optimizing the critical path).
- **Core rules:**
  - **15#1 Measure First:** Never guess bottlenecks by eyeballing code; every optimization requires before/after baseline measurements (with run counts and p50/p95/p99 distribution).
  - **15#2 Optimize the critical path:** Fix the largest bottleneck (algorithm, I/O/DB query, bundle size, redundant renders) before micro-optimizing.
  - **15#3 Simplicity trade-off:** A tiny speedup is not worth ugly, hard-to-maintain complexity (Karpathy's Simplicity Criterion).
  - **15#4 Method, not guesswork:** on servers walk the USE method (utilization, saturation, errors) per resource and read flame graphs; on web pages track LCP, INP and CLS and cut unused JS from the critical path (Brendan Gregg, Addy Osmani).
- **Mandatory workflow:** Build a repeatable benchmark → profile to locate the exact bottleneck → lock correctness invariants (green tests) → apply optimization → re-measure before/after and rule out noise.
- **15#QG Quality gates:** Before/after numbers measured in the same environment; all correctness tests still green; no abnormal memory growth or resource leaks.
- **Anti-patterns:** Premature optimization without measurements; adding complex caching layers that cause stale data instead of fixing a slow query; reporting only 1 best run while ignoring variance.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
