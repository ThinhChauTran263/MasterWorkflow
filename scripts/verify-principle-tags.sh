#!/usr/bin/env bash
# verify-principle-tags.sh — Linter kiểm tra tag cố định VÀ 8 khóa cứng HL-1..HL-8 của bộ nguyên tắc agent-principles.
# Linter that checks the fixed tags AND the 8 hard locks HL-1..HL-8 of the agent-principles set.
#
# Usage: bash scripts/verify-principle-tags.sh [DIR]
#   DIR = project root (has AGENTS.md and .agents/rules/)  OR  agent-principles root (has VN/ and EN/).
#   DIR defaults to the current directory.
#
# For every one of the 52 principle files (master AGENTS.md, AGENTS.en.md and child files 01..25 in VN & EN):
#   1. Line 1 must be exactly the fixed tag:
#        master: <!-- @principles-v1 @master-agents @domains-25 -->
#        child:  <!-- @principles-v1 @skill-NN-<slug> -->
#   2. All 8 hard locks must be present somewhere in the file:
#        HL-1  "PRE-FLIGHT CHECK"
#        HL-2  "VIOLATION DETECTOR"
#        HL-3  "HARD STOP"
#        HL-4  "SHA-256" or "Checksum"
#        HL-5  "Independent Verifier" or "Kiểm chứng Độc lập"
#        HL-6  "HL-6." and "NO FAKE CODE / NO HASH CODE"
#        HL-7  "HL-7." and "NO GIVING UP"
#        HL-8  "HL-8." and "REAL EVIDENCE ONLY"
#   3. All 25 domains must exist.
# Exit 0 only if everything matches; otherwise exit 1 (commit/build/deploy must be blocked).
set -uo pipefail

ROOT="${1:-.}"
MASTER_TAG='<!-- @principles-v1 @master-agents @domains-25 -->'
EXPECTED_DOMAINS=25
fail=0
checked=0
lock_failures=0

err() { echo "TAG-GATE FAIL: $*" >&2; fail=1; }

line1() {
  # first line with trailing CR removed
  head -n 1 -- "$1" | tr -d '\r'
}

has() { grep -qF -- "$2" "$1"; }

# check_locks FILE — report every missing hard lock HL-1..HL-8 for this file
check_locks() {
  local f="$1"
  if ! has "$f" 'PRE-FLIGHT CHECK'; then
    err "$f is missing hard lock HL-1 (PRE-FLIGHT CHECK)"; lock_failures=$((lock_failures+1)); fi
  if ! has "$f" 'VIOLATION DETECTOR'; then
    err "$f is missing hard lock HL-2 (VIOLATION DETECTOR)"; lock_failures=$((lock_failures+1)); fi
  if ! has "$f" 'HARD STOP'; then
    err "$f is missing hard lock HL-3 (HARD STOP)"; lock_failures=$((lock_failures+1)); fi
  if ! has "$f" 'SHA-256' && ! has "$f" 'Checksum'; then
    err "$f is missing hard lock HL-4 (SHA-256 / Checksum)"; lock_failures=$((lock_failures+1)); fi
  if ! has "$f" 'Independent Verifier' && ! has "$f" 'Kiểm chứng Độc lập'; then
    err "$f is missing hard lock HL-5 (Independent Verifier / Kiểm chứng Độc lập)"; lock_failures=$((lock_failures+1)); fi
  if ! has "$f" 'HL-6.' || ! has "$f" 'NO FAKE CODE / NO HASH CODE'; then
    err "$f is missing hard lock HL-6 (HL-6. + NO FAKE CODE / NO HASH CODE)"; lock_failures=$((lock_failures+1)); fi
  if ! has "$f" 'HL-7.' || ! has "$f" 'NO GIVING UP'; then
    err "$f is missing hard lock HL-7 (HL-7. + NO GIVING UP)"; lock_failures=$((lock_failures+1)); fi
  if ! has "$f" 'HL-8.' || ! has "$f" 'REAL EVIDENCE ONLY'; then
    err "$f is missing hard lock HL-8 (HL-8. + REAL EVIDENCE ONLY)"; lock_failures=$((lock_failures+1)); fi
}

