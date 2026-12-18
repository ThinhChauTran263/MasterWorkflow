#!/usr/bin/env bash
# test-runner.sh [TARGET_DIR] - unified test runner (Maven, npm/Vitest/Jest, pytest, cargo, go) + workflow self-tests.
# Exit: 0 PASS, 1 CHECK FAIL, 2 GATE BLOCKED.
set -euo pipefail
WF_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="${1:-.}"
if [[ ! -d "$TARGET_DIR" ]]; then echo "test-runner: GATE BLOCKED - target dir not found: $TARGET_DIR" >&2; exit 2; fi
rc=0
bash "$WF_ROOT/checks/test.sh" "$TARGET_DIR" || rc=$?
if (( rc == 0 )); then echo "test-runner: PASS exit=0"; exit 0; fi
if (( rc == 2 )); then echo "test-runner: GATE BLOCKED exit=2"; exit 2; fi
echo "test-runner: CHECK FAIL exit=1"; exit 1
