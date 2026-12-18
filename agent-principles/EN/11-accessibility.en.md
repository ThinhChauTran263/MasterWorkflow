<!-- @principles-v1 @skill-11-accessibility -->
# 11 — Accessibility (a11y)
- **Experts & Techniques:** Heydon Pickering (*Inclusive Components*: semantic HTML first, resilient structure), Sara Soueidan (WCAG-compliant ARIA, keyboard focus management, real-world contrast).
- **Core laws:**
  1. **Semantic HTML before ARIA:** Use proper `<button>`, `<a href>`, `<label>`, `<main>`, `<nav>`, and heading order `h1`→`h2`→`h3`; add ARIA only when native HTML cannot express it.
  2. **100% keyboard operable:** Every button, form, dropdown, and modal must work with `Tab`/`Enter`/`Esc`, show a clear `:focus-visible` ring, and trap focus inside modals.
  3. **Contrast & text alternatives:** Meet at least WCAG AA (4.5:1 for normal text, 3:1 for large text/UI); content images have descriptive `alt`, icon-only buttons have `aria-label`.
- **Mandatory workflow:** Inspect semantic HTML tree → navigate the entire new flow using keyboard only → check color contrast and form/error labels (`aria-describedby`).
- **Quality gates:** Zero automated a11y errors (axe/linter); core flows completable entirely via keyboard; never rely solely on color to convey errors/status.
- **Anti-patterns:** Attaching `onClick` to `<div>`/`<span>` instead of `<button>`; removing `outline: none` without a replacement focus ring; using `placeholder` in place of `<label>`.

## Hard Locks

> Mandatory, self-contained section for file 11 (accessibility (a11y)). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `11-accessibility.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 11 #1: Semantic HTML before ARIA.
   - 11 #2: 100% keyboard operable: Tab/Enter/Esc, :focus-visible, focus trapped inside modals.
   - 11 #3: At least WCAG AA contrast; images have alt, icon-only buttons have aria-label.
   - 11 #4: Quality gates: zero automated a11y errors (axe/linter); never rely solely on color.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 11 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 11 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `11 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `11-accessibility.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 11), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
