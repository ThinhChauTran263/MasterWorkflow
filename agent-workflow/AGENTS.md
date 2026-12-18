# agent-workflow

Single executable entry point. Every rule below is enforced by a script with an exit code. Run from the repo root; every script accepts an optional `[TARGET_DIR]` (default: current dir).

## Quick start

| Command | Runs | Use |
|---|---|---|
| `bash agent-workflow/commands/pre-commit.sh [TARGET_DIR]` | lint -> type-check -> security-scan | before every commit |
| `bash agent-workflow/commands/ci-check.sh [TARGET_DIR]` | lint -> type-check -> test -> security-scan -> dependency-audit | CI / before push |
| `bash agent-workflow/commands/test-runner.sh [TARGET_DIR]` | checks/test.sh (stack tests + self-test assertions) | run tests |
| `bash agent-workflow/commands/deploy-gate.sh [TARGET_DIR]` | ci-check + clean git + lockfile sync + rollback plan + evidence | before deploy |
| `bash agent-workflow/checks/lint.sh [TARGET_DIR]` | budgets, HL-6 scan, exec bits, shellcheck, eslint/checkstyle/ruff/clippy | single check |
| `bash agent-workflow/checks/type-check.sh [TARGET_DIR]` | bash -n, tsc, mvn/gradle compile, mypy, cargo check, go vet | single check |
| `bash agent-workflow/checks/test.sh [TARGET_DIR]` | mvn/npm/pytest/cargo/go tests + self-tests | single check |
| `bash agent-workflow/checks/security-scan.sh [TARGET_DIR]` | secrets + dangerous sinks | single check |
| `bash agent-workflow/checks/dependency-audit.sh [TARGET_DIR]` | lockfiles, CVE audit, Actions SHA pinning | single check |

Install local hook: `ln -sf ../../agent-workflow/commands/pre-commit.sh .git/hooks/pre-commit`
CI: copy `agent-workflow/.github/workflows/master-gate.yml` to `.github/workflows/` and mark it required in branch protection.

## Exit-code contract

| Code | Meaning |
|---|---|
| 0 | PASS |
| 1 | CHECK FAIL (a check found a violation) |
| 2 | GATE BLOCKED (gate command stops merge/deploy, bad target, or required tool missing) |

Any non-zero exit blocks the next step. Never mask a failure with `|| true` or `continue-on-error`.

## Hard locks -> enforcing script

| Lock | Rule | Enforced by |
|---|---|---|
| HL-1 | PRE-FLIGHT CHECK before editing | `commands/pre-commit.sh` (lint checks AGENTS.md < 200 lines + workflow scripts intact) |
| HL-2 | VIOLATION DETECTOR after each diff | `checks/lint.sh`, `checks/type-check.sh`, `checks/security-scan.sh` |
| HL-3 | HARD STOP on FAIL | `commands/ci-check.sh`, `master-gate.yml` (exit 2, job fails, merge blocked) |
| HL-4 | Integrity / checksum | `commands/deploy-gate.sh` (sha256 of evidence + ci-check log), `checks/dependency-audit.sh` (lockfile, pinned SHAs) |
| HL-5 | Independent verifier before push | `checks/lint.sh` with `REQUIRE_REVIEW=1` (needs `REVIEW_APPROVED=1` or `Reviewed-by:` trailer); `master-gate.yml` on pull_request |
| HL-6 | NO FAKE CODE / NO HASH CODE | `checks/lint.sh` (unfinished-work markers, ellipsis lines in code, conflict markers) |
| HL-7 | NO GIVING UP (no skipped/disabled gates) | `master-gate.yml` sequential `needs:` chain, `checks/dependency-audit.sh` (no unpinned Actions) |
| HL-8 | REAL EVIDENCE ONLY | `checks/test.sh` (real test exit codes + self-test assertions), `commands/deploy-gate.sh` (evidence log) |

## Budgets and options (env)

| Variable | Default | Effect |
|---|---|---|
| `MAX_DIFF_LINES` | 800 | max changed lines per PR/working tree |
| `MAX_FILE_LINES` | 1500 | max lines per source file |
| `DIFF_BASE` | unset | compare against base ref (CI sets PR base) |
| `REQUIRE_REVIEW` | 0 | 1 = enforce HL-5 review approval |
| `AUDIT_LEVEL` | high | npm/pnpm audit severity threshold |
| `REQUIRE_AUDIT_TOOLS` | 0 | 1 = fail if CVE audit tool missing |
| `ALLOW_OFFLINE` | 0 | 1 = registry unreachable is a warning |
| `ROLLBACK_PLAN` | ROLLBACK.md | rollback plan file for deploy-gate |
| `REQUIRE_READINESS` | 0 | 1 = deploy-gate requires health/readiness config |
| `SKIP_SELFTEST` | 0 | keep 0; self-tests prove the gates catch violations |

Reviewed security exception: end the line with `sdl-allow`.

## Rollback (Google SRE)

Deploy only from a clean, tagged commit. To roll back: `git revert --no-edit <bad_sha>` then `bash agent-workflow/commands/ci-check.sh .` and redeploy the previous tag. Details: `agent-workflow/ROLLBACK.md`.

## Sources

Google SRE Book, ThoughtWorks Technology Radar, Microsoft SDL, NASA/JPL Power of 10, Jane Street, Discord/Netflix CI, Vercel/Turborepo/Tauri workflows.
