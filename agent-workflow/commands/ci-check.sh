#!/usr/bin/env bash
# ci-check [TARGET_DIR]
# Exit: 0 PASS, 1 CHECK FAIL, 2 GATE BLOCKED.
set -euo pipefail
WF_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="${1:-.}"
if [[ ! -d "$TARGET_DIR" ]]; then echo "ci-check: GATE BLOCKED - target dir not found: $TARGET_DIR" >&2; exit 2; fi
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
GATE_FAILS=0
step() {
  local label="$1"; shift
  echo ""
  echo "=== [$label] $* ==="
  local rc=0
  "$@" || rc=$?
  if (( rc == 0 )); then echo "=== [$label] PASS (exit=0) ==="
  else echo "=== [$label] FAIL (exit=$rc) -> GATE BLOCKED ==="; GATE_FAILS=$((GATE_FAILS + 1)); return 0; fi
}
step "1/5 lint" bash "$WF_ROOT/checks/lint.sh" "$TARGET_DIR"
step "2/5 type-check" bash "$WF_ROOT/checks/type-check.sh" "$TARGET_DIR"
step "3/5 test" bash "$WF_ROOT/checks/test.sh" "$TARGET_DIR"
step "4/5 security-scan" bash "$WF_ROOT/checks/security-scan.sh" "$TARGET_DIR"
step "5/5 dependency-audit" bash "$WF_ROOT/checks/dependency-audit.sh" "$TARGET_DIR"
echo ""
if (( GATE_FAILS )); then echo "ci-check: GATE BLOCKED ($GATE_FAILS step(s) failed) exit=2"; exit 2; fi
echo "ci-check: PASS exit=0"
exit 0
