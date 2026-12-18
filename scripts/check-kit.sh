#!/usr/bin/env bash
# check-kit.sh — run every structural check of the agent-principles kit repo once.
#
# Usage: bash scripts/check-kit.sh                     print one PASS/FAIL line per check; exit 0 PASS, 1 FAIL
#        bash scripts/check-kit.sh --claude-stop-hook  Claude Code Stop hook: reads the hook JSON on stdin;
#                                                      exit 0 when stop_hook_active is true (no endless loop)
#                                                      or every check passes; otherwise all output goes to
#                                                      stderr and the exit code is 2, which blocks stopping
# Checks: verify-principle-tags.sh on agent-principles and on the root install, install-principles.sh --check
# (EN, with adapters), bash -n on every tracked *.sh, PyYAML on every tracked *.yml/*.yaml,
# principles-report.py check-adapters, and principles-report.py check-mapping when docs/principles-mapping.md
# and the baseline commit exist.
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
HOOK=0
case "${1:-}" in
  "") ;;
  --claude-stop-hook) HOOK=1 ;;
  *) echo "usage: bash scripts/check-kit.sh [--claude-stop-hook]" >&2; exit 2 ;;
esac

if [ "$HOOK" -eq 1 ]; then
  input="$(cat || true)"
  if printf '%s' "$input" | grep -qE '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
    exit 0
  fi
  exec 1>&2
fi

cd "$KIT"
if python3 -c 'import sys' >/dev/null 2>&1; then PY=python3
elif python -c 'import sys' >/dev/null 2>&1; then PY=python
else PY=""; fi

FAILS=0
CHECKS=0
run_check() {
  local name="$1" out rc=0
  shift
  CHECKS=$((CHECKS + 1))
  out="$("$@" 2>&1)" || rc=$?
  if [ "$rc" -eq 0 ]; then
    echo "KIT-CHECK: PASS $name"
  else
    echo "KIT-CHECK: FAIL $name (exit=$rc)"
    printf '%s\n' "$out" | sed 's/^/    /'
    FAILS=$((FAILS + 1))
  fi
}

bash_syntax() {
  local f bad=0
  while IFS= read -r f; do
    [ -f "$f" ] || continue
    if ! bash -n "$f"; then echo "bash -n failed: $f"; bad=1; fi
  done < <(git ls-files -- '*.sh')
  return "$bad"
}

yaml_parse() {
  [ -n "$PY" ] || { echo "python3/python not found"; return 1; }
  git ls-files -- '*.yml' '*.yaml' | "$PY" -c '
import sys, yaml
files = [line.strip() for line in sys.stdin if line.strip()]
bad = 0
for name in files:
    try:
        with open(name, encoding="utf-8") as handle:
            yaml.safe_load(handle)
    except (OSError, yaml.YAMLError) as exc:
        bad += 1
        print(name + ": " + " ".join(str(exc).split()))
print(len(files), "yaml files,", bad, "failed")
sys.exit(1 if bad else 0)
'
}

adapters() {
  [ -n "$PY" ] || { echo "python3/python not found"; return 1; }
  "$PY" scripts/principles-report.py check-adapters
}

mapping() {
  [ -n "$PY" ] || { echo "python3/python not found"; return 1; }
  "$PY" scripts/principles-report.py check-mapping --rev "$BASELINE" docs/principles-mapping.md
}
run_check "verify-principle-tags agent-principles" bash scripts/verify-principle-tags.sh agent-principles
run_check "verify-principle-tags root install" bash scripts/verify-principle-tags.sh .
run_check "install-principles --check (EN, adapters)" bash scripts/install-principles.sh --lang EN --target . --check --with-adapters
run_check "bash -n on tracked scripts" bash_syntax
run_check "PyYAML on tracked YAML" yaml_parse
run_check "principles-report check-adapters" adapters
BASELINE=f2fdb39
if [ -f docs/principles-mapping.md ] && git cat-file -e "$BASELINE" 2>/dev/null; then
  run_check "principles-report check-mapping (baseline $BASELINE)" mapping
else
  echo "KIT-CHECK: NOT VERIFIED: baseline commit not available (check-mapping skipped)"
fi

if [ "$FAILS" -ne 0 ]; then
  echo "KIT-CHECK: FAIL ($FAILS/$CHECKS checks failed)"
  if [ "$HOOK" -eq 1 ]; then exit 2; fi
  exit 1
fi
echo "KIT-CHECK: PASS ($CHECKS/$CHECKS checks)"
exit 0
