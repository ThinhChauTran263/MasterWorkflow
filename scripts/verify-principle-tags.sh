#!/usr/bin/env bash
# verify-principle-tags.sh — structure gate for the agent-principles kit (tags, survival block, rule IDs, EN/VN parity).
#
# Usage: bash scripts/verify-principle-tags.sh [DIR]      (DIR defaults to the current directory)
#   DIR = (a) kit root with EN/ and VN/ (for example agent-principles)
#         (b) one language dir that contains AGENTS.master.md (for example agent-principles/EN)
#         (c) a project root with an installed copy: AGENTS.md + .agents/rules/
#
# Checks:
#   master (AGENTS.master.md in a/b, AGENTS.md in c):
#     - line 1 is exactly: <!-- @principles-v2 @master-agents @domains-25 -->
#     - it holds the single Hard Locks spec: tokens HL-1. HL-2. HL-3 HL-4. HL-5. HL-6. HL-7 HL-8.
#   role files (same dir as the master in a/b, .agents/rules/ in c):
#     - exactly one NN-*.md for each NN in 01..25; numbered files outside 01..25 and any *.en.md (legacy layout) are errors
#     - line 1 is exactly: <!-- @principles-v2 @skill-<file name without .md> -->
#     - a survival block heading "## Survival rules" (EN) or "## Luật sống còn" (VN) and the tokens HL-3, HL-6, HL-8
#     - no copied Hard Locks section ("## Hard Locks" / "## Cơ chế khóa cứng")
#     - rule IDs: contains **NN#1 and **NN#QG, and every bold ID **NN# uses the file's own NN
#   (a) and (b): prompt-template.md and roles-catalog.md exist next to the master.
#   (a) only, EN/VN parity: identical sets of *.md file names, and for every role file identical sets of
#       rule-ID tokens NN#k / NN#QG (bold IDs and cross-references).
# Exit 0 = PASS, 1 = REJECTED (errors printed as "TAG-GATE FAIL: ...").
set -uo pipefail

ROOT="${1:-.}"
MASTER_TAG='<!-- @principles-v2 @master-agents @domains-25 -->'
EXPECTED_DOMAINS=25
fail=0
checked=0

err() { echo "TAG-GATE FAIL: $*" >&2; fail=1; }

line1() { head -n 1 -- "$1" | tr -d '\r'; }

has() { grep -qF -- "$2" "$1"; }

check_master() {
  local f="$1" token got
  if [ ! -f "$f" ]; then err "missing master file $f"; return; fi
  checked=$((checked + 1))
  got="$(line1 "$f")"
  if [ "$got" != "$MASTER_TAG" ]; then
    err "$f line 1 is '$got', expected '$MASTER_TAG'"
  fi
  for token in 'HL-1.' 'HL-2.' 'HL-3' 'HL-4.' 'HL-5.' 'HL-6.' 'HL-7' 'HL-8.'; do
    if ! has "$f" "$token"; then err "$f is missing the Hard Locks token '$token'"; fi
  done
}

check_child() {
  local f="$1" base nn expected got ids token
  base="$(basename "$f" .md)"
  nn="${base%%-*}"
  checked=$((checked + 1))
  expected="<!-- @principles-v2 @skill-$base -->"
  got="$(line1 "$f")"
  if [ "$got" != "$expected" ]; then
    err "$f line 1 is '$got', expected '$expected'"
  fi
  if ! grep -qE '^## (Survival rules|Luật sống còn)' "$f"; then
    err "$f has no survival block heading (## Survival rules / ## Luật sống còn)"
  fi
  for token in 'HL-3' 'HL-6' 'HL-8'; do
    if ! has "$f" "$token"; then err "$f survival block is missing '$token'"; fi
  done
  if grep -qE '^## (Hard Locks|Cơ chế khóa cứng)' "$f"; then
    err "$f still has a copied Hard Locks section (the full spec lives only in AGENTS.md)"
  fi
  if ! has "$f" "**$nn#1"; then err "$f has no core rule ID **$nn#1"; fi
  if ! has "$f" "**$nn#QG"; then err "$f has no quality gate ID **$nn#QG"; fi
  ids="$(grep -oE '\*\*[0-9]{2}#' "$f" | sort -u | grep -vxF "**$nn#" || true)"
  if [ -n "$ids" ]; then
    err "$f has bold rule IDs from another file: $(echo "$ids" | tr '\n' ' ')"
  fi
}

