<!-- @principles-v2 @skill-09-frontend -->
# 09 — Frontend & UI Architecture
- **Experts & Techniques:** Evan You (clean, explicit reactivity, Composition/reusable logic extraction in Vue), Rich Harris (shipping less unnecessary JavaScript to the browser, favoring web platform standards), Dan Abramov (one-way data flow, single source of truth for state, avoiding unnecessary effects).
- **Core rules:**
  - **09#1 Single source of truth for state:** Compute derived state directly instead of manually syncing via effects/watchers that cause state drift bugs.
  - **09#2 Small, focused components:** Separate API/data-fetching layers from pure presentational components.
  - **09#3** Always handle all 4 UI states for async data: **loading, empty, error, success** (with cancellation of stale requests to prevent race conditions).
  - **09#4 Ship less JavaScript:** use web platform features (native elements, HTML forms, CSS) before adding a library or client code (Rich Harris).
  - **09#5 Extract reusable logic:** move shared stateful logic into composables/hooks with explicit reactive inputs and outputs instead of copying it between components (Evan You).
- **Mandatory workflow:** Check existing design tokens/components in the repo → define minimal props/state → write user-interaction tests → run the real app in a browser and verify zero console errors + responsiveness.
- **09#QG Quality gates:** Zero browser console errors/warnings; no leaked event listeners/timers; green typecheck and component/E2E tests; real UI visually verified/screenshotted.
- **Anti-patterns:** Duplicating derived state and patching it with `useEffect`/`watch`; cramming API calls, business logic, and 500 lines of template into one component; ignoring network error states.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
