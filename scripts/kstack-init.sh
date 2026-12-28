#!/bin/sh
# Check that a repo is set up for kstack.
# Usage: kstack-init.sh [--fix] [--move] [path]
#   (no flags)  only check; exit 1 if something is missing
#   --fix       run git init if needed, and create features/ and worktree/
#   --move      move the repo into a new <repo>-workspace folder
set -eu
. "$(dirname "$0")/lib.sh"
need git

fix=0 move=0 path=.
for arg in "$@"; do
  case $arg in
    --fix) fix=1 ;;
    --move) move=1 ;;
    -*) die "unknown option: $arg" ;;
    *) path=$arg ;;
  esac
done
cd "$path"

problems=0
ok() { info "ok       $*"; }
missing() { info "missing  $*"; problems=$((problems + 1)); }

# 1. Git repo
repo=$(main_repo)
if [ -z "$repo" ]; then
  if [ "$fix" = 1 ]; then
    git init -q -b main
    repo=$(pwd -P)
    ok "git repo (created)"
  else
    missing "git repo: $(pwd -P) is not a git repo (--fix runs git init)"
    exit 1
  fi
else
  ok "git repo: $repo"
fi
cd "$repo"
repo=$(pwd -P)
name=$(basename "$repo")

# 2. Parent folder
parent=$(dirname "$repo")
if [ "$(basename "$parent")" = "$name-workspace" ]; then
  ok "workspace: $parent"
elif [ "$move" = 1 ]; then
  [ "$repo" != "$(cd "$HOME" && pwd -P)" ] || die "refusing to move your home folder"
  [ -d .git ] || die "$repo is a submodule or has a separate git dir; move it by hand"
  target=$parent/$name-workspace
  [ ! -e "$target" ] || die "$target already exists"
  mkdir "$target"
  cd "$target"
  mv "$repo" "$target/$name"
  repo=$target/$name
  parent=$target
  cd "$repo"
  git worktree repair >/dev/null 2>&1 || warn "could not repair linked worktrees; run: git worktree repair"
  ok "workspace: moved the repo to $repo"
else
  missing "workspace: the parent of $repo should be named $name-workspace (--move does this)"
  info "$problems problem(s)"
  exit 1
fi

# 3. Folders
for d in features worktree; do
  if [ -d "$parent/$d" ]; then
    ok "$d/"
  elif [ "$fix" = 1 ] || [ "$move" = 1 ]; then
    mkdir "$parent/$d"
    ok "$d/ (created)"
  else
    missing "$d/ (--fix creates it)"
  fi
done

# 4. What the other skills need
if git rev-parse -q --verify HEAD >/dev/null; then
  ok "has a commit"
else
  missing "first commit: git cannot create worktrees until the repo has one"
fi
if git remote get-url origin >/dev/null 2>&1; then
  ok "remote: origin"
else
  warn "no 'origin' remote: features will start from the local main, and /kstack-feature-pr will not work"
fi

[ "$problems" = 0 ] || { info "$problems problem(s)"; exit 1; }
info "ready: $repo"
