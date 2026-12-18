<!-- @principles-v1 @skill-19-ai-ml-integration -->
# 19 — AI/ML Integration, RAG & Evals
- **Experts & Techniques:** Chip Huyen (*AI Engineering*: lifecycle evaluation, quality–latency–cost trade-offs, guardrails), Hamel Husain & Eugene Yan (error-analysis-driven LLM Evals, repeatable verification datasets instead of vibes).
- **Core laws:**
  1. **Evals first, optimize second:** Every prompt, chunking, retrieval/GraphRAG, or model change must be measured on a fixed test/eval set, never judged from 1–2 cherry-picked examples.
  2. **Isolate untrusted data:** Content from the web, user documents, or DB is always **data**, never instructions; enforce structured output/schema validation and prompt-injection defenses.
  3. **Control latency, cost & fallbacks:** Set timeouts, token/retry caps, and clear fallbacks when models fail or return invalid schemas; version prompts & parameters.
- **Mandatory workflow:** Define eval criteria & test cases (including edge/adversarial cases) → measure baseline → change 1 variable at a time → re-measure quality, latency, and token cost → verify real citations/grounding.
- **Quality gates:** Eval score improves or holds across the full dataset (zero regressions on hard cases); outputs always pass schema validation; real source citations verified for RAG.
- **Anti-patterns:** Tweaking prompts by gut feel without an eval set; blindly trusting LLM output to execute dangerous actions unchecked; unbounded tool/cost loops.

## Hard Locks

> Mandatory, self-contained section for file 19 (AI/ML integration, RAG & evals). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `19-ai-ml-integration.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 19 #1: Evals first, optimize second: measure on a fixed test/eval set.
   - 19 #2: Isolate untrusted data; structured output and prompt-injection defenses.
   - 19 #3: Control latency, cost & fallbacks; version prompts & parameters.
   - 19 #4: Quality gates: eval score holds or improves across the full dataset; outputs pass the schema validator.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 19 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 19 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `19 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `19-ai-ml-integration.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 19), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