check_children() {
  local dir="$1" n f base num
  local -a matches
  if [ ! -d "$dir" ]; then err "missing directory $dir"; return; fi
  while IFS= read -r f; do
    err "$f uses the legacy *.en.md layout; rename it to *.md (EN is a separate language dir)"
  done < <(find "$dir" -maxdepth 1 -type f -name '*.en.md' | sort)
  for n in $(seq -w 1 "$EXPECTED_DOMAINS"); do
    mapfile -t matches < <(find "$dir" -maxdepth 1 -type f -name "$n-*.md" ! -name '*.en.md' | sort)
    if [ "${#matches[@]}" -eq 0 ]; then
      err "$dir: role file $n-*.md is missing"
      continue
    fi
    if [ "${#matches[@]}" -gt 1 ]; then
      err "$dir: more than one role file for $n: ${matches[*]}"
    fi
    for f in "${matches[@]}"; do check_child "$f"; done
  done
  while IFS= read -r f; do
    base="$(basename "$f")"
    num="${base%%-*}"
    if [ "$((10#$num))" -lt 1 ] || [ "$((10#$num))" -gt "$EXPECTED_DOMAINS" ]; then
      err "$f is outside the expected range 01-$EXPECTED_DOMAINS (update EXPECTED_DOMAINS and the master tag when adding a domain)"
    fi
  done < <(find "$dir" -maxdepth 1 -type f -name '[0-9][0-9]-*.md' | sort)
}

check_lang_dir() {
  local dir="$1" name
  check_master "$dir/AGENTS.master.md"
  for name in prompt-template.md roles-catalog.md; do
    if [ ! -f "$dir/$name" ]; then err "missing $dir/$name"; fi
  done
  check_children "$dir"
}

rule_ids() { grep -oE '[0-9]{2}#([0-9]+|QG)' "$1" | sort -u; }

check_parity() {
  local en="$1" vn="$2" names_en names_vn diff_out f name
  names_en="$(cd "$en" && find . -maxdepth 1 -type f -name '*.md' | sed 's|^\./||' | sort)"
  names_vn="$(cd "$vn" && find . -maxdepth 1 -type f -name '*.md' | sed 's|^\./||' | sort)"
  if [ "$names_en" != "$names_vn" ]; then
    diff_out="$(diff <(echo "$names_en") <(echo "$names_vn") | grep -E '^[<>]' | tr '\n' ' ')"
    err "EN/VN file sets differ (< EN only, > VN only): $diff_out"
  fi
  for f in "$en"/[0-9][0-9]-*.md; do
    [ -f "$f" ] || continue
    name="$(basename "$f")"
    [ -f "$vn/$name" ] || continue
    if [ "$(rule_ids "$f")" != "$(rule_ids "$vn/$name")" ]; then
      diff_out="$(diff <(rule_ids "$f") <(rule_ids "$vn/$name") | grep -E '^[<>]' | tr '\n' ' ')"
      err "$name: EN/VN rule IDs differ (< EN only, > VN only): $diff_out"
    fi
  done
}

echo "Principle structure gate (tags, survival block, rule IDs, parity): $ROOT"
if [ -d "$ROOT/EN" ] && [ -d "$ROOT/VN" ]; then
  check_lang_dir "$ROOT/EN"
  check_lang_dir "$ROOT/VN"
  check_parity "$ROOT/EN" "$ROOT/VN"
elif [ -f "$ROOT/AGENTS.master.md" ]; then
  check_lang_dir "$ROOT"
elif [ -f "$ROOT/AGENTS.md" ] || [ -d "$ROOT/.agents/rules" ]; then
  check_master "$ROOT/AGENTS.md"
  if [ -f "$ROOT/AGENTS.en.md" ]; then err "$ROOT/AGENTS.en.md is a legacy file; one language is installed as AGENTS.md"; fi
  check_children "$ROOT/.agents/rules"
else
  err "$ROOT is not a kit root (EN/ + VN/), a language dir (AGENTS.master.md) or a project root (AGENTS.md + .agents/rules/)"
fi

if [ "$fail" -ne 0 ]; then
  echo "TAG-GATE: REJECTED — $checked file(s) checked; see TAG-GATE FAIL lines above." >&2
  exit 1
fi
echo "TAG-GATE: PASS — $checked file(s) checked: tags, single Hard Locks spec, survival blocks, rule IDs and $EXPECTED_DOMAINS role files OK."
exit 0
