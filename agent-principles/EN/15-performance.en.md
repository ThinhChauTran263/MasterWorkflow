<!-- @principles-v1 @skill-15-performance -->
# 15 — Performance & Optimization
- **Experts & Techniques:** Brendan Gregg (*Systems Performance*: USE method — Utilization, Saturation, Errors; flame graphs, measure before guessing), Addy Osmani (Web Performance & Core Web Vitals: LCP, INP, CLS, cutting unused JS and optimizing the critical path).
- **Core laws:**
  1. **Measure First:** Never guess bottlenecks by eyeballing code; every optimization requires before/after baseline measurements (with run counts and p50/p95/p99 distribution).
  2. **Optimize the critical path:** Fix the largest bottleneck (algorithm, I/O/DB query, bundle size, redundant renders) before micro-optimizing.
  3. **Simplicity trade-off:** A tiny speedup is not worth ugly, hard-to-maintain complexity (Karpathy's Simplicity Criterion).
- **Mandatory workflow:** Build a repeatable benchmark → profile to locate the exact bottleneck → lock correctness invariants (green tests) → apply optimization → re-measure before/after and rule out noise.
- **Quality gates:** Before/after numbers measured in the same environment; all correctness tests still green; no abnormal memory growth or resource leaks.
- **Anti-patterns:** Premature optimization without measurements; adding complex caching layers that cause stale data instead of fixing a slow query; reporting only 1 best run while ignoring variance.

## Hard Locks

> Mandatory, self-contained section for file 15 (performance & optimization). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `15-performance.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 15 #1: Measure First: before/after baselines with p50/p95/p99.
   - 15 #2: Optimize the critical path: fix the largest bottleneck first.
   - 15 #3: Simplicity trade-off (Karpathy's Simplicity Criterion).
   - 15 #4: Quality gates: before/after numbers from the same environment; correctness tests still green; no resource leaks.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 15 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 15 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `15 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `15-performance.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 15), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
