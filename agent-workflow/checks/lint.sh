#!/usr/bin/env bash
# lint.sh [TARGET_DIR] - fitness functions + HL-6 no-fake-code scan + stack linters.
# Exit: 0 PASS, 1 CHECK FAIL, 2 GATE BLOCKED (bad target / missing tool).
set -euo pipefail

WF_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="${1:-.}"
[[ -d "$TARGET_DIR" ]] || { echo "LINT: BLOCKED - target dir not found: $TARGET_DIR" >&2; exit 2; }
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
cd "$TARGET_DIR"

# Budgets (override via env)
MAX_AGENTS_LINES="${MAX_AGENTS_LINES:-200}"     # must stay < 200
MAX_FILE_LINES="${MAX_FILE_LINES:-1500}"
MAX_FILES="${MAX_FILES:-5000}"
MAX_DIFF_LINES="${MAX_DIFF_LINES:-800}"
ALLOW_DIRTY="${ALLOW_DIRTY:-0}"
# Process-level gates (set by CI on pull_request / by independent verifier)
: "${DIFF_BASE:=}"
: "${REQUIRE_REVIEW:=}"
: "${REVIEW_APPROVED:=}"

FAILS=0
fail() { echo "LINT: FAIL - $*"; FAILS=$((FAILS + 1)); }
info() { echo "LINT: $*"; }

list_files() {
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git ls-files --cached --others --exclude-standard
  else
    find . -type f \
      -not -path '*/.git/*' -not -path '*/node_modules/*' -not -path '*/target/*' \
      -not -path '*/dist/*' -not -path '*/build/*' -not -path '*/.venv/*' \
      -not -path '*/venv/*' -not -path '*/__pycache__/*' -not -path '*/.next/*' \
      | sed 's|^\./||'
  fi
}
FILES=()
while IFS= read -r f; do [[ -n "$f" && -f "$f" ]] && FILES+=("$f"); done < <(list_files)
info "target=$TARGET_DIR files=${#FILES[@]}"

