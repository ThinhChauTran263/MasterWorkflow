<!-- @principles-v2 @skill-07-review -->
# 07 — PR & Code Review Standards
- **Experts & Techniques:** Gergely Orosz (smaller PRs to relieve code review bottlenecks, blast-radius-tiered review), Addy Osmani (100% ownership of AI-written code — never commit what you cannot explain), Kent Beck (separating `structural` vs `behavioral` commits), Boris Cherny (lock Plan first, run `code-simplifier` / review before PR).
- **Core rules:**
  - **07#1 Stacked Narrow PRs:** Each PR contains only 1 logical unit, targeting **< 40 meaningful changed lines** (excluding auto-generated files/fixtures).
  - **07#2 Surgical Changes:** Every line in `git diff` must trace directly to the request; do not casually reformat unrelated files.
  - **07#3 Blast Radius Classification:** Clearly mark Low / Medium / High (core files, auth, payments, DB migrations require thorough human review).
  - **07#4 Own every line:** never commit AI-written code you cannot explain line by line (Addy Osmani).
  - **07#5 Structure and behaviour apart:** each commit is either structural (rename, move, tidy) or behavioural, never both (Kent Beck).
  - **07#6 Plan locked, simplify before PR:** agree the plan before coding and run a simplification and review pass over the diff before opening the PR (Boris Cherny).
- **Mandatory workflow:** Run `git diff --stat` to self-check change size → inspect every diff line (strip dead code, comments violating the 99% ban, debug logs) → fill all 5 PR contract sections (Why, What, Blast Radius, Verification Evidence, Rollback).
- **07#QG Quality gates:** Clean diff, green CI, PR description contains real execution evidence, commits separate structure from behavior.
- **Anti-patterns:** Thousand-line PRs bundling multiple features; empty PR descriptions or just *"fix bug"*; pushing unread generated code for someone else to find bugs in.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
