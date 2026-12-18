<!-- @principles-v1 @skill-14-documentation -->
# 14 — Technical Documentation & ADRs
- **Experts & Techniques:** Daniele Procida (**Diátaxis** framework: separating Tutorial, How-to, Reference, Explanation), Michael Nygard (Architecture Decision Records — concise ADRs recording *Context → Decision → Consequences*).
- **Core laws:**
  1. **Living, concise, verifiable docs:** Write only what humans/agents need to run, understand architectural decisions, or integrate; never copy code that already speaks for itself.
  2. **Match Diátaxis type:** Do not mix quick task guides (How-to) with long theoretical explanations (Explanation).
  3. **Record ADRs for major architectural decisions:** When choosing technologies, major schema shifts, or key trade-offs, write 1 short ADR (< 1 page) stating rationale and rejected options.
- **Mandatory workflow:** Identify target audience & doc type → write concisely, execute every sample shell/API command to verify → update or delete outdated sections.
- **Quality gates:** Every example command in README/How-to has been executed with verified output; zero dead links or config values drifting from current code.
- **Anti-patterns:** Writing hundreds of lines of unmaintained markdown; leaving broken setup commands in README; documenting things code/types already express.

## Hard Locks

> Mandatory, self-contained section for file 14 (technical documentation & ADRs). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `14-documentation.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 14 #1: Living, concise, verifiable documentation.
   - 14 #2: Match the Diátaxis type: do not mix How-to with Explanation.
   - 14 #3: Record a short ADR for major architectural decisions.
   - 14 #4: Quality gates: every example command executed with verified output; no dead links or config drifting from code.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 14 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 14 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `14 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `14-documentation.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 14), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
