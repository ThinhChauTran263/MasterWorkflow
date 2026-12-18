#!/usr/bin/env bash
# install-hook.sh [REPO_DIR] - install <git dir>/hooks/pre-commit as a wrapper that runs
# agent-workflow/commands/pre-commit.sh from the repository root (a copied or linked pre-commit.sh
# would resolve its checks relative to .git/hooks and block every commit).
# Exit: 0 installed or already installed, 2 BLOCKED (not a git repo, agent-workflow missing,
#       core.hooksPath set, or a different hook exists and FORCE is not 1).
set -euo pipefail
REPO_DIR="${1:-}"
if [[ -z "$REPO_DIR" ]]; then
  REPO_DIR="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "install-hook: BLOCKED - not inside a git repository" >&2; exit 2; }
fi
[[ -d "$REPO_DIR" ]] || { echo "install-hook: BLOCKED - dir not found: $REPO_DIR" >&2; exit 2; }
top="$(git -C "$REPO_DIR" rev-parse --show-toplevel 2>/dev/null)" || { echo "install-hook: BLOCKED - not a git repository: $REPO_DIR" >&2; exit 2; }
cd "$top"
[[ -f agent-workflow/commands/pre-commit.sh ]] || { echo "install-hook: BLOCKED - $top/agent-workflow/commands/pre-commit.sh not found" >&2; exit 2; }
hooks_path="$(git config --get core.hooksPath || true)"
if [[ -n "$hooks_path" ]]; then
  echo "install-hook: BLOCKED - core.hooksPath=$hooks_path, so git ignores <git dir>/hooks; add the wrapper there by hand" >&2
  exit 2
fi
git_dir="$(git rev-parse --git-dir)"
mkdir -p "$git_dir/hooks"
hook="$git_dir/hooks/pre-commit"
wrapper="$(printf '%s\n' '#!/usr/bin/env bash' 'exec bash "$(git rev-parse --show-toplevel)/agent-workflow/commands/pre-commit.sh" "$(git rev-parse --show-toplevel)"')"
if [[ -e "$hook" ]]; then
  if [[ "$(cat "$hook")" == "$wrapper" ]]; then
    chmod +x "$hook"
    echo "install-hook: OK - already installed: $hook"
    exit 0
  fi
  if [[ "${FORCE:-0}" != "1" ]]; then
    echo "install-hook: BLOCKED - $hook exists and is not the agent-workflow wrapper (set FORCE=1 to overwrite)" >&2
    exit 2
  fi
fi
printf '%s\n' "$wrapper" > "$hook"
chmod +x "$hook"
echo "install-hook: OK - installed $hook"
exit 0
