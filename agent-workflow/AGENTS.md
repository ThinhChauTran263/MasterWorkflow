# agent-workflow

Single executable entry point. Each check below is a script with an exit code; the lock table says which Hard Locks a script can enforce and which stay self-declared. Run from the repo root; every script accepts an optional `[TARGET_DIR]` (default: current dir).

## Quick start

| Command | Runs | Use |
|---|---|---|
| `bash agent-workflow/commands/pre-commit.sh [TARGET_DIR]` | lint -> type-check -> security-scan | before every commit |
| `bash agent-workflow/commands/ci-check.sh [TARGET_DIR]` | lint -> type-check -> test -> security-scan -> dependency-audit | CI / before push |
| `bash agent-workflow/commands/test-runner.sh [TARGET_DIR]` | checks/test.sh (stack tests; self-tests only when the target is agent-workflow) | run tests |
| `bash agent-workflow/commands/deploy-gate.sh [TARGET_DIR]` | ci-check + clean git + lockfile sync + rollback plan + evidence | before deploy |
| `bash agent-workflow/commands/setup.sh [TARGET_DIR]` | npm ci / pnpm / yarn install, pip install -r requirements | CI, fresh clone |
| `bash agent-workflow/commands/install-hook.sh [REPO_DIR]` | writes the pre-commit hook wrapper | once per clone |
| `bash agent-workflow/checks/lint.sh [TARGET_DIR]` | budgets, HL-6 scan, exec bits, shellcheck, eslint/checkstyle/ruff/clippy | single check |
| `bash agent-workflow/checks/type-check.sh [TARGET_DIR]` | bash -n, tsc, mvn/gradle compile, mypy, cargo check, go vet | single check |
| `bash agent-workflow/checks/test.sh [TARGET_DIR]` | mvn/npm/pytest/cargo/go tests; no suite = FAIL | single check |
| `bash agent-workflow/checks/security-scan.sh [TARGET_DIR]` | secrets + dangerous sinks | single check |
| `bash agent-workflow/checks/dependency-audit.sh [TARGET_DIR]` | lockfiles, CVE audit, Actions SHA pinning | single check |

Windows (PowerShell): plain `bash` starts WSL; call Git Bash instead, e.g. `& 'C:\Program Files\Git\bin\bash.exe' agent-workflow/commands/ci-check.sh .`

Install local hook: `bash agent-workflow/commands/install-hook.sh` (pwsh: `& 'C:\Program Files\Git\bin\bash.exe' agent-workflow/commands/install-hook.sh`). It refuses (exit 2) to replace a different existing hook unless `FORCE=1`.
Exec bits: after adding scripts from Windows, run once `git ls-files '*.sh' | ForEach-Object { git update-index --chmod=+x $_ }` (bash: `git ls-files -z '*.sh' | xargs -0 git update-index --chmod=+x`), or lint fails on Linux CI.
CI: copy `agent-workflow/.github/workflows/master-gate.yml` to `.github/workflows/` and mark the single job `master-gate` as a required check in branch protection. The job installs the toolchain and dependencies (`commands/setup.sh`), then runs every check in order.

## Exit-code contract

| Code | Meaning |
|---|---|
| 0 | PASS |
| 1 | CHECK FAIL (a check found a violation) |
| 2 | GATE BLOCKED (gate command stops merge/deploy, bad target, or required tool missing) |

Any non-zero exit blocks the next step. Never mask a failure with `|| true` or `continue-on-error`.

## Hard locks (root AGENTS.md §Hard Locks) -> what checks them

| Lock | Machine-checked (script, exit code) | Self-declared (only review or branch protection catches it) |
|---|---|---|
| HL-1 Session declaration | none | the session line before edits |
| HL-2 Rule check | partly: `checks/lint.sh`, `checks/type-check.sh`, `checks/security-scan.sh` catch what their regexes and tools catch | the per-commit rule list and its evidence |
| HL-3 + HL-7 Fix, retry or stop | a non-zero exit stops the step chain (`commands/*.sh`, `master-gate` steps) | the 3-attempt limit and the `[STOP]` report |
| HL-4 Principle integrity (git) | not enforced here; use the git command in root AGENTS.md §HL-4 | CODEOWNERS review of principle files |
| HL-5 Independent verifier (tier L) | not enforced by scripts | branch protection with required reviews + CODEOWNERS |
| HL-6 No unfinished code committed | `checks/lint.sh`: markers after comment tokens, not-implemented bodies, comment-only ellipsis lines in code files; docs, HTML, test doubles and `...` syntax excluded; `hl6-allow` skips a line | stubs without a keyword (empty bodies, fake data) |
| HL-8 Real evidence or NOT VERIFIED | `checks/test.sh` real test exit codes; no test suite = FAIL (`ALLOW_NO_TESTS=1` to accept); `commands/deploy-gate.sh` evidence log | that the reported output matches the change |

## Budgets and options (env)

| Variable | Default | Effect |
|---|---|---|
| `MAX_DIFF_LINES` | 800 | max changed lines per PR/working tree |
| `MAX_FILE_LINES` | 1500 | max lines per source file |
| `DIFF_BASE` | unset | compare against base ref (CI sets PR base) |
| `ALLOW_NO_TESTS` | 0 | 1 = a target without any test suite passes test.sh |
| `TEST_DIRS` | unset | extra space-separated dirs searched for package.json (test.sh, setup.sh) |
| `SELFTEST` | 0 | 1 = run the self-tests against any target |
| `SKIP_SELFTEST` | 0 | 1 = never run the self-tests; keep 0 for agent-workflow itself |
| `FORCE` | 0 | 1 = install-hook.sh overwrites a different existing hook |
| `AUDIT_LEVEL` | high | npm/pnpm audit severity threshold |
| `REQUIRE_AUDIT_TOOLS` | 0 | 1 = fail if CVE audit tool missing |
| `ALLOW_OFFLINE` | 0 | 1 = registry unreachable is a warning |
| `ROLLBACK_PLAN` | ROLLBACK.md | rollback plan file for deploy-gate |
| `REQUIRE_READINESS` | 0 | 1 = deploy-gate requires health/readiness config |
| `EVIDENCE_DIR` | `<git dir>/agent-workflow-evidence` | where deploy-gate writes evidence (CI: runner temp) |

Reviewed exceptions: end the line with `sdl-allow` (security-scan) or `hl6-allow` (HL-6 scan).

## Rollback (Google SRE)

Deploy only from a clean, tagged commit. To roll back: `git revert --no-edit <bad_sha>` then `bash agent-workflow/commands/ci-check.sh .` and redeploy the previous tag. Details: `agent-workflow/ROLLBACK.md`.

## Sources

Google SRE Book, ThoughtWorks Technology Radar, Microsoft SDL, NASA/JPL Power of 10, Jane Street, Discord/Netflix CI, Vercel/Turborepo/Tauri workflows.
