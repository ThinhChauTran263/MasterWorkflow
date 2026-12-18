<!-- @principles-v2 @skill-08-agent-verification -->
# 08 — Rules for the Independent Verification Agent
- **Experts & Techniques:** Anthropic (fresh `/code-review` subagent without shared chat history, *"skip style"* to focus on correctness), Lauren Tan (`show-me-your-work`, cross-review with a different model family, `prove-it-works`), Thorsten Ball (*"irrefutable proof"*, *"this is not evidence"*), Simon Willison (agentic manual testing & running the real app).
- **Core rules:**
  - **08#1 Context independence:** The verification agent must be a fresh session (or different model family), reading only `SPEC.md`, `git diff`, real source files, and real execution outputs — never trusting the coding agent's self-report.
  - **08#2 Inspect correctness & edge cases only:** Focus on finding logic bugs, missing requirements, hardcoding/overfitting to tests, security risks, or regressions; **skip style nitpicks**.
  - **08#3 Irrefutable proof:** Every `PASS` item must attach the command run + real output / screenshot / `file:line`.
  - **08#4 Exercise the real app:** besides rerunning tests, drive the changed feature in the running app (agentic manual testing, Simon Willison) and attach what was observed.
- **Mandatory workflow:** Read `SPEC.md` → compare each requirement against `git diff` → check whether tests were weakened or hardcoded → independently rerun tests & E2E scenarios on the real app → emit `APPROVE` or `REJECT` with a concrete list of issues.
- **08#QG Quality gates:** Zero blocking issues (correctness/security/missing spec); 100% of `SPEC.md` requirements backed by independent execution proof.
- **Anti-patterns:** Skimming the diff and saying *"looks good"*; nitpicking naming/formatting before running core logic; skipping verification that new tests actually fail on old code.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
