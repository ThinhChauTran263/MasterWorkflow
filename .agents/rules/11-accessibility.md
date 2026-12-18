<!-- @principles-v2 @skill-11-accessibility -->
# 11 — Accessibility (a11y)
- **Experts & Techniques:** Heydon Pickering (*Inclusive Components*: semantic HTML first, resilient structure), Sara Soueidan (WCAG-compliant ARIA, keyboard focus management, real-world contrast).
- **Core rules:**
  - **11#1 Semantic HTML before ARIA:** Use proper `<button>`, `<a href>`, `<label>`, `<main>`, `<nav>`, and heading order `h1`→`h2`→`h3`; add ARIA only when native HTML cannot express it.
  - **11#2 100% keyboard operable:** Every button, form, dropdown, and modal must work with `Tab`/`Enter`/`Esc`, show a clear `:focus-visible` ring, and trap focus inside modals.
  - **11#3 Contrast & text alternatives:** Meet at least WCAG AA (4.5:1 for normal text, 3:1 for large text/UI); content images have descriptive `alt`, icon-only buttons have `aria-label`.
- **Mandatory workflow:** Inspect semantic HTML tree → navigate the entire new flow using keyboard only → check color contrast and form/error labels (`aria-describedby`).
- **11#QG Quality gates:** Zero automated a11y errors (axe/linter); core flows completable entirely via keyboard; never rely solely on color to convey errors/status.
- **Anti-patterns:** Attaching `onClick` to `<div>`/`<span>` instead of `<button>`; removing `outline: none` without a replacement focus ring; using `placeholder` in place of `<label>`.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
