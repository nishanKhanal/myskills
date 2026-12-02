#!/usr/bin/env bash
# Install the skills in this repo for every coding agent found on this computer.
#
#   ./install.sh                     install (or refresh) every skill in skills/
#   ./install.sh <skill>...          install only the named skills
#   ./install.sh --uninstall         remove every link that points into this repo
#   ./install.sh --uninstall <skill>...
#
# Each skill is linked as ~/.agents/skills/<name> -> <repo>/skills/<name>, and each
# installed agent's skills folder gets <agent dir>/<name> -> ~/.agents/skills/<name>.
# Only links are created or removed. Existing files, and links that point somewhere
# else (skills from other sources), are left alone. Safe to run again.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
SKILLS="$REPO/skills"
SHARED="$HOME/.agents/skills"

# command | skills folder | label
AGENTS=(
  "claude|$HOME/.claude/skills|Claude Code"
  "opencode|$HOME/.config/opencode/skills|OpenCode"
  "copilot|$HOME/.copilot/skills|GitHub Copilot CLI"
)

UNINSTALL=0
PROBLEMS=0
NAMES=()
for arg in "$@"; do
  case "$arg" in
    --uninstall) UNINSTALL=1 ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    -*) echo "Unknown option: $arg" >&2; exit 1 ;;
    *) NAMES+=("${arg%/}") ;;
  esac
done

# Is $1 a symlink whose target resolves to $2?
links_to() {
  [ -L "$1" ] && [ "$(readlink -f "$1")" = "$(readlink -f "$2")" ]
}

# Create link $1 -> $2 unless something else is already at $1.
make_link() {
  if [ -L "$1" ] || [ ! -e "$1" ]; then
    if [ -L "$1" ] && ! links_to "$1" "$2"; then
      echo "  ! skipped $1: it links to $(readlink "$1"), not this repo" >&2
      PROBLEMS=1
      return 1
    fi
    ln -sfn "$2" "$1"
  else
    echo "  ! skipped $1: a real file or folder is already there" >&2
    PROBLEMS=1
    return 1
  fi
}

install_skill() {
  local name="$1" src="$SKILLS/$1"
  if [ ! -f "$src/SKILL.md" ]; then
    echo "No skill named '$name' (expected $src/SKILL.md)" >&2
    PROBLEMS=1
    return 0
  fi
  echo "$name"
  make_link "$SHARED/$name" "$src" || return 0
  local entry cmd dir label
  for entry in "${AGENTS[@]}"; do
    IFS='|' read -r cmd dir label <<<"$entry"
    if command -v "$cmd" >/dev/null 2>&1; then
      mkdir -p "$dir"
      if make_link "$dir/$name" "$SHARED/$name"; then echo "  linked for $label"; fi
    fi
  done
  return 0
}

uninstall_skill() {
  local name="$1" entry cmd dir label
  if ! links_to "$SHARED/$name" "$SKILLS/$name"; then
    [ -e "$SHARED/$name" ] || [ -L "$SHARED/$name" ] &&
      echo "  ! left $SHARED/$name alone: it isn't from this repo" >&2
    return 0
  fi
  echo "$name"
  for entry in "${AGENTS[@]}"; do
    IFS='|' read -r cmd dir label <<<"$entry"
    if [ -L "$dir/$name" ] && [ "$(readlink "$dir/$name")" = "$SHARED/$name" ]; then
      rm "$dir/$name"
      echo "  removed from $label"
    fi
  done
  rm "$SHARED/$name"
}

mkdir -p "$SHARED"

if [ "$UNINSTALL" = 1 ]; then
  if [ ${#NAMES[@]} -eq 0 ]; then
    # Every link in ~/.agents/skills that points into this repo, including skills
    # that have since been deleted from the repo.
    for link in "$SHARED"/*; do
      [ -L "$link" ] || continue
      case "$(readlink "$link")" in "$SKILLS"/*) NAMES+=("$(basename "$link")") ;; esac
    done
  fi
  for name in "${NAMES[@]}"; do uninstall_skill "$name"; done
  echo "Done. Your notes and other data were not touched."
  exit 0
fi

if [ ${#NAMES[@]} -eq 0 ]; then
  for dir in "$SKILLS"/*/; do NAMES+=("$(basename "$dir")"); done
fi
for name in "${NAMES[@]}"; do install_skill "$name"; done

echo
for entry in "${AGENTS[@]}"; do
  IFS='|' read -r cmd dir label <<<"$entry"
  command -v "$cmd" >/dev/null 2>&1 || echo "($label not found, skipped)"
done
if [ "$PROBLEMS" = 1 ]; then
  echo "Finished with problems: see the ! lines above. Nothing was overwritten."
  exit 1
fi
echo "Done. Run /skills in an agent to check. Each skill's README.md lists any settings it has."
