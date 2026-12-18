#!/usr/bin/env bash
# test.sh [TARGET_DIR] - HL-8 real evidence: stack tests + built-in pass/fail self-test assertions.
# Exit: 0 PASS, 1 CHECK FAIL, 2 GATE BLOCKED.
set -euo pipefail

WF_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="${1:-.}"
[[ -d "$TARGET_DIR" ]] || { echo "TEST: BLOCKED - target dir not found: $TARGET_DIR" >&2; exit 2; }
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
has() { command -v "$1" >/dev/null 2>&1; }
FAILS=0; SUITES=0
run_suite() { local name="$1"; shift; SUITES=$((SUITES + 1)); echo "TEST: run $name"; if "$@"; then echo "TEST: PASS $name"; else echo "TEST: FAIL $name"; FAILS=$((FAILS + 1)); fi; }

# ---------------- Stack tests (real exit codes, no swallowing)
stack_tests() {
  cd "$TARGET_DIR"
  local found=0 d
  for d in . frontend web client app ui backend server; do
    [[ -f "$d/package.json" ]] || continue
    if node -e "const p=require('./$d/package.json');process.exit(p.scripts&&p.scripts.test?0:1)" 2>/dev/null; then
      found=1
      if [[ -d "$d/node_modules" ]]; then run_suite "npm test ($d)" bash -c "cd '$d' && CI=true npm test"
      else echo "TEST: FAIL npm test ($d): node_modules missing (run npm ci)"; FAILS=$((FAILS + 1)); SUITES=$((SUITES + 1)); fi
    fi
  done
  if [[ -f pom.xml ]]; then
    found=1
    if [[ -x ./mvnw ]]; then run_suite "mvn test" ./mvnw -B test
    elif has mvn; then run_suite "mvn test" mvn -B test
    else echo "TEST: BLOCKED - pom.xml present but Maven missing" >&2; exit 2; fi
  elif [[ -f build.gradle || -f build.gradle.kts ]]; then
    found=1
    if [[ -x ./gradlew ]]; then run_suite "gradle test" ./gradlew test
    elif has gradle; then run_suite "gradle test" gradle test
    else echo "TEST: BLOCKED - Gradle build present but gradle missing" >&2; exit 2; fi
  fi
  if [[ -f Cargo.toml ]]; then found=1; has cargo || { echo "TEST: BLOCKED - cargo missing" >&2; exit 2; }; run_suite "cargo test" cargo test --quiet; fi
  if [[ -f go.mod ]]; then found=1; has go || { echo "TEST: BLOCKED - go missing" >&2; exit 2; }; run_suite "go test" go test ./...; fi
  if compgen -G "tests/test_*.py" >/dev/null || compgen -G "test_*.py" >/dev/null || [[ -f pytest.ini ]] || { [[ -f pyproject.toml ]] && grep -q pytest pyproject.toml; }; then
    found=1; has pytest || has python3 || { echo "TEST: BLOCKED - python missing" >&2; exit 2; }
    if has pytest; then run_suite "pytest" pytest -q; else run_suite "pytest" python3 -m pytest -q; fi
  fi
  (( found )) || echo "TEST: note - no stack test suite detected in target"
}

# ---------------- Built-in self-test assertions (positive + negative)
ASSERTS=0; ASSERT_FAILS=0
assert_exit() { # assert_exit <label> <expected: zero|nonzero> <cmd...>
  local label="$1" want="$2"; shift 2
  local rc=0
  "$@" >/dev/null 2>&1 || rc=$?
  ASSERTS=$((ASSERTS + 1))
  if { [[ "$want" == "zero" && $rc -eq 0 ]] || [[ "$want" == "nonzero" && $rc -ne 0 ]]; }; then
    echo "SELFTEST: PASS $label (exit=$rc, expected $want)"
  else
    echo "SELFTEST: FAIL $label (exit=$rc, expected $want)"; ASSERT_FAILS=$((ASSERT_FAILS + 1))
  fi
}
assert_eq() { # assert_eq <label> <expected> <actual>
  ASSERTS=$((ASSERTS + 1))
  if [[ "$2" == "$3" ]]; then echo "SELFTEST: PASS $1 ($3)"; else echo "SELFTEST: FAIL $1 (expected $2, got $3)"; ASSERT_FAILS=$((ASSERT_FAILS + 1)); fi
}

