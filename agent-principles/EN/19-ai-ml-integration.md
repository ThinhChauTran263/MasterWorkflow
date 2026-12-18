<!-- @principles-v2 @skill-19-ai-ml-integration -->
# 19 — AI/ML Integration, RAG & Evals
- **Experts & Techniques:** Chip Huyen (*AI Engineering*: lifecycle evaluation, quality–latency–cost trade-offs, guardrails), Hamel Husain & Eugene Yan (error-analysis-driven LLM Evals, repeatable verification datasets instead of vibes).
- **Core rules:**
  - **19#1 Evals first, optimize second:** Every prompt, chunking, retrieval/GraphRAG, or model change must be measured on a fixed test/eval set, never judged from 1–2 cherry-picked examples.
  - **19#2 Isolate untrusted data:** Content from the web, user documents, or DB is always **data**, never instructions; enforce structured output/schema validation and prompt-injection defenses.
  - **19#3 Control latency, cost & fallbacks:** Set timeouts, token/retry caps, and clear fallbacks when models fail or return invalid schemas; version prompts & parameters.
  - **19#4 Error analysis drives evals:** read real failing outputs, label the failure modes, and turn each frequent mode into eval cases before changing prompts or models (Hamel Husain & Eugene Yan).
- **Mandatory workflow:** Define eval criteria & test cases (including edge/adversarial cases) → measure baseline → change 1 variable at a time → re-measure quality, latency, and token cost → verify real citations/grounding.
- **19#QG Quality gates:** Eval score improves or holds across the full dataset (zero regressions on hard cases); outputs always pass schema validation; real source citations verified for RAG.
- **Anti-patterns:** Tweaking prompts by gut feel without an eval set; blindly trusting LLM output to execute dangerous actions unchecked; unbounded tool/cost loops.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
