<!-- @principles-v2 @skill-01-general -->
# 01 — Core Rules (Always Loaded)
- **Experts & Techniques:** Lauren Tan (5-part framework, 99% comment ban, delusional prompts, prove empirically, Overnight Contract), Andrej Karpathy (declarative goals, context engineering), Simon Willison (First run the tests, execute-before-trusting), Anthropic (Explore–Plan–Code, `<investigate_before_answering>`), OpenAI (`<persistence>`, `<output_contract>`, `<completeness_contract>`).
- **Core rules:**
  - **01#1 Task frame:** every M/L task states Goal (declarative and measurable, Karpathy), Pass/fail criteria, Evidence to deliver, Constraints (with context and clues: files, commands, hard invariants, out of scope). These are Lauren Tan's 5 parts, with Context folded into Constraints. Missing and high impact → ask; otherwise state the assumption.
  - **01#2 Comments say why:** a comment only explains what the code cannot say (external constraint: issue/RFC link, platform quirk, license, public API doc, tool directive such as `prettier-ignore`). Measurable: every comment in changed code names such a reason; about 1% or fewer of changed lines are comments (public API docs excluded; Lauren Tan's 99% comment ban).
  - **01#3 Root cause, zero regression:** fix at the root, not the symptom. When a goal is a multiple (10×–100×), write the baseline and target numbers and look for the architectural fix first (Lauren Tan's delusional prompts). Hard invariants and all existing tests stay green.
  - **01#4 Investigate before answering:** never speculate about files you have not opened; *"it compiles"* is not evidence.
  - **01#5 Long unattended runs (Overnight Contract):** before starting, write the contract (goal, done check, allowed actions, stop conditions of HL-3 + HL-7, report to leave) and log each verified unit in `agent-progress.md`.
  - **01#6 Persist until done:** keep going until the pass/fail criteria are met (prove it empirically) or an HL-3 + HL-7 stop condition applies; the final report lists everything not done (OpenAI `<persistence>`, `<completeness_contract>`).
- **Mandatory workflow:** S: read → change → run the verify command → report. M/L: session declaration → `pwd`/`git status`/`git log` → run the baseline tests first (Simon Willison) → Explore → Plan → Red→Green TDD (locked tests) → run the real app if there is a UI → (L: independent verifier, HL-5) → final report.
- **01#QG Quality gates:** Every pass/fail criterion green with real output; if looping or stuck beyond control, use the **Escape Hatch** = the HL-3 + HL-7 stop report (cause, what was tried, decision needed).
- **Final report** (OpenAI `<output_contract>`): Done / Evidence (command + real output) / Not done and risks / Decisions needed.
- **Anti-patterns:** Asking trivial questions about reversible actions; silently relaxing finish criteria; writing comments to excuse workarounds; reporting *"all tests pass"* without logs.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
