<!-- @principles-v1 @skill-09-frontend -->
# 09 — Frontend & UI Architecture
- **Experts & Techniques:** Evan You (clean, explicit reactivity, Composition/reusable logic extraction in Vue), Rich Harris (shipping less unnecessary JavaScript to the browser, favoring web platform standards), Dan Abramov (one-way data flow, single source of truth for state, avoiding unnecessary effects).
- **Core laws:**
  1. **Single source of truth for state:** Compute derived state directly instead of manually syncing via effects/watchers that cause state drift bugs.
  2. **Small, focused components:** Separate API/data-fetching layers from pure presentational components.
  3. Always handle all 4 UI states for async data: **loading, empty, error, success** (with cancellation of stale requests to prevent race conditions).
- **Mandatory workflow:** Check existing design tokens/components in the repo → define minimal props/state → write user-interaction tests → run the real app in a browser and verify zero console errors + responsiveness.
- **Quality gates:** Zero browser console errors/warnings; no leaked event listeners/timers; green typecheck and component/E2E tests; real UI visually verified/screenshotted.
- **Anti-patterns:** Duplicating derived state and patching it with `useEffect`/`watch`; cramming API calls, business logic, and 500 lines of template into one component; ignoring network error states.

## Hard Locks

> Mandatory, self-contained section for file 09 (frontend & UI architecture). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `09-frontend.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 09 #1: Single source of truth for state; compute derived state directly.
   - 09 #2: Small, focused components; separate API-fetching layers from presentational components.
   - 09 #3: All 4 UI states: loading, empty, error, success; cancel stale requests to prevent race conditions.
   - 09 #4: Quality gates: zero browser console errors/warnings; no leaked listeners/timers; real UI verified.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 09 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 09 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `09 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `09-frontend.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 09), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
