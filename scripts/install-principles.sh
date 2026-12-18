#!/usr/bin/env bash
# install-principles.sh — install, update or check one language of the agent-principles kit in a project.
#
# Usage: bash scripts/install-principles.sh [--lang EN|VN] [--target DIR] [--check] [--force] [--with-adapters]
#   --lang EN|VN      language to install (default EN)
#   --target DIR      project root to install into (default .)
#   --check           write nothing; report every file that differs from the kit source
#   --force           overwrite an AGENTS.md that is not a kit file, and existing adapter files
#   --with-adapters   also copy the tool adapters: CLAUDE.md, GEMINI.md, .aider.conf.yml,
#                     .github/copilot-instructions.md, .cursor/rules/*.mdc, .kiro/steering/*.md
#
# Copy map (source = <kit>/agent-principles/<LANG>): AGENTS.master.md -> AGENTS.md, NN-*.md -> .agents/rules/,
# prompt-template.md and roles-catalog.md -> .agents/. Stale kit files from older installs are removed.
# Exit: 0 ok, 1 drift (check mode), 2 usage error or blocked.
set -euo pipefail

usage() { sed -n '2,14p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//' >&2; exit 2; }

LANG_CODE=EN
TARGET=.
CHECK=0
FORCE=0
ADAPTERS=0
while [ $# -gt 0 ]; do
  case "$1" in
    --lang) [ $# -ge 2 ] || usage; LANG_CODE="$2"; shift 2 ;;
    --target) [ $# -ge 2 ] || usage; TARGET="$2"; shift 2 ;;
    --check) CHECK=1; shift ;;
    --force) FORCE=1; shift ;;
    --with-adapters) ADAPTERS=1; shift ;;
    -h|--help) usage ;;
    *) echo "INSTALL: BLOCKED - unknown option '$1'" >&2; usage ;;
  esac
done

case "$LANG_CODE" in
  EN|VN) ;;
  *) echo "INSTALL: BLOCKED - --lang must be EN or VN, got '$LANG_CODE'" >&2; exit 2 ;;
esac
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SRC="$KIT/agent-principles/$LANG_CODE"
[ -f "$SRC/AGENTS.master.md" ] || { echo "INSTALL: BLOCKED - source not found: $SRC/AGENTS.master.md" >&2; exit 2; }
[ -d "$TARGET" ] || { echo "INSTALL: BLOCKED - target dir not found: $TARGET" >&2; exit 2; }
TARGET="$(cd "$TARGET" && pwd -P)"

line1() { head -n 1 -- "$1" | tr -d '\r'; }
is_kit_file() { [ -f "$1" ] && [[ "$(line1 "$1")" == '<!-- @principles-v'* ]]; }
is_kit_master() { is_kit_file "$1" && [[ "$(line1 "$1")" == *'@master-agents'* ]]; }
same_text() { [ -f "$2" ] && diff -q --strip-trailing-cr -- "$1" "$2" >/dev/null 2>&1; }

PAIR_SRC=()
PAIR_DST=()
ROLE_NAMES=()
add_pair() { PAIR_SRC+=("$1"); PAIR_DST+=("$2"); }
add_pair "$SRC/AGENTS.master.md" AGENTS.md
for f in "$SRC"/[0-9][0-9]-*.md; do
  [ -f "$f" ] || continue
  ROLE_NAMES+=("$(basename "$f")")
  add_pair "$f" ".agents/rules/$(basename "$f")"
done
add_pair "$SRC/prompt-template.md" .agents/prompt-template.md
add_pair "$SRC/roles-catalog.md" .agents/roles-catalog.md

