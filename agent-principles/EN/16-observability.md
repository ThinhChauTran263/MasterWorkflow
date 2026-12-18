<!-- @principles-v1 @skill-16-observability -->
# 16 — Observability & SRE
- **Experts & Techniques:** Charity Majors (*Observability Engineering*: context-rich structured events, high-cardinality debugging), Betsy Beyer & Google SRE (4 Golden Signals: Latency, Traffic, Errors, Saturation; SLOs and Error Budgets).
- **Core laws:**
  1. **Structured Logging with Correlation IDs:** Emit consistent JSON/key-value logs always carrying `request_id`/`trace_id` for cross-service tracing; never log secrets/PII.
  2. **Measure the 4 Golden Signals & user symptoms:** Prioritize metrics reflecting real user experience (error rate, p95/p99 latency, traffic, resource saturation).
  3. **Actionable alerts only:** Page/alert only on user impact or SLO error-budget burn, always paired with a runbook.
- **Mandatory workflow:** Identify critical failure points of the new feature → add structured logs, metrics, and trace spans at I/O boundaries → verify emitted log/metric format on the running app.
- **Quality gates:** When triggering a simulated error, logs/traces pinpoint the root cause within minutes; no log spam inside hot loops.
- **Anti-patterns:** Scattered context-free `console.log`/`System.out.println`; logging tokens/passwords; paging all night on 70% CPU when users are unaffected.

## Hard Locks

> Mandatory, self-contained section for file 16 (observability & SRE). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `16-observability.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 16 #1: Structured Logging with Correlation IDs; never log secrets/PII.
   - 16 #2: Measure the 4 Golden Signals & user symptoms.
   - 16 #3: Actionable alerts only, paired with a runbook.
   - 16 #4: Quality gates: logs/traces pinpoint the root cause within minutes; no log spam inside hot loops.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 16 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 16 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `16 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `16-observability.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 16), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
