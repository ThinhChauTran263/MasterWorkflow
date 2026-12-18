<!-- @principles-v1 @skill-17-mobile -->
# 17 — Mobile Development (Android / iOS)
- **Experts & Techniques:** Jake Wharton (idiomatic Android/Kotlin, strict thread/memory discipline, leak prevention), Paul Hudson (idiomatic Swift/iOS, lean declarative UI and safe lifecycle management).
- **Core laws:**
  1. **Never block the Main/UI Thread:** Run all network, disk, large JSON parsing, and DB work on background threads/coroutines; maintain smooth 60/120fps frames.
  2. **Respect lifecycle & offline-first:** Handle backgrounding, rotation, OS memory reclamation, and sudden network loss properly; cache sensibly and sync safely.
  3. **Conserve battery, RAM & storage:** Cancel subscriptions/jobs with lifecycle, load images sized to display bounds, request permissions just-in-time with clear rationale.
- **Mandatory workflow:** Check screen lifecycle & data flow → write unit tests for ViewModel/logic → build and test on a real emulator/device (including weak/offline network and rotation scenarios).
- **Quality gates:** Zero crashes/ANRs, zero memory leaks on touched screens, stable behavior across offline toggle and app relaunch.
- **Anti-patterns:** Running I/O on the Main Thread; holding `Activity`/`Context` references in singletons causing memory leaks; requesting all sensitive permissions on the first launch screen.

## Hard Locks

> Mandatory, self-contained section for file 17 (mobile development). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `17-mobile.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 17 #1: Never block the Main/UI Thread.
   - 17 #2: Respect lifecycle & offline-first.
   - 17 #3: Conserve battery, RAM & storage; request permissions just-in-time.
   - 17 #4: Quality gates: zero crashes/ANRs, zero memory leaks, stable across offline toggle and app relaunch.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 17 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 17 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `17 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `17-mobile.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 17), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
