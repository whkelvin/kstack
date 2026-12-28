#!/bin/sh
# Copy skills from project-specific-skills/ into a project's .claude/skills/.
# Usage: kstack-seed-skills.sh list
#        kstack-seed-skills.sh copy [--replace] <skill>...
#   list       show each skill and whether the project has it:
#              new (not there), same (identical), differs (not identical)
#   copy       copy the named skills; one that differs is left alone
#   --replace  overwrite skills that differ
# Copies into the checkout you are in, or the main repo if you are elsewhere in
# the workspace.
set -eu
. "$(dirname "$0")/lib.sh"
need git

src=$(cd "$(dirname "$0")/../project-specific-skills" && pwd -P)
resolve_workspace
project=$(git rev-parse --show-toplevel 2>/dev/null) || project=$KS_REPO
dest=$project/.claude/skills

status_of() {
  if [ ! -e "$dest/$1" ] && [ ! -L "$dest/$1" ]; then
    echo new
  elif diff -r "$src/$1" "$dest/$1" >/dev/null 2>&1; then
    echo same
  else
    echo differs
  fi
}

list() {
  info "source=$src"
  info "project=$project"
  for f in "$src"/*/SKILL.md; do
    [ -f "$f" ] || continue
    name=$(basename "$(dirname "$f")")
    info "$(status_of "$name")  $name: $(sed -n 's/^description: *//p' "$f" | head -n 1)"
  done
}

copy() {
  replace=0
  if [ "${1:-}" = --replace ]; then replace=1; shift; fi
  [ $# -gt 0 ] || die "name at least one skill; see: kstack-seed-skills.sh list"

  # Check every name first, so a mistake copies nothing.
  for name in "$@"; do
    valid_feature "$name" || die "not a skill name: '$name'"
    [ -f "$src/$name/SKILL.md" ] || die "no skill called '$name' in $src"
    if [ "$replace" = 1 ] && [ "$(status_of "$name")" = differs ]; then
      [ ! -L "$dest/$name" ] || die "$dest/$name is a symlink; replace it by hand"
      # Only overwrite what git can bring back.
      [ -z "$(git -C "$project" status --porcelain --ignored -- ".claude/skills/$name")" ] ||
        die "$dest/$name has changes that are not committed; commit them before replacing it"
    fi
  done

  skipped=0
  for name in "$@"; do
    case $(status_of "$name") in
      same) info "same      $name"; continue ;;
      differs)
        if [ "$replace" = 0 ]; then
          info "skipped   $name (differs; --replace overwrites it)"
          skipped=1
          continue
        fi
        rm -rf "${dest:?}/$name"
        verb=replaced ;;
      *) verb=copied ;;
    esac
    mkdir -p "$dest"
    cp -R "$src/$name" "$dest/$name"
    info "$verb  $dest/$name"
    if git -C "$project" check-ignore -q ".claude/skills/$name/SKILL.md"; then
      warn "git ignores .claude/skills/$name, so feature worktrees will not get it"
    fi
  done
  [ "$skipped" = 0 ] || exit 1
}

cmd=${1:-}
[ $# -eq 0 ] || shift
case $cmd in
  list) list ;;
  copy) copy "$@" ;;
  *) die "usage: kstack-seed-skills.sh list | copy [--replace] <skill>..." ;;
esac
