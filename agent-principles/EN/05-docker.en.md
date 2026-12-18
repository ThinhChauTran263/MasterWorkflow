<!-- @principles-v1 @skill-05-docker -->
# 05 — Docker & Container Packaging
- **Experts & Techniques:** Docker Official Best Practices (multi-stage builds, layer caching, `.dockerignore`), Bret Fisher (lean production-ready containers, PID 1 shutdown signals), Kelsey Hightower (stateless immutable artifacts, externalized configuration).
- **Core laws:**
  1. Mandatory **multi-stage build** to separate build environment from the final runtime image.
  2. Order layers from least-frequently changed to most-frequently changed (copy manifest/lockfile → install dependencies → copy source) to leverage cache.
  3. Pin base image versions explicitly (digest or exact tag, never `:latest`), preferring minimal images (`slim`/`distroless`/`alpine`).
  4. Run containers as a **non-root user**, declare `HEALTHCHECK`, and maintain a complete `.dockerignore`.
- **Mandatory workflow:** Check `.dockerignore` → write/edit multi-stage `Dockerfile` → run real build (`docker build`) → run real container and verify healthcheck + logs + image size.
- **Quality gates:** Clean image build, runs as non-root, contains no leftover build tools/source or `.env`/secrets in any layer.
- **Anti-patterns:** Using `FROM node:latest`; running the app as `root`; copying `.git` and `node_modules` into build context; baking API keys via `ARG`/`ENV` into the image.

## Hard Locks

> Mandatory, self-contained section for file 05 (Docker & containers). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `05-docker.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 05 #1: Mandatory multi-stage build.
   - 05 #2: Order layers from least-frequently changed to most-frequently changed to leverage cache.
   - 05 #3: Pin base image versions, never use :latest.
   - 05 #4: Run as non-root, declare HEALTHCHECK, maintain a complete .dockerignore.
   - 05 #5: Quality gates: no leftover build tools/source or .env/secrets in any layer.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 05 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 05 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `05 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `05-docker.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 05), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
