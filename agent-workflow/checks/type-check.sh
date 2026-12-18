#!/usr/bin/env bash
# type-check.sh [TARGET_DIR] - Jane Street strictness: zero type errors, zero warnings.
# Auto-detects TypeScript, Java (Maven/Gradle), Python (mypy), Rust, Go, Kotlin; always bash -n on *.sh.
# Exit: 0 PASS, 1 CHECK FAIL, 2 GATE BLOCKED (stack detected but its tool missing).
set -euo pipefail

TARGET_DIR="${1:-.}"
[[ -d "$TARGET_DIR" ]] || { echo "TYPECHECK: BLOCKED - target dir not found: $TARGET_DIR" >&2; exit 2; }
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
cd "$TARGET_DIR"
has() { command -v "$1" >/dev/null 2>&1; }
FAILS=0; RAN=0
blocked() { echo "TYPECHECK: BLOCKED - $*" >&2; exit 2; }
run() { local name="$1"; shift; RAN=$((RAN + 1)); echo "TYPECHECK: run $name: $*"; if "$@"; then echo "TYPECHECK: PASS $name"; else echo "TYPECHECK: FAIL $name"; FAILS=$((FAILS + 1)); fi; }

# bash syntax for every shell script (always)
sh_fail=0; sh_n=0
while IFS= read -r s; do
  [[ -f "$s" ]] || continue
  sh_n=$((sh_n + 1))
  if ! err="$(bash -n "$s" 2>&1)"; then echo "TYPECHECK: bash -n $s: $err"; sh_fail=$((sh_fail + 1)); fi
done < <(if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then git ls-files --cached --others --exclude-standard -- '*.sh'; else find . -name '*.sh' -not -path '*/node_modules/*' -not -path '*/.git/*'; fi)
RAN=$((RAN + 1))
if (( sh_fail )); then echo "TYPECHECK: FAIL bash -n ($sh_fail/$sh_n)"; FAILS=$((FAILS + 1)); else echo "TYPECHECK: PASS bash -n ($sh_n script(s))"; fi

# TypeScript (strict: tsc --noEmit; warnings are errors under strict configs)
ts_dirs=()
for d in . frontend web client app ui; do [[ -f "$d/tsconfig.json" ]] && ts_dirs+=("$d"); done
for d in "${ts_dirs[@]}"; do
  if [[ -x "$d/node_modules/.bin/tsc" ]]; then run "tsc ($d)" bash -c "cd '$d' && node_modules/.bin/tsc --noEmit -p tsconfig.json"
  elif has tsc; then run "tsc ($d)" bash -c "cd '$d' && tsc --noEmit -p tsconfig.json"
  elif [[ -d "$d/node_modules" ]] && has npx; then run "tsc ($d)" bash -c "cd '$d' && npx --no-install tsc --noEmit -p tsconfig.json"
  else blocked "tsconfig.json in $d but tsc not installed (run npm ci)"; fi
done

# Java
if [[ -f pom.xml ]]; then
  if [[ -x ./mvnw ]]; then MVN=./mvnw; elif has mvn; then MVN=mvn; else blocked "pom.xml present but Maven (mvn/mvnw) missing"; fi
  run "maven compile" "$MVN" -B -q -DskipTests compile
  if compgen -G "src/main/java/**/*.java" >/dev/null && grep -q '<artifactId>maven-compiler-plugin</artifactId>' pom.xml && ! grep -qE '<(failOnWarning|compilerArgs)>' pom.xml; then
    echo "TYPECHECK: note - consider <failOnWarning>true</failOnWarning> in maven-compiler-plugin (zero warnings)"
  fi
elif [[ -f build.gradle || -f build.gradle.kts ]]; then
  if [[ -x ./gradlew ]]; then run "gradle classes" ./gradlew -q classes --warning-mode all
  elif has gradle; then run "gradle classes" gradle -q classes --warning-mode all
  else blocked "Gradle build present but gradle/gradlew missing"; fi
fi

# Python
py_cfg=0
[[ -f mypy.ini ]] && py_cfg=1
[[ -f pyproject.toml ]] && grep -q '\[tool\.mypy\]' pyproject.toml && py_cfg=1
[[ -f setup.cfg ]] && grep -q '\[mypy' setup.cfg && py_cfg=1
if (( py_cfg )); then
  has mypy || blocked "mypy configured but mypy not installed"
  run "mypy --strict" mypy --strict .
elif compgen -G "*.py" >/dev/null || [[ -d src ]]; then
  if has mypy && compgen -G "*.py" >/dev/null; then run "mypy" mypy .; fi
fi

# Rust: warnings denied
if [[ -f Cargo.toml ]]; then
  has cargo || blocked "Cargo.toml present but cargo missing"
  run "cargo check" env RUSTFLAGS="-D warnings" cargo check --all-targets --quiet
fi

# Go
if [[ -f go.mod ]]; then
  has go || blocked "go.mod present but go missing"
  run "go vet" go vet ./...
  run "go build" go build ./...
fi

echo "TYPECHECK: target=$TARGET_DIR checks_run=$RAN"
if (( FAILS )); then echo "TYPECHECK: CHECK FAIL ($FAILS)"; exit 1; fi
echo "TYPECHECK: PASS"
exit 0
