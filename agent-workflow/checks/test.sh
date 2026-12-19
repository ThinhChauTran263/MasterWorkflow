#!/usr/bin/env bash
# test.sh [TARGET_DIR] - HL-8 real evidence: stack tests + built-in pass/fail self-test assertions.
# Self-tests run only when TARGET_DIR is agent-workflow itself or SELFTEST=1, never with SKIP_SELFTEST=1.
# A project target without any test suite fails unless ALLOW_NO_TESTS=1. TEST_DIRS adds npm package dirs.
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
  for d in . frontend web client app ui backend server ${TEST_DIRS:-}; do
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
  (( found )) && return 0
  if [[ "$TARGET_DIR" == "$WF_ROOT" ]]; then echo "TEST: note - no stack test suite in the workflow itself (self-tests below)"
  elif [[ "${ALLOW_NO_TESTS:-0}" == "1" ]]; then echo "TEST: note - no test suite found (accepted: ALLOW_NO_TESTS=1)"
  else echo "TEST: FAIL - no test suite found (set ALLOW_NO_TESTS=1 to accept)"; FAILS=$((FAILS + 1)); fi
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

  # Negative HL-6: injected comment-only ellipsis line in a function body
  d="$tmp/ell"; cp -R "$clean" "$d"
  printf 'function f() {\n  // %s\n}\n' "$(printf '.%.0s' 1 2 3)" > "$d/unfinished.js"
  assert_exit "HL-6 injected comment-only ellipsis caught by lint" nonzero bash "$L" "$d"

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

  # H2: a project without any test suite fails unless explicitly accepted
  mkdir -p "$tmp/empty"
  assert_exit "H2 no test suite fails test.sh" nonzero env SELFTEST=0 bash "$WF_ROOT/checks/test.sh" "$tmp/empty"
  assert_exit "H2 ALLOW_NO_TESTS=1 accepts no test suite" zero env SELFTEST=0 ALLOW_NO_TESTS=1 bash "$WF_ROOT/checks/test.sh" "$tmp/empty"

  # H4: normal code must not trip HL-6 or the sink scan
  d="$tmp/h4html"; cp -R "$clean" "$d"
  printf '%s\n' '<input type="email" placeholder="Email">' > "$d/index.html"
  assert_exit "H4 HTML placeholder attribute passes lint" zero bash "$L" "$d"
  d="$tmp/h4double"; cp -R "$clean" "$d"
  printf '%s\n' 'const s = sinon.stub(api, "get");' > "$d/api.test.js"
  assert_exit "H4 test double in a test file passes lint" zero bash "$L" "$d"
  d="$tmp/h4proto"; cp -R "$clean" "$d"
  printf '%s\n' 'class Store(Protocol):' "    def get(self, key: str) -> bytes: $(printf '.%.0s' 1 2 3)" > "$d/proto.py"
  assert_exit "H4 Python Protocol ellipsis body passes lint" zero bash "$L" "$d"
  d="$tmp/h4http"; cp -R "$clean" "$d"
  printf '%s\n' "res.status(501).send(\"Not $(printf 'Implemented')\");" > "$d/server.js"
  assert_exit "H4 HTTP 501 response string passes lint" zero bash "$L" "$d"
  d="$tmp/h4regex"; cp -R "$clean" "$d"
  printf '%s\n' 'const m = /\d+/.exec(input);' > "$d/parse.js"
  assert_exit "H4 RegExp .exec() method passes security-scan" zero bash "$S" "$d"
  d="$tmp/h4torch"; cp -R "$clean" "$d"
  printf '%s\n' 'model.eval()' > "$d/train.py"
  assert_exit "H4 model.eval() method passes security-scan" zero bash "$S" "$d"
  d="$tmp/h4eval"; cp -R "$clean" "$d"
  printf '%s(input);\n' "ev""al" > "$d/run.js"
  assert_exit "H4 bare dynamic eval call still caught by security-scan" nonzero bash "$S" "$d"
  d="$tmp/h4mongoose"; cp -R "$clean" "$d"
  printf '%s\n' 'const users = await User.find({ active: true }).exec();' > "$d/users.js"
  assert_exit "H4 Mongoose query .exec() passes security-scan" zero bash "$S" "$d"
  d="$tmp/h4cpexec"; cp -R "$clean" "$d"
  printf '%s\n' "child_process.ex""ec(cmd);" > "$d/run.js"
  assert_exit "H4 child_process member exec call caught by security-scan" nonzero bash "$S" "$d"
  d="$tmp/h4cprequire"; cp -R "$clean" "$d"
  printf '%s\n' "require('child_process').ex""ec(cmd);" > "$d/run.js"
  assert_exit "H4 exec call on require of child_process caught by security-scan" nonzero bash "$S" "$d"
  d="$tmp/h4cpsync"; cp -R "$clean" "$d"
  printf '%s\n' "const out = cp.ex""ecSync(cmd);" > "$d/run.js"
  assert_exit "H4 execSync call on cp alias caught by security-scan" nonzero bash "$S" "$d"

  # setup.sh exit-code contract
  rc=0; bash "$WF_ROOT/commands/setup.sh" "$tmp/does-not-exist" >/dev/null 2>&1 || rc=$?
  assert_eq "setup.sh missing target exit code is 2" 2 "$rc"
  assert_exit "setup.sh on a dir with nothing to install" zero bash "$WF_ROOT/commands/setup.sh" "$tmp/empty"

  # C1: install-hook.sh wires a pre-commit hook that runs the gate from the repo root
  if command -v git >/dev/null 2>&1; then
    local repo="$tmp/hookrepo"
    mkdir -p "$repo"; cp -R "$clean" "$repo/agent-workflow"
    tgit() { GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git -C "$repo" -c user.name=selftest -c user.email=selftest@example.invalid -c commit.gpgsign=false "$@"; }
    tgit init -q >/dev/null 2>&1 || true
    { tgit add -A && tgit commit -q -m base; } >/dev/null 2>&1 || true
    GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 bash "$repo/agent-workflow/commands/install-hook.sh" "$repo" >/dev/null 2>&1 || true
    printf 'const ok = 1;\n' > "$repo/ok.js"
    tgit add ok.js >/dev/null 2>&1 || true
    assert_exit "C1 installed hook allows a clean commit" zero tgit commit -q -m ok
    printf 'const x = 1; // %s\n' "FIX$(printf 'ME')" > "$repo/bad.js"
    tgit add bad.js >/dev/null 2>&1 || true
    assert_exit "C1 installed hook blocks a commit with an HL-6 marker" nonzero tgit commit -q -m bad
  else
    echo "SELFTEST: SKIP C1 (git missing)"
  fi

  SUITES=$((SUITES + 1))
  if (( ASSERT_FAILS )); then echo "SELFTEST: CHECK FAIL ($ASSERT_FAILS/$ASSERTS assertions)"; FAILS=$((FAILS + 1));
  else echo "SELFTEST: PASS ($ASSERTS/$ASSERTS assertions)"; fi
}

stack_tests
if [[ "${SKIP_SELFTEST:-0}" != "1" ]] && { [[ "$TARGET_DIR" == "$WF_ROOT" ]] || [[ "${SELFTEST:-0}" == "1" ]]; }; then self_tests; fi

echo "TEST: target=$TARGET_DIR suites=$SUITES"
if (( FAILS )); then echo "TEST: CHECK FAIL ($FAILS)"; exit 1; fi
echo "TEST: PASS"
exit 0
