#!/usr/bin/env bash
# security-scan.sh [TARGET_DIR] - Microsoft SDL: secret scan + dangerous-sink (SAST-lite) scan.
# Exit: 0 PASS, 1 CHECK FAIL, 2 GATE BLOCKED.
set -euo pipefail

TARGET_DIR="${1:-.}"
[[ -d "$TARGET_DIR" ]] || { echo "SECURITY: BLOCKED - target dir not found: $TARGET_DIR" >&2; exit 2; }
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
cd "$TARGET_DIR"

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

# Patterns assembled from pieces so the scanner never flags its own definitions.
SECRET_PATTERNS=(
  "AWS access key|AKI""A[0-9A-Z]{16}"
  "GitHub token|gh""[pousr]_[A-Za-z0-9]{36}|github""_pat_[A-Za-z0-9_]{22,}"
  "OpenAI/Stripe-style key|sk""-[A-Za-z0-9_-]{20,}|sk""_(live|test)_[A-Za-z0-9]{20,}"
  "Slack token|xox""[abprs]-[A-Za-z0-9-]{10,}"
  "Google API key|AIza""[0-9A-Za-z_-]{35}"
  "Private key|-----BEGIN ([A-Z]+ )?PRIV""ATE KEY-----"
  "JWT|ey""J[A-Za-z0-9_-]{10,}\.ey""J[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}"
  "Hardcoded credential|(pass""wd|pass""word|pass""phrase|sec""ret|api""[_-]?key|access""[_-]?token|auth""[_-]?token|client""[_-]?secret)[\"']?[[:space:]]*[:=][[:space:]]*[\"'][^\"'$%{<[:space:]][^\"']{7,}[\"']"
)
CODE_EXT='\.(java|kt|kts|scala|ts|tsx|js|jsx|mjs|cjs|vue|py|go|rs|c|h|cc|cpp|hpp|cs|rb|php|swift|sh|bash|sql|gradle|xml|yml|yaml|properties)$'
# eval/exec preceded by "." are method calls (RegExp.prototype.exec, Mongoose exec, PyTorch model.eval), not sinks,
# unless the receiver is Node child_process (or its usual alias cp); execSync exists only there.
SINK_PATTERNS=(
  "dynamic eval|(^|[^.[:alnum:]_$])e""val[[:space:]]*\("
  "command exec|(^|[^.[:alnum:]_$])(ex""ec|os\.sys""tem)[[:space:]]*\(|Runtime\.getRuntime\(\)\.ex""ec[[:space:]]*\("
  "node child_process exec|(child_?[Pp]rocess|(^|[^.[:alnum:]_$])cp)[\"']?\)?\.ex""ec(Sync)?[[:space:]]*\(|(^|[^[:alnum:]_$])ex""ecSync[[:space:]]*\("
  "react raw HTML|dangerously""SetInnerHTML"
  "v-html directive|v-ht""ml="
  "innerHTML assignment|\.inner""HTML[[:space:]]*="
  "TLS verification disabled|verify[[:space:]]*=[[:space:]]*Fal""se|InsecureSkip""Verify[[:space:]]*:[[:space:]]*true|reject""Unauthorized[[:space:]]*:[[:space:]]*fal""se|Trust""AllCerts|NODE_TLS_REJECT_UNAUTHORIZED[\"']?[[:space:]]*[:=,][[:space:]]*[\"']?0"
  "SQL string concatenation|(exec""ute|exec""uteQuery|exec""uteUpdate|create""Query|create""NativeQuery|query)[[:space:]]*\([[:space:]]*[\"'][^\"']*(SEL""ECT|INS""ERT|UPD""ATE|DEL""ETE)[^\"']*[\"'][[:space:]]*\+"
  "Shell pipe to shell|curl[^|]*\|[[:space:]]*(ba)?sh"
)
# Allow-list marker: a line ending with "sdl-allow" (reviewed exception) is skipped.

HITS=0
report() { echo "SECURITY: $1 $2"; HITS=$((HITS + 1)); }

for f in "${FILES[@]}"; do
  grep -Iq . "$f" 2>/dev/null || continue
  # Committed secret files
  base="$(basename "$f")"
  case "$base" in
    .env|.env.*|*.pem|*.p12|*.pfx|id_rsa|id_ed25519|*.jks|*.keystore)
      [[ "$base" == *.example || "$base" == *.sample || "$base" == *.template ]] || report "SECRET-FILE" "$f" ;;
  esac
  for entry in "${SECRET_PATTERNS[@]}"; do
    name="${entry%%|*}"; pat="${entry#*|}"
    if out="$(grep -nEI "$pat" "$f" 2>/dev/null | grep -v 'sdl-allow[[:space:]]*$')"; then
      [[ -n "$out" ]] || continue
      while IFS= read -r line; do report "SECRET [$name]" "$f:${line%%:*}"; done <<< "$out"
    fi
  done
  if [[ "$f" =~ $CODE_EXT ]]; then
    for entry in "${SINK_PATTERNS[@]}"; do
      name="${entry%%|*}"; pat="${entry#*|}"
      if out="$(grep -nEI "$pat" "$f" 2>/dev/null | grep -v 'sdl-allow[[:space:]]*$')"; then
        [[ -n "$out" ]] || continue
        while IFS= read -r line; do report "SINK [$name]" "$f:${line%%:*}"; done <<< "$out"
      fi
    done
  fi
done

echo "SECURITY: target=$TARGET_DIR files=${#FILES[@]}"
if (( HITS )); then echo "SECURITY: CHECK FAIL ($HITS finding(s))"; exit 1; fi
echo "SECURITY: PASS (no secrets, no dangerous sinks)"
exit 0
