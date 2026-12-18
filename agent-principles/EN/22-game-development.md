<!-- @principles-v1 @skill-22-game-development -->
# 22 — Game Development (Unity / Unreal Engine / Godot)
- **Experts & Techniques:** Unity's performance team (Unity Profiler, Frame Debugger, Memory Profiler; reducing per-frame GC allocations, object pooling, batching/SRP Batcher, draw call optimization), Epic's official Unreal documentation (Gameplay Framework: GameMode/Pawn/Controller/Component, Unreal Insights, stat commands, LOD & Nanite/Lumen within performance budgets), Casey Muratori (data-oriented design, measuring performance with real numbers, understanding hardware and caches, avoiding over-abstraction).
- **Core laws:**
  1. **The frame time budget is law:** Define the FPS target (for example 60 FPS = 16.6ms/frame) and measure real frame time with the engine profiler; never optimize by gut feeling.
  2. **No garbage allocation in the game loop:** Avoid `new`, boxing, LINQ, and string concatenation in `Update`/`Tick`/`_process`; use object pooling for frequently spawned/destroyed objects (bullets, particles, enemies).
  3. **Separate game logic from rendering & frame rate:** Gameplay logic must not depend on frame rate (use delta time, or a fixed timestep for physics); game data (saves, config) is separated from scenes.
  4. **Organize by components & data:** Prefer composition (components) over deep inheritance trees; consider data-oriented design when processing large numbers of entities.
- **Mandatory workflow:** Identify engine, target platforms, and performance budget → design the gameplay architecture (components, state, data flow) → implement and write tests for pure gameplay logic → build and run for real on the target platform → profile CPU/GPU/memory/GC with engine tools, recording numbers before/after optimization → keep logs and profiler screenshots as evidence.
- **Quality gates:** Build runs on the target platform; frame time meets the budget in the heaviest scene (real profiler numbers); no periodic GC spikes during gameplay; no memory leaks across repeated scene changes; save/load works correctly.
- **Anti-patterns:** Optimizing without measuring; allocating objects every frame and leaving cleanup to the GC; repeated `Find`/`GetComponent` calls inside per-frame loops; FPS-dependent logic; a God object managing the whole game; deep multi-level inheritance instead of composition.

## Hard Locks

> Mandatory, self-contained section for file 22 (game development). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `22-game-development.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 22 #1: The frame time budget is law; measure with a real profiler.
   - 22 #2: No garbage allocation in the game loop; use object pooling.
   - 22 #3: Separate game logic from rendering & frame rate.
   - 22 #4: Quality gates: runs on the target platform, frame time within budget, no GC spikes, no memory leaks across scene changes.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 22 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 22 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `22 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `22-game-development.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 22), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
