#!/bin/sh
# Link the kstack skills into Claude Code, so they work as /kstack-init and so on.
# Usage: install.sh [--uninstall]
set -eu
root=$(cd "$(dirname "$0")" && pwd -P)
dest=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills
mkdir -p "$dest"
for dir in "$root"/skills/*/; do
  dir=${dir%/}
  link=$dest/$(basename "$dir")
  if [ -L "$link" ] && [ "$(readlink "$link")" = "$dir" ]; then
    if [ "${1:-}" = --uninstall ]; then
      rm "$link"
      echo "removed $link"
    else
      echo "already linked $link"
    fi
  elif [ "${1:-}" = --uninstall ]; then
    continue
  elif [ -e "$link" ] || [ -L "$link" ]; then
    echo "skipped $link: something else is already there" >&2
  else
    ln -s "$dir" "$link"
    echo "linked $link"
  fi
done
