<!-- @principles-v2 @skill-10-ui-ux -->
# 10 — UI/UX Design & Design Systems
- **Experts & Techniques:** Don Norman (clear discoverability — affordances, signifiers, immediate feedback), Steve Schoger & Adam Wathan (*Refactoring UI*: visual hierarchy via size/weight/color, intentional whitespace, minimizing unnecessary borders), Jakob Nielsen (10 Usability Heuristics: clear system status, preventing errors over reporting them).
- **Core rules:**
  - **10#1 Reuse the Design System first:** Always pull colors, spacing, typography, and components from existing project tokens; never invent ad-hoc hex colors/spacings.
  - **10#2 Clear visual hierarchy with 1 focal point:** Each screen/card has 1 prominent primary CTA; destructive actions require clear confirmation.
  - **10#3 Immediate feedback & helpful error messages:** Every action gives status feedback; error messages explain what happened and how to recover in user language.
  - **10#4 Hierarchy without clutter:** build hierarchy with size, weight and color first, and group content with whitespace instead of borders (Steve Schoger & Adam Wathan, *Refactoring UI*).
  - **10#5 Prevent errors, show what is possible:** constrain inputs and use safe defaults so errors cannot happen; controls show they are interactive (affordances, signifiers) (Jakob Nielsen, Don Norman).
- **Mandatory workflow:** Cross-check existing tokens/components → design all states (default, hover, focus, disabled, loading, empty, error) → inspect on both desktop and mobile viewports in a real browser.
- **10#QG Quality gates:** No broken layout or horizontal overflow on mobile & desktop; no senseless text truncation; hierarchy communicates the main action within a 3-second glance.
- **Anti-patterns:** Crowding too many equally prominent buttons; blank white screen during loading or empty data; error messages like *"Error 500"* with no next-step guidance.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
