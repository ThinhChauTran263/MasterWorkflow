#!/usr/bin/env bash
# dependency-audit.sh [TARGET_DIR] - lockfile integrity + CVE audit + GitHub Actions SHA pinning.
# Exit: 0 PASS, 1 CHECK FAIL, 2 GATE BLOCKED.
# Env: AUDIT_LEVEL (npm, default high), REQUIRE_AUDIT_TOOLS=1 to fail when an audit tool is missing,
#      ALLOW_OFFLINE=1 to downgrade network audit errors to warnings.
set -euo pipefail

TARGET_DIR="${1:-.}"
[[ -d "$TARGET_DIR" ]] || { echo "DEPS: BLOCKED - target dir not found: $TARGET_DIR" >&2; exit 2; }
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
cd "$TARGET_DIR"
AUDIT_LEVEL="${AUDIT_LEVEL:-high}"
REQUIRE_AUDIT_TOOLS="${REQUIRE_AUDIT_TOOLS:-0}"
ALLOW_OFFLINE="${ALLOW_OFFLINE:-0}"
has() { command -v "$1" >/dev/null 2>&1; }
FAILS=0
fail() { echo "DEPS: FAIL - $*"; FAILS=$((FAILS + 1)); }
info() { echo "DEPS: $*"; }
missing_tool() { if [[ "$REQUIRE_AUDIT_TOOLS" == "1" ]]; then fail "$1 not installed (REQUIRE_AUDIT_TOOLS=1)"; else info "note: $1 not installed - CVE audit skipped"; fi; }

audit_dirs=()
for d in . frontend web client app ui backend server; do [[ -d "$d" ]] && audit_dirs+=("$d"); done

for d in "${audit_dirs[@]}"; do
  # ---- npm / pnpm / yarn
  if [[ -f "$d/package.json" ]]; then
    if [[ -f "$d/package-lock.json" ]]; then
      info "lockfile OK: $d/package-lock.json"
      if has npm; then
        if out="$(cd "$d" && npm audit --package-lock-only --audit-level="$AUDIT_LEVEL" 2>&1)"; then info "npm audit ($d) PASS"; 
        elif grep -qiE 'ENOTFOUND|ETIMEDOUT|ECONNREFUSED|network|audit endpoint' <<< "$out"; then
          if [[ "$ALLOW_OFFLINE" == "1" ]]; then info "warn: npm audit offline in $d"; else fail "npm audit could not reach registry in $d (set ALLOW_OFFLINE=1 if intentional)"; fi
        else echo "$out"; fail "npm audit ($d) found vulnerabilities >= $AUDIT_LEVEL"; fi
      else missing_tool npm; fi
    elif [[ -f "$d/pnpm-lock.yaml" ]]; then
      info "lockfile OK: $d/pnpm-lock.yaml"
      if has pnpm; then (cd "$d" && pnpm audit --audit-level "$AUDIT_LEVEL") || fail "pnpm audit ($d)"; else missing_tool pnpm; fi
    elif [[ -f "$d/yarn.lock" ]]; then
      info "lockfile OK: $d/yarn.lock"
      if has yarn; then (cd "$d" && yarn npm audit --severity "$AUDIT_LEVEL") || fail "yarn audit ($d)"; else missing_tool yarn; fi
    else fail "$d/package.json has no lockfile (package-lock.json / pnpm-lock.yaml / yarn.lock)"; fi
  fi
  # ---- Python
  if [[ -f "$d/requirements.txt" ]]; then
    if has pip-audit; then (cd "$d" && pip-audit -r requirements.txt) || fail "pip-audit ($d)"; else missing_tool pip-audit; fi
  fi
  # ---- Rust
  if [[ -f "$d/Cargo.toml" ]]; then
    [[ -f "$d/Cargo.lock" ]] || fail "$d/Cargo.toml has no Cargo.lock"
    if has cargo-audit || { has cargo && cargo audit --version >/dev/null 2>&1; }; then (cd "$d" && cargo audit) || fail "cargo audit ($d)"; else missing_tool cargo-audit; fi
  fi
  # ---- Go
  if [[ -f "$d/go.mod" ]]; then
    [[ -f "$d/go.sum" ]] || fail "$d/go.mod has no go.sum"
    if has govulncheck; then (cd "$d" && govulncheck ./...) || fail "govulncheck ($d)"; else missing_tool govulncheck; fi
  fi
  # ---- Maven / Gradle: lock-free ecosystems; OWASP dependency-check if configured or installed
  if [[ -f "$d/pom.xml" ]]; then
    if grep -q 'dependency-check-maven' "$d/pom.xml"; then
      if [[ -x "$d/mvnw" ]]; then (cd "$d" && ./mvnw -B -q org.owasp:dependency-check-maven:check) || fail "OWASP dependency-check ($d)"
      elif has mvn; then (cd "$d" && mvn -B -q org.owasp:dependency-check-maven:check) || fail "OWASP dependency-check ($d)"
      else fail "dependency-check configured but Maven missing"; fi
    elif has dependency-check; then (cd "$d" && dependency-check --scan . --failOnCVSS 7) || fail "OWASP dependency-check ($d)"
    else info "note: Maven project $d - no lockfile standard; OWASP dependency-check not configured (add dependency-check-maven for CVE gate)"; fi
    # Maven wrapper integrity: wrapper jar must be committed if wrapper is used
    if [[ -f "$d/mvnw" && ! -f "$d/.mvn/wrapper/maven-wrapper.properties" ]]; then fail "$d/mvnw without .mvn/wrapper/maven-wrapper.properties"; fi
  fi
done

# ---- Supply chain: GitHub Actions must be pinned to a full 40-char commit SHA
if [[ -d .github/workflows ]]; then
  while IFS= read -r wf; do
    while IFS= read -r line; do
      ref="$(sed -E 's/^[[:space:]-]*uses:[[:space:]]*//; s/[[:space:]]*#.*$//; s/[\"'"'"']//g' <<< "$line")"
      [[ "$ref" == ./* || "$ref" == docker://* ]] && continue
      ver="${ref##*@}"
      if [[ "$ref" != *@* ]]; then fail "$wf: unpinned action '$ref'"
      elif [[ "$ver" == "main" || "$ver" == "master" ]]; then fail "$wf: action pinned to moving branch '$ref'"
      elif [[ ! "$ver" =~ ^[0-9a-f]{40}$ ]]; then fail "$wf: action '$ref' not pinned to a 40-char commit SHA"
      fi
    done < <(grep -E '^[[:space:]-]*uses:' "$wf" || true)
  done < <(find .github/workflows -maxdepth 1 -type f \( -name '*.yml' -o -name '*.yaml' \))
  info "GitHub Actions pinning checked"
fi

echo "DEPS: target=$TARGET_DIR"
if (( FAILS )); then echo "DEPS: CHECK FAIL ($FAILS)"; exit 1; fi
echo "DEPS: PASS"
exit 0
