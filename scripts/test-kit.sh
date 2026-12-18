#!/usr/bin/env bash
# test-kit.sh — self-tests for install-principles.sh, install-principles.ps1 and verify-principle-tags.sh.
# Every case runs in a temp dir; the kit itself is only read.
# Exit: 0 PASS, 1 CHECK FAIL.
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
INSTALL="$KIT/scripts/install-principles.sh"
INSTALL_PS="$KIT/scripts/install-principles.ps1"
VERIFY="$KIT/scripts/verify-principle-tags.sh"

ASSERTS=0
ASSERT_FAILS=0
assert_exit() { # assert_exit <label> <expected exit code> <cmd...>
  local label="$1" want="$2" rc=0
  shift 2
  "$@" >/dev/null 2>&1 || rc=$?
  ASSERTS=$((ASSERTS + 1))
  if [ "$rc" -eq "$want" ]; then
    echo "KIT-TEST: PASS $label (exit=$rc)"
  else
    echo "KIT-TEST: FAIL $label (exit=$rc, expected $want)"
    ASSERT_FAILS=$((ASSERT_FAILS + 1))
  fi
}
assert_eq() { # assert_eq <label> <expected> <actual>
  ASSERTS=$((ASSERTS + 1))
  if [ "$2" = "$3" ]; then
    echo "KIT-TEST: PASS $1 ($3)"
  else
    echo "KIT-TEST: FAIL $1 (expected $2, got $3)"
    ASSERT_FAILS=$((ASSERT_FAILS + 1))
  fi
}

tmp="$(mktemp -d 2>/dev/null || mktemp -d -t kit)"
trap 'rm -rf "$tmp"' EXIT

count_rules() { find "$1/.agents/rules" -maxdepth 1 -type f -name '*.md' | wc -l | tr -d ' '; }
exists() { if [ -e "$1" ]; then echo present; else echo absent; fi; }

# Installer (bash): install, check, drift, reinstall, language switch
t="$tmp/en"; mkdir -p "$t"
assert_exit "bash install EN into empty target" 0 bash "$INSTALL" --lang EN --target "$t"
assert_exit "verify-principle-tags on the installed copy" 0 bash "$VERIFY" "$t"
assert_exit "check after install" 0 bash "$INSTALL" --lang EN --target "$t" --check
echo "local edit" >> "$t/.agents/rules/03-test.md"
assert_exit "check detects an edited rule file" 1 bash "$INSTALL" --lang EN --target "$t" --check
assert_exit "reinstall over the edited copy" 0 bash "$INSTALL" --lang EN --target "$t"
assert_exit "check after reinstall" 0 bash "$INSTALL" --lang EN --target "$t" --check
assert_exit "install VN over EN" 0 bash "$INSTALL" --lang VN --target "$t"
assert_exit "check VN after the language switch" 0 bash "$INSTALL" --lang VN --target "$t" --check
assert_eq "rule files after the language switch" 25 "$(count_rules "$t")"
assert_exit "check EN reports drift on a VN install" 1 bash "$INSTALL" --lang EN --target "$t" --check

# Installer (bash): v1 leftovers are removed
t="$tmp/v1"; mkdir -p "$t"
bash "$INSTALL" --lang EN --target "$t" >/dev/null
mkdir -p "$t/.agents/locks"
printf '%s\n# 01 old\n' '<!-- @principles-v1 @skill-01-general -->' > "$t/.agents/rules/01-general.en.md"
printf '%s\n# AGENTS old\n' '<!-- @principles-v1 @master-agents @domains-25 -->' > "$t/AGENTS.en.md"
printf 'abc *AGENTS.md\n' > "$t/.agents/locks/principles.sha256"
assert_exit "check reports v1 leftovers" 1 bash "$INSTALL" --lang EN --target "$t" --check
assert_exit "install removes v1 leftovers" 0 bash "$INSTALL" --lang EN --target "$t"
assert_eq "tagged .agents/rules/01-general.en.md removed" absent "$(exists "$t/.agents/rules/01-general.en.md")"
assert_eq "tagged AGENTS.en.md removed" absent "$(exists "$t/AGENTS.en.md")"
assert_eq ".agents/locks removed" absent "$(exists "$t/.agents/locks")"
assert_eq "rule files after cleanup" 25 "$(count_rules "$t")"

