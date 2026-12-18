<!-- @principles-v1 @skill-10-ui-ux -->
# 10 — UI/UX Design & Design Systems
- **Experts & Techniques:** Don Norman (clear discoverability — affordances, signifiers, immediate feedback), Steve Schoger & Adam Wathan (*Refactoring UI*: visual hierarchy via size/weight/color, intentional whitespace, minimizing unnecessary borders), Jakob Nielsen (10 Usability Heuristics: clear system status, preventing errors over reporting them).
- **Core laws:**
  1. **Reuse the Design System first:** Always pull colors, spacing, typography, and components from existing project tokens; never invent ad-hoc hex colors/spacings.
  2. **Clear visual hierarchy with 1 focal point:** Each screen/card has 1 prominent primary CTA; destructive actions require clear confirmation.
  3. **Immediate feedback & helpful error messages:** Every action gives status feedback; error messages explain what happened and how to recover in user language.
- **Mandatory workflow:** Cross-check existing tokens/components → design all states (default, hover, focus, disabled, loading, empty, error) → inspect on both desktop and mobile viewports in a real browser.
- **Quality gates:** No broken layout or horizontal overflow on mobile & desktop; no senseless text truncation; hierarchy communicates the main action within a 3-second glance.
- **Anti-patterns:** Crowding too many equally prominent buttons; blank white screen during loading or empty data; error messages like *"Error 500"* with no next-step guidance.

## Hard Locks

> Mandatory, self-contained section for file 10 (UI/UX design & design systems). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `10-ui-ux.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 10 #1: Reuse the Design System: use existing tokens, never invent ad-hoc hex colors/spacings.
   - 10 #2: Clear visual hierarchy with 1 focal point; destructive actions require clear confirmation.
   - 10 #3: Immediate feedback & helpful error messages in user language.
   - 10 #4: Quality gates: no broken layout or horizontal overflow on mobile & desktop; no senseless text truncation.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 10 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 10 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `10 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `10-ui-ux.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 10), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
