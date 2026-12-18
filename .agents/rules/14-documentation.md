<!-- @principles-v2 @skill-14-documentation -->
# 14 — Technical Documentation & ADRs
- **Experts & Techniques:** Daniele Procida (**Diátaxis** framework: separating Tutorial, How-to, Reference, Explanation), Michael Nygard (Architecture Decision Records — concise ADRs recording *Context → Decision → Consequences*).
- **Core rules:**
  - **14#1 Living, concise, verifiable docs:** Write only what humans/agents need to run, understand architectural decisions, or integrate; never copy code that already speaks for itself.
  - **14#2 Match Diátaxis type:** Do not mix quick task guides (How-to) with long theoretical explanations (Explanation).
  - **14#3 Record ADRs for major architectural decisions:** When choosing technologies, major schema shifts, or key trade-offs, write 1 short ADR (< 1 page) stating rationale and rejected options.
- **Mandatory workflow:** Identify target audience & doc type → write concisely, execute every sample shell/API command to verify → update or delete outdated sections.
- **14#QG Quality gates:** Every example command in README/How-to has been executed with verified output; zero dead links or config values drifting from current code.
- **Anti-patterns:** Writing hundreds of lines of unmaintained markdown; leaving broken setup commands in README; documenting things code/types already express.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