self_tests() {
  local tmp; tmp="$(mktemp -d 2>/dev/null || mktemp -d -t awf)"
  trap 'rm -rf "$tmp"' RETURN
  local clean="$tmp/clean" L="$WF_ROOT/checks/lint.sh" S="$WF_ROOT/checks/security-scan.sh"
  mkdir -p "$clean"
  cp -R "$WF_ROOT/." "$clean/"
  rm -rf "$clean/.git" "$clean/.agent-workflow"

  # Positive: clean workflow passes every check with exit 0
  assert_exit "clean workflow lint" zero bash "$L" "$clean"
  assert_exit "clean workflow security-scan" zero bash "$S" "$clean"
  assert_exit "clean workflow type-check" zero bash "$WF_ROOT/checks/type-check.sh" "$clean"
  assert_exit "clean workflow dependency-audit" zero bash "$WF_ROOT/checks/dependency-audit.sh" "$clean"

  # Negative HL-6: injected unfinished-work marker must be caught
  local d="$tmp/fake"; cp -R "$clean" "$d"
  printf 'public class A { } // %s\n' "TO$(printf 'DO') implement" > "$d/Fake.java"
  assert_exit "HL-6 injected marker caught by lint" nonzero bash "$L" "$d"

  # Negative HL-6: injected ellipsis st""ub in code
  d="$tmp/ell"; cp -R "$clean" "$d"
  printf 'def f():\n    %s\n' "$(printf '.%.0s' 1 2 3)" > "$d/st""ub.py"
  assert_exit "HL-6 injected ellipsis st""ub caught by lint" nonzero bash "$L" "$d"

  # Negative: AGENTS.md budget >= 200 lines
  d="$tmp/big"; cp -R "$clean" "$d"
  local i; for ((i = 0; i < 200; i++)); do echo "line $i" >> "$d/AGENTS.md"; done
  assert_exit "AGENTS.md >= 200 lines rejected" nonzero bash "$L" "$d"

  # Negative: bash syntax error
  d="$tmp/syn"; cp -R "$clean" "$d"
  printf '#!/usr/bin/env bash\nif [ 1 ; then\n' > "$d/broken.sh"; chmod +x "$d/broken.sh"
  assert_exit "bash syntax error caught by type-check" nonzero bash "$WF_ROOT/checks/type-check.sh" "$d"

    # Negative: non-executable script (POSIX filesystems only; Windows NTFS has no chmod -x)
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
      echo "SELFTEST: SKIP non-executable script check (Windows NTFS lacks POSIX chmod -x)"
      ;;
    *)
      d="$tmp/noexec"; cp -R "$clean" "$d"
      chmod -x "$d/checks/lint.sh"
      assert_exit "non-executable script rejected by lint" nonzero bash "$L" "$d"
      ;;
  esac

  # Negative Microsoft SDL: injected cloud key
  d="$tmp/aws"; cp -R "$clean" "$d"
  printf 'key = "%s"\n' "AKIA$(printf 'ABCDEFGHIJKLMNOP')" > "$d/leak.py"
  assert_exit "injected cloud key caught by security-scan" nonzero bash "$S" "$d"

  # Negative Microsoft SDL: injected hardcoded password + disabled TLS
  d="$tmp/pw"; cp -R "$clean" "$d"
  printf 'db_%s = "%s"\n' "pass$(printf 'word')" "Sup3rSecretValue" > "$d/app.py"
  assert_exit "injected hardcoded password caught by security-scan" nonzero bash "$S" "$d"
  d="$tmp/tls"; cp -R "$clean" "$d"
  printf 'requests.get(url, verify=%s)\n' "Fal$(printf 'se')" > "$d/client.py"
  assert_exit "disabled TLS verification caught by security-scan" nonzero bash "$S" "$d"

  # Negative supply chain: action pinned to moving branch
  d="$tmp/pin"; cp -R "$clean" "$d"
  mkdir -p "$d/.github/workflows"
  printf 'jobs:\n  x:\n    steps:\n      - uses: actions/checkout@%s\n' "ma$(printf 'in')" >> "$d/.github/workflows/bad.yml"
  assert_exit "action pinned to moving branch rejected" nonzero bash "$WF_ROOT/checks/dependency-audit.sh" "$d"

  # Negative supply chain: manifest without lockfile
  d="$tmp/lock"; cp -R "$clean" "$d"
  printf '{"name":"x","version":"1.0.0"}\n' > "$d/package.json"
  assert_exit "package.json without lockfile rejected" nonzero bash "$WF_ROOT/checks/dependency-audit.sh" "$d"

  # Exit-code contract of the gates
  assert_exit "pre-commit on clean workflow" zero bash "$WF_ROOT/commands/pre-commit.sh" "$clean"
  d="$tmp/gate"; cp -R "$clean" "$d"
  printf 'x = 1  # %s\n' "FIX$(printf 'ME')" >> "$d/checks/lint.sh"
  assert_exit "pre-commit blocks violation with exit 2" nonzero bash "$WF_ROOT/commands/pre-commit.sh" "$d"
  local rc=0; bash "$WF_ROOT/commands/pre-commit.sh" "$d" >/dev/null 2>&1 || rc=$?
  assert_eq "pre-commit block exit code is 2 (GATE BLOCKED)" 2 "$rc"
  rc=0; bash "$L" "$tmp/does-not-exist" >/dev/null 2>&1 || rc=$?
  assert_eq "missing target exit code is 2 (GATE BLOCKED)" 2 "$rc"

  SUITES=$((SUITES + 1))
  if (( ASSERT_FAILS )); then echo "SELFTEST: CHECK FAIL ($ASSERT_FAILS/$ASSERTS assertions)"; FAILS=$((FAILS + 1));
  else echo "SELFTEST: PASS ($ASSERTS/$ASSERTS assertions)"; fi
}

stack_tests
if [[ "${SKIP_SELFTEST:-0}" != "1" ]]; then self_tests; fi

echo "TEST: target=$TARGET_DIR suites=$SUITES"
if (( FAILS )); then echo "TEST: CHECK FAIL ($FAILS)"; exit 1; fi
echo "TEST: PASS"
exit 0
