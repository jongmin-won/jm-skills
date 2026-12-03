#!/bin/bash
# Link this kit into ~/.claude: import CLAUDE.md and link skills. Safe to run again.
set -e
KIT="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.claude/skills"
LINE="@$KIT/CLAUDE.md"
touch "$HOME/.claude/CLAUDE.md"
grep -qxF "$LINE" "$HOME/.claude/CLAUDE.md" || printf '\n%s\n' "$LINE" >> "$HOME/.claude/CLAUDE.md"
[ -f "$KIT/local/servers.md" ] || cp "$KIT/local/servers.example.md" "$KIT/local/servers.md"
for d in "$KIT"/skills/*/; do
  [ -f "$d/SKILL.md" ] || continue
  n="$(basename "$d")"
  [ -e "$HOME/.claude/skills/$n" ] && [ ! -L "$HOME/.claude/skills/$n" ] && { echo "skip $n: a real directory exists"; continue; }
  ln -sfn "$d" "$HOME/.claude/skills/$n"
  echo "linked skill $n"
done
echo "done: $LINE is in ~/.claude/CLAUDE.md"