ADAPTER_LIST=()
if [ "$ADAPTERS" -eq 1 ] && [ "$TARGET" != "$KIT" ]; then
  for rel in CLAUDE.md GEMINI.md .aider.conf.yml .github/copilot-instructions.md; do ADAPTER_LIST+=("$rel"); done
  for f in "$KIT"/.cursor/rules/*.mdc "$KIT"/.kiro/steering/*.md; do
    [ -f "$f" ] && ADAPTER_LIST+=("${f#"$KIT"/}")
  done
fi

in_roles() {
  local name
  for name in "${ROLE_NAMES[@]}"; do [ "$name" = "$1" ] && return 0; done
  return 1
}

# Stale kit files: tagged rule files that are not in the source set, a tagged AGENTS.en.md, and the
# v1 leftovers (old catalog copies, checksum files, NN-*.en.md rule files) once AGENTS.md is a kit file.
list_stale() {
  local f name
  for f in "$TARGET"/.agents/rules/*.md; do
    [ -f "$f" ] || continue
    name="$(basename "$f")"
    if is_kit_file "$f" && ! in_roles "$name"; then echo ".agents/rules/$name"; fi
  done
  if is_kit_master "$TARGET/AGENTS.en.md"; then echo AGENTS.en.md; fi
  if is_kit_master "$TARGET/AGENTS.md"; then
    if [ -f "$TARGET/AGENTS.en.md" ] && [[ "$(line1 "$TARGET/AGENTS.en.md")" == '# AGENTS.en.md — '* ]]; then
      echo AGENTS.en.md
    fi
    for name in .agents/rules/roles-catalog.md .agents/rules/roles-catalog.en.md \
                .agents/locks/principles.sha256 .agents/locks/principles.en.sha256; do
      if [ -f "$TARGET/$name" ]; then echo "$name"; fi
    done
    for name in "${ROLE_NAMES[@]}"; do
      if [ -f "$TARGET/.agents/rules/${name%.md}.en.md" ]; then echo ".agents/rules/${name%.md}.en.md"; fi
    done
  fi
}

stale_files() { list_stale | sort -u; }

if [ "$CHECK" -eq 1 ]; then
  drift=0
  count=0
  for i in "${!PAIR_SRC[@]}"; do
    count=$((count + 1))
    if ! same_text "${PAIR_SRC[$i]}" "$TARGET/${PAIR_DST[$i]}"; then
      echo "CHECK: drift ${PAIR_DST[$i]}"
      drift=$((drift + 1))
    fi
  done
  for rel in ${ADAPTER_LIST[@]+"${ADAPTER_LIST[@]}"}; do
    count=$((count + 1))
    if ! same_text "$KIT/$rel" "$TARGET/$rel"; then
      echo "CHECK: drift $rel (adapter)"
      drift=$((drift + 1))
    fi
  done
  while IFS= read -r rel; do
    [ -n "$rel" ] || continue
    echo "CHECK: drift $rel (stale kit file, removed by install)"
    drift=$((drift + 1))
  done < <(stale_files)
  if [ "$drift" -eq 0 ]; then
    echo "CHECK: OK ($count files, lang=$LANG_CODE)"
    exit 0
  fi
  echo "CHECK: DRIFT ($drift)"
  exit 1
fi

if [ -f "$TARGET/AGENTS.md" ] && ! is_kit_master "$TARGET/AGENTS.md" && [ "$FORCE" -eq 0 ]; then
  echo "INSTALL: BLOCKED - $TARGET/AGENTS.md is not a kit file (use --force)" >&2
  exit 2
fi

mkdir -p "$TARGET/.agents/rules"
for i in "${!PAIR_SRC[@]}"; do
  cp -- "${PAIR_SRC[$i]}" "$TARGET/${PAIR_DST[$i]}"
done
count="${#PAIR_SRC[@]}"

for rel in ${ADAPTER_LIST[@]+"${ADAPTER_LIST[@]}"}; do
  if [ -f "$TARGET/$rel" ] && [ "$FORCE" -eq 0 ]; then
    if ! same_text "$KIT/$rel" "$TARGET/$rel"; then echo "INSTALL: kept existing $rel"; fi
    continue
  fi
  mkdir -p "$(dirname "$TARGET/$rel")"
  cp -- "$KIT/$rel" "$TARGET/$rel"
  count=$((count + 1))
done

while IFS= read -r rel; do
  [ -n "$rel" ] || continue
  rm -f -- "$TARGET/$rel"
  echo "INSTALL: removed $rel"
done < <(stale_files)
if [ -d "$TARGET/.agents/locks" ] && [ -z "$(ls -A "$TARGET/.agents/locks")" ]; then
  rmdir "$TARGET/.agents/locks"
  echo "INSTALL: removed .agents/locks/"
fi

echo "INSTALL: OK ($count files, lang=$LANG_CODE) -> $TARGET"
exit 0