check_master() {
  local f="$1"
  if [ ! -f "$f" ]; then err "missing master file $f"; return; fi
  checked=$((checked+1))
  local got; got="$(line1 "$f")"
  if [ "$got" != "$MASTER_TAG" ]; then
    err "$f line 1 is '$got', expected '$MASTER_TAG' (missing or mismatched tag)"
  fi
  check_locks "$f"
}

check_children() {
  local dir="$1" lang="$2"   # lang = vn | en
  local n found=0 f base slug num expected got
  local -a matches
  if [ ! -d "$dir" ]; then err "missing directory $dir"; return; fi
  for n in $(seq -w 1 "$EXPECTED_DOMAINS"); do
    if [ "$lang" = "en" ]; then
      mapfile -t matches < <(find "$dir" -maxdepth 1 -type f -name "$n-*.en.md" | sort)
    else
      mapfile -t matches < <(find "$dir" -maxdepth 1 -type f -name "$n-*.md" ! -name '*.en.md' | sort)
    fi
    if [ "${#matches[@]}" -eq 0 ]; then
      err "$dir: domain $n ($lang) is missing"
      continue
    fi
    for f in "${matches[@]}"; do
      found=$((found+1))
      checked=$((checked+1))
      base="$(basename "$f")"
      slug="$base"; slug="${slug%.md}"; slug="${slug%.en}"
      expected="<!-- @principles-v1 @skill-$slug -->"
      got="$(line1 "$f")"
      if [ "$got" != "$expected" ]; then
        err "$f line 1 is '$got', expected '$expected' (missing or mismatched tag)"
      fi
      check_locks "$f"
    done
  done
  # flag any numbered file outside 01..EXPECTED_DOMAINS or with a wrong tag
  while IFS= read -r f; do
    base="$(basename "$f")"
    num="${base%%-*}"
    if [ "$((10#$num))" -lt 1 ] || [ "$((10#$num))" -gt "$EXPECTED_DOMAINS" ]; then
      err "$f is outside the expected range 01-$EXPECTED_DOMAINS (update EXPECTED_DOMAINS/master tag if a domain was added)"
    fi
  done < <(find "$dir" -maxdepth 1 -type f -name '[0-9][0-9]-*.md' | sort)
}

echo "Principle tag + hard-lock gate (HL-1..HL-8): $ROOT"
if [ -d "$ROOT/VN" ] && [ -d "$ROOT/EN" ]; then
  check_master "$ROOT/VN/AGENTS.md"
  check_master "$ROOT/EN/AGENTS.en.md"
  check_children "$ROOT/VN" vn
  check_children "$ROOT/EN" en
elif [ -f "$ROOT/AGENTS.md" ] || [ -d "$ROOT/.agents/rules" ]; then
  check_master "$ROOT/AGENTS.md"
  if [ -f "$ROOT/AGENTS.en.md" ]; then check_master "$ROOT/AGENTS.en.md"; fi
  vn_count=$(find "$ROOT/.agents/rules" -maxdepth 1 -type f -name '[0-9][0-9]-*.md' ! -name '*.en.md' 2>/dev/null | wc -l)
  en_count=$(find "$ROOT/.agents/rules" -maxdepth 1 -type f -name '[0-9][0-9]-*.en.md' 2>/dev/null | wc -l)
  if [ "$vn_count" -gt 0 ] || [ "$en_count" -eq 0 ]; then check_children "$ROOT/.agents/rules" vn; fi
  if [ "$en_count" -gt 0 ]; then check_children "$ROOT/.agents/rules" en; fi
else
  err "$ROOT is neither a project root (AGENTS.md + .agents/rules) nor an agent-principles root (VN/ + EN/)"
fi

if [ "$fail" -ne 0 ]; then
  echo "TAG-GATE: REJECTED — $checked file(s) checked, $lock_failures missing hard lock(s); see errors above (missing/mismatched tag or missing HL-1..HL-8). Commit/build/deploy blocked." >&2
  exit 1
fi
echo "TAG-GATE: PASS — $checked file(s) checked, all fixed tags match, all 8 hard locks HL-1..HL-8 present in every file, all $EXPECTED_DOMAINS domains present."
exit 0