# Installer (bash): safety and usage
t="$tmp/foreign"; mkdir -p "$t"
printf '# Project notes\nKeep this file.\n' > "$t/AGENTS.md"
cp "$t/AGENTS.md" "$tmp/foreign-AGENTS.orig"
assert_exit "foreign AGENTS.md blocks install" 2 bash "$INSTALL" --lang EN --target "$t"
if cmp -s "$t/AGENTS.md" "$tmp/foreign-AGENTS.orig" && [ ! -e "$t/.agents" ]; then same=identical; else same=changed; fi
assert_eq "foreign AGENTS.md untouched and nothing written" identical "$same"
assert_exit "--force installs over a foreign AGENTS.md" 0 bash "$INSTALL" --lang EN --target "$t" --force
assert_exit "--lang XX is a usage error" 2 bash "$INSTALL" --lang XX --target "$tmp/en"
assert_exit "missing target is blocked" 2 bash "$INSTALL" --lang EN --target "$tmp/does-not-exist"

# Installer (bash): adapters
t="$tmp/adapters"; mkdir -p "$t"
printf '# my own Claude notes\n' > "$t/CLAUDE.md"
assert_exit "install with adapters" 0 bash "$INSTALL" --lang EN --target "$t" --with-adapters
assert_eq "Kiro steering 01-general.md created" present "$(exists "$t/.kiro/steering/01-general.md")"
assert_eq "Cursor core.mdc created" present "$(exists "$t/.cursor/rules/core.mdc")"
assert_eq "existing CLAUDE.md kept" "# my own Claude notes" "$(head -n 1 "$t/CLAUDE.md" | tr -d '\r')"
assert_exit "check with adapters reports the kept CLAUDE.md" 1 bash "$INSTALL" --lang EN --target "$t" --check --with-adapters
assert_exit "check without adapters ignores them" 0 bash "$INSTALL" --lang EN --target "$t" --check

# Installer (pwsh)
if command -v pwsh >/dev/null 2>&1; then
  winpath() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else printf '%s' "$1"; fi; }
  ps_install() { pwsh -NoProfile -File "$(winpath "$INSTALL_PS")" "$@"; }
  t="$tmp/ps"; mkdir -p "$t"
  assert_exit "pwsh install EN" 0 ps_install -Lang EN -Target "$(winpath "$t")"
  assert_exit "pwsh -Check after install" 0 ps_install -Lang EN -Target "$(winpath "$t")" -Check
  assert_exit "bash --check accepts the pwsh install" 0 bash "$INSTALL" --lang EN --target "$t" --check
  echo "local edit" >> "$t/.agents/rules/09-frontend.md"
  assert_exit "pwsh -Check detects an edited rule file" 1 ps_install -Lang EN -Target "$(winpath "$t")" -Check
  t="$tmp/ps-foreign"; mkdir -p "$t"
  printf '# Project notes\n' > "$t/AGENTS.md"
  assert_exit "pwsh foreign AGENTS.md blocks install" 2 ps_install -Lang EN -Target "$(winpath "$t")"
  assert_exit "pwsh -Lang XX is a usage error" 2 ps_install -Lang XX -Target "$(winpath "$t")"
else
  echo "KIT-TEST: SKIP pwsh not found"
fi

# Verifier negatives on a temp copy of agent-principles
fresh_copy() { rm -rf "$tmp/kit"; mkdir -p "$tmp/kit"; cp -R "$KIT/agent-principles/." "$tmp/kit/"; }
fresh_copy
assert_exit "verify passes on an unmodified copy" 0 bash "$VERIFY" "$tmp/kit"
sed -i '/^## Survival rules/d' "$tmp/kit/EN/05-docker.md"
assert_exit "verify rejects a removed survival heading" 1 bash "$VERIFY" "$tmp/kit"
fresh_copy
printf '\n## Hard Locks\n' >> "$tmp/kit/EN/06-security.md"
assert_exit "verify rejects a copied Hard Locks section" 1 bash "$VERIFY" "$tmp/kit"
fresh_copy
sed -i 's/\*\*02#2/**02#9/' "$tmp/kit/VN/02-backend.md"
assert_exit "verify rejects a changed VN rule ID (parity)" 1 bash "$VERIFY" "$tmp/kit"
fresh_copy
sed -i '1s/.*/<!-- @principles-v1 @skill-05-docker -->/' "$tmp/kit/EN/05-docker.md"
assert_exit "verify rejects a wrong tag" 1 bash "$VERIFY" "$tmp/kit"
fresh_copy
cp "$tmp/kit/EN/02-backend.md" "$tmp/kit/EN/02-backend.en.md"
assert_exit "verify rejects a legacy *.en.md file" 1 bash "$VERIFY" "$tmp/kit"

if [ "$ASSERT_FAILS" -ne 0 ]; then
  echo "KIT-TEST: CHECK FAIL ($ASSERT_FAILS/$ASSERTS assertions failed)"
  exit 1
fi
echo "KIT-TEST: PASS ($ASSERTS/$ASSERTS)"
exit 0
