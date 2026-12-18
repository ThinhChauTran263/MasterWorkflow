<!-- @principles-v2 @skill-22-game-development -->
# 22 — Game Development (Unity / Unreal Engine / Godot)
- **Experts & Techniques:** Unity's performance team (Unity Profiler, Frame Debugger, Memory Profiler; reducing per-frame GC allocations, object pooling, batching/SRP Batcher, draw call optimization), Epic's official Unreal documentation (Gameplay Framework: GameMode/Pawn/Controller/Component, Unreal Insights, stat commands, LOD & Nanite/Lumen within performance budgets), Casey Muratori (data-oriented design, measuring performance with real numbers, understanding hardware and caches, avoiding over-abstraction).
- **Core rules:**
  - **22#1 The frame time budget is law:** Define the FPS target (for example 60 FPS = 16.6ms/frame) and measure real frame time with the engine profiler; never optimize by gut feeling.
  - **22#2 No garbage allocation in the game loop:** Avoid `new`, boxing, LINQ, and string concatenation in `Update`/`Tick`/`_process`; use object pooling for frequently spawned/destroyed objects (bullets, particles, enemies).
  - **22#3 Separate game logic from rendering & frame rate:** Gameplay logic must not depend on frame rate (use delta time, or a fixed timestep for physics); game data (saves, config) is separated from scenes.
  - **22#4 Organize by components & data:** Prefer composition (components) over deep inheritance trees; consider data-oriented design when processing large numbers of entities.
  - **22#5 Budget rendering, use the engine framework:** keep draw calls, batching (SRP Batcher), LOD and Nanite/Lumen within the platform budget measured with Frame Debugger or Unreal Insights; put gameplay code in the engine's framework roles (GameMode, Pawn, Controller, Component) (Unity, Epic).
- **Mandatory workflow:** Identify engine, target platforms, and performance budget → design the gameplay architecture (components, state, data flow) → implement and write tests for pure gameplay logic → build and run for real on the target platform → profile CPU/GPU/memory/GC with engine tools, recording numbers before/after optimization → keep logs and profiler screenshots as evidence.
- **22#QG Quality gates:** Build runs on the target platform; frame time meets the budget in the heaviest scene (real profiler numbers); no periodic GC spikes during gameplay; no memory leaks across repeated scene changes; save/load works correctly.
- **Anti-patterns:** Optimizing without measuring; allocating objects every frame and leaving cleanup to the GC; repeated `Find`/`GetComponent` calls inside per-frame loops; FPS-dependent logic; a God object managing the whole game; deep multi-level inheritance instead of composition.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
