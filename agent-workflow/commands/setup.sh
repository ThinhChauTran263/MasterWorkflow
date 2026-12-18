#!/usr/bin/env bash
# setup.sh [TARGET_DIR] - install project dependencies for the detected stack so lint, type-check and test
# can run in CI. Dirs searched: . frontend web client app ui backend server plus TEST_DIRS (space-separated).
# Exit: 0 PASS (or nothing to install), 1 an install command failed, 2 GATE BLOCKED (bad target or tool missing).
set -euo pipefail
TARGET_DIR="${1:-.}"
[[ -d "$TARGET_DIR" ]] || { echo "SETUP: BLOCKED - target dir not found: $TARGET_DIR" >&2; exit 2; }
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
cd "$TARGET_DIR"
has() { command -v "$1" >/dev/null 2>&1; }
need() { has "$1" || { echo "SETUP: BLOCKED - $1 missing (needed for $2)" >&2; exit 2; }; }
FAILS=0; RUNS=0
run() {
  local dir="$1"; shift
  RUNS=$((RUNS + 1))
  echo "SETUP: run ($dir) $*"
  if (cd "$dir" && "$@"); then echo "SETUP: PASS ($dir) $*"; else echo "SETUP: FAIL ($dir) $*"; FAILS=$((FAILS + 1)); fi
}
seen=" "
for d in . frontend web client app ui backend server ${TEST_DIRS:-}; do
  [[ -d "$d" ]] || continue
  [[ "$seen" == *" $d "* ]] && continue
  seen="$seen$d "
  if [[ -f "$d/package.json" ]]; then
    if [[ -f "$d/package-lock.json" ]]; then
      need npm "$d/package-lock.json"; run "$d" npm ci
    elif [[ -f "$d/pnpm-lock.yaml" ]]; then
      need corepack "$d/pnpm-lock.yaml"; run "$d" bash -c 'corepack enable && pnpm install --frozen-lockfile'
    elif [[ -f "$d/yarn.lock" ]]; then
      need corepack "$d/yarn.lock"
      run "$d" bash -c 'corepack enable && if [[ "$(yarn --version)" == 1.* ]]; then yarn install --frozen-lockfile; else yarn install --immutable; fi'
    else
      echo "SETUP: note - $d/package.json has no lockfile; nothing installed (dependency-audit reports it)"
    fi
  fi
  for req in requirements.txt requirements-dev.txt; do
    [[ -f "$d/$req" ]] || continue
    need python3 "$d/$req"; run "$d" python3 -m pip install -r "$req"
  done
done
if (( RUNS == 0 )); then echo "SETUP: nothing to install"; exit 0; fi
if (( FAILS )); then echo "SETUP: CHECK FAIL ($FAILS/$RUNS install command(s) failed)"; exit 1; fi
echo "SETUP: PASS ($RUNS install command(s))"
exit 0