# ---- Fitness: file-count budget (ThoughtWorks fitness function)
if (( ${#FILES[@]} > MAX_FILES )); then fail "file count ${#FILES[@]} > budget $MAX_FILES"; fi

# ---- Fitness: AGENTS.md strictly < 200 lines
agents_found=0
for a in AGENTS.md agent-workflow/AGENTS.md; do
  if [[ -f "$a" ]]; then
    agents_found=1
    n="$(wc -l < "$a" | tr -d ' ')"
    if (( n >= MAX_AGENTS_LINES )); then fail "$a has $n lines (must be < $MAX_AGENTS_LINES)"
    else info "PASS $a lines=$n (< $MAX_AGENTS_LINES)"; fi
  fi
done
if [[ "$TARGET_DIR" == "$WF_ROOT" && ! -f AGENTS.md ]]; then fail "agent-workflow/AGENTS.md missing"; fi
(( agents_found )) || info "note: no AGENTS.md in target"

# ---- Fitness: per-file line budget (NASA bounded size)
for f in "${FILES[@]}"; do
  case "$f" in
    *.lock|*-lock.json|*-lock.yaml|*.min.js|*.min.css|*.svg|*.map) continue ;;
  esac
  if grep -Iq . "$f" 2>/dev/null; then
    n="$(wc -l < "$f" | tr -d ' ')"
    (( n > MAX_FILE_LINES )) && fail "$f has $n lines > budget $MAX_FILE_LINES"
  fi
done

# ---- HL-6: NO FAKE CODE / NO HASH CODE
# Patterns are assembled from pieces so this script never matches itself.
T1="TO"; T2="DO"; F1="FIX"; F2="ME"; X1="XX"; X2="X"
S1="ST"; S2="UB"; H1="HA"; H2="SH"; P1="PLACE"; P2="HOLDER"; N1="Not"; N2="Implemented"
HL6_WORDS="\b(${T1}${T2}|${F1}${F2}|${X1}${X2}|${S1}${S2}|${H1}${H2}_CODE|${P1}${P2}|YOUR_CODE_${P1}|${N1}${N2}Exception|unimple""mented!|to""do!|unimple""mented|not imple""mented)\b"
ELL='\.\.\.'
HL6_ELL="(^|[[:space:]])(/*|//|#|\*|--|<!--)?[[:space:]]*${ELL}[[:space:]]*(\*/|-->)?[[:space:]]*$"
CODE_EXT='\.(java|kt|kts|scala|ts|tsx|js|jsx|mjs|cjs|vue|py|go|rs|c|h|cc|cpp|hpp|cs|rb|php|swift|sh|bash|sql|gradle)$'
hl6_hits=0
for f in "${FILES[@]}"; do
  grep -Iq . "$f" 2>/dev/null || continue
  if out="$(grep -nEIi "$HL6_WORDS" "$f" 2>/dev/null)"; then
    while IFS= read -r line; do echo "LINT: HL-6 $f:$line"; hl6_hits=$((hl6_hits + 1)); done <<< "$out"
  fi
  if [[ "$f" =~ $CODE_EXT ]]; then
    if out="$(grep -nEI "$HL6_ELL" "$f" 2>/dev/null)"; then
      while IFS= read -r line; do echo "LINT: HL-6 ellipsis-st""ub $f:$line"; hl6_hits=$((hl6_hits + 1)); done <<< "$out"
    fi
  fi
done
if (( hl6_hits )); then fail "HL-6 NO FAKE CODE: $hl6_hits violation(s)"; else info "PASS HL-6 no fake/st""ub code"; fi

# ---- Executable bits + shebang + bash syntax for workflow scripts
sh_count=0
for f in "${FILES[@]}"; do
  [[ "$f" == *.sh ]] || continue
  sh_count=$((sh_count + 1))
  head -n 1 "$f" | grep -q '^#!/usr/bin/env bash$' || fail "$f missing shebang #!/usr/bin/env bash"
  if [[ ! -x "$f" ]]; then
    mode="$(git ls-files -s -- "$f" 2>/dev/null | awk '{print $1}' || true)"
    if [[ "$mode" == "100755" ]]; then info "note: $f exec bit not on filesystem, recorded 100755 in git index"
    else fail "$f is not executable (chmod +x)"; fi
  fi
  bash -n "$f" 2>/dev/null || fail "$f bash syntax error"
done
info "shell scripts checked: $sh_count"

# ---- shellcheck (optional tool; runs when installed)
if command -v shellcheck >/dev/null 2>&1; then
  for f in "${FILES[@]}"; do
    [[ "$f" == *.sh ]] || continue
    shellcheck -S warning "$f" || fail "shellcheck $f"
  done
  info "shellcheck done"
else
  info "shellcheck not installed - skipped (bash -n still enforced)"
fi

# ---- Conflict markers (merge leftovers)
for f in "${FILES[@]}"; do
  grep -Iq . "$f" 2>/dev/null || continue
  if grep -qE '^(<{7}|={7}|>{7})([[:space:]]|$)' "$f"; then fail "merge conflict marker in $f"; fi
done

# ---- Stack linters
has() { command -v "$1" >/dev/null 2>&1; }
if [[ -f package.json ]]; then
  if ls eslint.config.* .eslintrc* >/dev/null 2>&1; then
    if [[ -x node_modules/.bin/eslint ]]; then
      node_modules/.bin/eslint . --max-warnings=0 || fail "eslint"
    elif has npx && [[ -d node_modules ]]; then
      npx --no-install eslint . --max-warnings=0 || fail "eslint"
    else fail "eslint configured but not installed (run npm ci)"; fi
  else info "note: no eslint config"; fi
fi
if [[ -f pom.xml ]]; then
  if grep -q 'maven-checkstyle-plugin' pom.xml; then
    has mvn || { echo "LINT: BLOCKED - checkstyle configured but mvn missing" >&2; exit 2; }
    mvn -B -q checkstyle:check || fail "checkstyle"
  else info "note: no maven-checkstyle-plugin in pom.xml"; fi
fi
py_files=0; for f in "${FILES[@]}"; do [[ "$f" == *.py ]] && py_files=1; done
if (( py_files )); then
  if has ruff; then ruff check . || fail "ruff"; else info "note: ruff not installed - python lint skipped"; fi
fi
if [[ -f Cargo.toml ]]; then
  if has cargo && cargo clippy --version >/dev/null 2>&1; then cargo clippy --all-targets -- -D warnings || fail "clippy"
  else info "note: clippy not available - skipped"; fi
fi

# ---- Git-level gates: whitespace, diff-size budget, HL-5 review approval
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if [[ -n "$DIFF_BASE" ]]; then
    git rev-parse --verify -q "$DIFF_BASE^{commit}" >/dev/null || { echo "LINT: BLOCKED - DIFF_BASE not found: $DIFF_BASE" >&2; exit 2; }
    range="$DIFF_BASE...HEAD"
    git diff --check "$range" || fail "whitespace errors in diff $range"
    changed="$(git diff --numstat "$range" | awk '{a+=$1; d+=$2} END {print a+d+0}')"
    info "diff $range changed lines=$changed (budget $MAX_DIFF_LINES)"
    (( changed > MAX_DIFF_LINES )) && fail "NASA bounded change: $changed lines > $MAX_DIFF_LINES (split the PR)"
  elif git rev-parse --verify -q HEAD >/dev/null; then
    git diff --check HEAD || fail "whitespace errors in working tree"
    changed="$( { git diff --numstat HEAD; git ls-files --others --exclude-standard | while IFS= read -r u; do [[ -f "$u" ]] && printf '%s\t0\n' "$(wc -l < "$u" | tr -d ' ')"; done; } | awk '{a+=$1; d+=$2} END {print a+d+0}')"
    info "uncommitted changed lines=$changed (budget $MAX_DIFF_LINES)"
    if [[ "$ALLOW_DIRTY" != "1" ]] && (( changed > MAX_DIFF_LINES )); then fail "NASA bounded change: $changed uncommitted lines > $MAX_DIFF_LINES"; fi
  fi
  if [[ "$REQUIRE_REVIEW" == "1" ]]; then
    if [[ "$REVIEW_APPROVED" == "1" ]] || git log -1 --format=%B 2>/dev/null | grep -qE '^Reviewed-by: .+'; then
      info "PASS HL-5 independent review recorded"
    else fail "HL-5 independent verifier approval missing (REVIEW_APPROVED=1 or 'Reviewed-by:' trailer)"; fi
  fi
fi

if (( FAILS )); then echo "LINT: CHECK FAIL ($FAILS)"; exit 1; fi
echo "LINT: PASS"
exit 0
