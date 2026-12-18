#!/usr/bin/env bash
# deploy-gate.sh [TARGET_DIR] - release/deploy gate.
# Runs ci-check, then: clean git tree, lockfile integrity, rollback readiness, readiness/SLO config, evidence log (HL-8).
# Exit: 0 PASS, 1 CHECK FAIL, 2 GATE BLOCKED.
# Env: ROLLBACK_PLAN=<file> (default: ROLLBACK.md | docs/ROLLBACK.md | docs/rollback.md | rollback.sh | DEPLOY.md)
#      REQUIRE_READINESS=1 to require a health/readiness endpoint or config in the target
#      EVIDENCE_DIR=<dir> (default: <git dir>/agent-workflow-evidence, else <target>/.agent-workflow/evidence)
set -euo pipefail
WF_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="${1:-.}"
if [[ ! -d "$TARGET_DIR" ]]; then echo "deploy-gate: GATE BLOCKED - target dir not found: $TARGET_DIR" >&2; exit 2; fi
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
FAILS=0
fail() { echo "DEPLOY: FAIL - $*"; FAILS=$((FAILS + 1)); }
ok() { echo "DEPLOY: PASS $*"; }

EVIDENCE_DIR="${EVIDENCE_DIR:-}"
if [[ -z "$EVIDENCE_DIR" ]]; then
  if gd="$(git -C "$TARGET_DIR" rev-parse --absolute-git-dir 2>/dev/null)"; then EVIDENCE_DIR="$gd/agent-workflow-evidence"
  else EVIDENCE_DIR="$TARGET_DIR/.agent-workflow/evidence"; fi
fi
mkdir -p "$EVIDENCE_DIR"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
EVIDENCE="$EVIDENCE_DIR/deploy-gate-$STAMP.log"
CI_LOG="$EVIDENCE_DIR/ci-check-$STAMP.log"

{
  echo "evidence: deploy-gate"
  echo "target: $TARGET_DIR"
  echo "utc: $STAMP"
  echo "host: $(uname -s) $(uname -r)"
  echo "bash: $BASH_VERSION"
} > "$EVIDENCE"

echo "=== [1/5 ci-check] ==="
rc=0
bash "$WF_ROOT/commands/ci-check.sh" "$TARGET_DIR" 2>&1 | tee "$CI_LOG" || rc=${PIPESTATUS[0]}
echo "ci-check exit: $rc" >> "$EVIDENCE"
echo "ci-check log: $CI_LOG" >> "$EVIDENCE"
echo "ci-check log sha256: $(sha256sum "$CI_LOG" | awk '{print $1}')" >> "$EVIDENCE"
if (( rc == 0 )); then ok "ci-check"; else fail "ci-check exit=$rc"; fi

echo ""
echo "=== [2/5 clean git tree] ==="
if git -C "$TARGET_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  head_sha="$(git -C "$TARGET_DIR" rev-parse HEAD 2>/dev/null || echo none)"
  dirty="$(git -C "$TARGET_DIR" status --porcelain --untracked-files=normal)"
  echo "git HEAD: $head_sha" >> "$EVIDENCE"
  if [[ -n "$dirty" ]]; then echo "$dirty"; fail "working tree not clean (commit or stash before deploy)"
  else ok "git tree clean at $head_sha"; fi
  echo "git dirty entries: $(printf '%s' "$dirty" | grep -c . || true)" >> "$EVIDENCE"
else
  echo "git HEAD: not-a-git-repo" >> "$EVIDENCE"
  fail "target is not a git repository (no traceable revision to deploy or roll back)"
fi

echo ""
echo "=== [3/5 lockfile integrity] ==="
lock_checked=0
for d in . frontend web client app ui backend server; do
  p="$TARGET_DIR/$d"
  if [[ -f "$p/package.json" ]]; then
    lock_checked=1
    if [[ -f "$p/package-lock.json" ]]; then
      if command -v npm >/dev/null 2>&1; then
        if (cd "$p" && npm ci --dry-run --ignore-scripts --no-audit --no-fund >/dev/null 2>&1); then ok "$d/package-lock.json in sync with package.json"
        else fail "$d/package-lock.json out of sync with package.json (run npm install and commit)"; fi
      else ok "$d/package-lock.json present (npm missing, sync check skipped)"; fi
    elif [[ -f "$p/pnpm-lock.yaml" || -f "$p/yarn.lock" ]]; then ok "$d lockfile present"
    else fail "$d/package.json without lockfile"; fi
  fi
  if [[ -f "$p/Cargo.toml" ]]; then lock_checked=1; [[ -f "$p/Cargo.lock" ]] && ok "$d/Cargo.lock present" || fail "$d/Cargo.lock missing"; fi
  if [[ -f "$p/go.mod" ]]; then lock_checked=1; [[ -f "$p/go.sum" ]] && ok "$d/go.sum present" || fail "$d/go.sum missing"; fi
done
(( lock_checked )) || ok "no lockfile-based manifest in target (nothing to verify)"
echo "lockfile checked: $lock_checked" >> "$EVIDENCE"

echo ""
echo "=== [4/5 rollback readiness + readiness/SLO] ==="
plan=""
if [[ -n "${ROLLBACK_PLAN:-}" ]]; then
  [[ -s "$TARGET_DIR/$ROLLBACK_PLAN" || -s "$ROLLBACK_PLAN" ]] && plan="$ROLLBACK_PLAN"
else
  for c in ROLLBACK.md docs/ROLLBACK.md docs/rollback.md rollback.sh DEPLOY.md docs/DEPLOY.md; do
    [[ -s "$TARGET_DIR/$c" ]] && { plan="$c"; break; }
  done
fi
if [[ -n "$plan" ]]; then ok "rollback plan: $plan"; else fail "no rollback plan (add ROLLBACK.md or set ROLLBACK_PLAN=<file>)"; fi
echo "rollback plan: ${plan:-missing}" >> "$EVIDENCE"

ready=""
if grep -rqsIE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=target \
  'actuator/health|/healthz|/health|/readyz|readinessProbe|livenessProbe|healthcheck' "$TARGET_DIR"; then ready="found"; fi
if [[ -n "$ready" ]]; then ok "readiness/health check configured"
elif [[ "${REQUIRE_READINESS:-0}" == "1" ]]; then fail "no health/readiness endpoint or probe found (REQUIRE_READINESS=1)"
else echo "DEPLOY: note - no health/readiness endpoint found (set REQUIRE_READINESS=1 for services)"; fi
echo "readiness: ${ready:-not-found}" >> "$EVIDENCE"

echo ""
echo "=== [5/5 evidence log (HL-8)] ==="
echo "deploy-gate failures: $FAILS" >> "$EVIDENCE"
if [[ -s "$EVIDENCE" ]] && grep -q '^ci-check exit: ' "$EVIDENCE"; then ok "evidence written: $EVIDENCE"
else fail "evidence log missing or incomplete"; fi
sha256sum "$EVIDENCE" | awk '{print "DEPLOY: evidence sha256 " $1}'

echo ""
if (( FAILS )); then echo "deploy-gate: GATE BLOCKED ($FAILS check(s) failed) exit=2"; exit 2; fi
echo "deploy-gate: PASS exit=0"
exit 0
