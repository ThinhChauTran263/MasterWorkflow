<!-- @principles-v2 @skill-04-devops -->
# 04 — CI/CD, Pipeline & Infrastructure
- **Experts & Techniques:** DHH / 37signals (simple, self-reliant infrastructure, avoiding unnecessary complexity), Gene Kim & Jez Humble (Continuous Delivery, repeatable deployment pipelines, fast feedback), Mitchell Hashimoto (Harness Engineering: permanently blocking recurring agent mistakes via scripts/CI).
- **Core rules:**
  - **04#1** Every build, test, lint, and deploy step must run via **1 identical repeatable command** between local machine and CI.
  - **04#2** Shift quality gates left: fast checks run pre-commit/early CI, heavy checks run before merge.
  - **04#3** Separate environment configuration from code (env vars / secrets manager); every deployment must have an immediate rollback path.
  - **04#4 Block recurring mistakes in the harness:** when a mistake by an agent or a human repeats, add a script, lint or CI check that blocks it for good (Mitchell Hashimoto).
  - **04#5 Simple, self-reliant infrastructure:** pick the simplest setup the team can run itself; add a managed service or another layer only for a measured need (DHH / 37signals).
- **Mandatory workflow:** Inspect current CI workflows → add/update automated checks → test locally before pushing → verify green pipeline on PR.
- **04#QG Quality gates:** Deterministic pipeline (no manual state dependencies); lockfile pins versions; PR size check and branch protection (`CODEOWNERS` + required checks) in place.
- **Anti-patterns:** Editing config directly on servers (*ClickOps*); hardcoding personal machine paths or secrets into workflows; disabling CI steps just to merge faster.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
