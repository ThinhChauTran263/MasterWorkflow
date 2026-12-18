<!-- @principles-v2 @skill-05-docker -->
# 05 — Docker & Container Packaging
- **Experts & Techniques:** Docker Official Best Practices (multi-stage builds, layer caching, `.dockerignore`), Bret Fisher (lean production-ready containers, PID 1 shutdown signals), Kelsey Hightower (stateless immutable artifacts, externalized configuration).
- **Core rules:**
  - **05#1** Mandatory **multi-stage build** to separate build environment from the final runtime image.
  - **05#2** Order layers from least-frequently changed to most-frequently changed (copy manifest/lockfile → install dependencies → copy source) to leverage cache.
  - **05#3** Pin base image versions explicitly (digest or exact tag, never `:latest`), preferring minimal images (`slim`/`distroless`/`alpine`).
  - **05#4** Run containers as a **non-root user**, declare `HEALTHCHECK`, and maintain a complete `.dockerignore`.
  - **05#5 Handle PID 1 signals:** the app (or an init such as `tini` / `docker run --init`) receives SIGTERM and shuts down gracefully within the stop timeout (Bret Fisher).
  - **05#6 Immutable, stateless artifacts:** build one image and promote it unchanged across environments; configuration comes from env vars or mounted files and state lives outside the container (Kelsey Hightower).
- **Mandatory workflow:** Check `.dockerignore` → write/edit multi-stage `Dockerfile` → run real build (`docker build`) → run real container and verify healthcheck + logs + image size.
- **05#QG Quality gates:** Clean image build, runs as non-root, contains no leftover build tools/source or `.env`/secrets in any layer.
- **Anti-patterns:** Using `FROM node:latest`; running the app as `root`; copying `.git` and `node_modules` into build context; baking API keys via `ARG`/`ENV` into the image.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
