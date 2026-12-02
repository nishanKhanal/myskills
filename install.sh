#!/usr/bin/env bash
# Install the skills in this repo for every coding agent found on this computer.
#
#   ./install.sh                     install (or update) every skill in skills/
#   ./install.sh <skill>...          install only the named skills
#   ./install.sh --uninstall         remove every skill this repo installed
#   ./install.sh --uninstall <skill>...
#
# Each skill folder is copied (not linked) to ~/.agents/skills/<name>/ and to the
# skills folder of each installed agent. The copies don't depend on this repo, so it
# can be deleted afterwards. To update, pull the repo and run this again.
#
# Every copy gets a marker file, .installed-by-agent-skills. A folder is only ever
# replaced or removed if it has that marker, so skills from other sources are safe.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
SKILLS="$REPO/skills"
SHARED="$HOME/.agents/skills"
MARKER=".installed-by-agent-skills"

# Agents with their own skills folder: command | skills folder | label
# ~/.agents/skills always gets a copy too. Agents that read it directly need no entry
# here; that includes Codex (user skills: $HOME/.agents/skills,
# see https://learn.chatgpt.com/codex/build-skills).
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
    -h|--help) awk 'NR == 1 { next } /^#/ { sub(/^# ?/, ""); print; next } { exit }' "$0"; exit 0 ;;
    -*) echo "Unknown option: $arg" >&2; exit 1 ;;
    *) NAMES+=("${arg%/}") ;;
  esac
done

warn() { echo "  ! $*" >&2; PROBLEMS=1; }

# Was the folder at $1 installed by this script?
ours() { [ -d "$1" ] && [ ! -L "$1" ] && [ -f "$1/$MARKER" ]; }

# Copy skill folder $1 to $2, replacing an earlier copy of ours.
copy_skill() {
  local src="$1" dest="$2"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    if ! ours "$dest"; then
      warn "skipped $dest: something not installed by agent-skills is already there"
      return 1
    fi
  fi
  local tmp="$dest.installing.$$"
  rm -rf "$tmp"
  cp -R "$src" "$tmp"
  echo "Installed by $REPO on $(date +%F). Safe to delete with the whole folder." > "$tmp/$MARKER"
  if [ -e "$dest" ]; then rm -rf "$dest"; fi
  mv "$tmp" "$dest"
}

install_skill() {
  local name="$1" src="$SKILLS/$1"
  if [ ! -f "$src/SKILL.md" ]; then
    echo "No skill named '$name' (expected $src/SKILL.md)" >&2
    PROBLEMS=1
    return 0
  fi
  echo "$name"
  mkdir -p "$SHARED"
  copy_skill "$src" "$SHARED/$name" && echo "  copied to $SHARED/$name"
  local entry cmd dir label
  for entry in "${AGENTS[@]}"; do
    IFS='|' read -r cmd dir label <<<"$entry"
    if command -v "$cmd" >/dev/null 2>&1; then
      mkdir -p "$dir"
      if copy_skill "$src" "$dir/$name"; then echo "  copied for $label"; fi
    fi
  done
  return 0
}

# All folders this script may have installed a skill into.
TARGETS=("$SHARED")
for entry in "${AGENTS[@]}"; do
  IFS='|' read -r cmd dir label <<<"$entry"
  TARGETS+=("$dir")
done

if [ "$UNINSTALL" = 1 ]; then
  for target in "${TARGETS[@]}"; do
    [ -d "$target" ] || continue
    for folder in "$target"/*/; do
      folder="${folder%/}"
      ours "$folder" || continue
      name="$(basename "$folder")"
      if [ ${#NAMES[@]} -gt 0 ] && [[ ! " ${NAMES[*]} " == *" $name "* ]]; then continue; fi
      rm -rf "$folder"
      echo "removed $folder"
    done
  done
  echo "Done. Files the skills created while in use (such as notes) were not touched."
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
