#!/bin/sh
# Remove a feature's containers, worktree and tmux session.
# Keeps the feature folder and the git branch.
# Usage: kstack-feature-cleanup.sh <feature-name> [--dry-run] [--discard]
#   --dry-run  show what would be removed
#   --discard  remove the worktree even if it has uncommitted changes
set -eu
. "$(dirname "$0")/lib.sh"
need git

feature='' dry=0 discard=0
for arg in "$@"; do
  case $arg in
    --dry-run) dry=1 ;;
    --discard) discard=1 ;;
    -*) die "unknown option: $arg" ;;
    *) feature=$arg ;;
  esac
done
[ -n "$feature" ] || die "usage: kstack-feature-cleanup.sh <feature-name> [--dry-run] [--discard]"
resolve_feature "$feature"
# Leave the worktree, since we may be about to delete the current folder.
cd "$KS_WORKSPACE"

# Check everything first, so that a refusal leaves nothing half removed.
has_worktree=0
if [ -d "$KS_WORKTREE" ]; then
  [ "$(git -C "$KS_WORKTREE" rev-parse --show-toplevel 2>/dev/null)" = "$KS_WORKTREE" ] ||
    die "$KS_WORKTREE is not a git worktree; look at it by hand"
  has_worktree=1
  changes=$(git -C "$KS_WORKTREE" status --porcelain)
  if [ -n "$changes" ]; then
    printf '%s\n' "$changes"
    if [ "$discard" = 1 ]; then
      warn "these uncommitted changes will be lost"
    elif [ "$dry" = 0 ]; then
      die "the worktree has uncommitted changes; commit them, or pass --discard to lose them"
    else
      warn "uncommitted changes: cleanup will stop here unless you pass --discard"
    fi
  fi
fi

has_docker=0
if command -v docker >/dev/null 2>&1; then
  docker info >/dev/null 2>&1 || die "docker is not running, so containers cannot be checked"
  assert_project_is_ours "$feature" "$KS_WORKTREE"
  [ -z "$(project_containers "$feature")" ] || has_docker=1
  # Volumes can outlive their containers, for example after "down".
  if [ "$has_docker" = 0 ] && [ -n "$KS_FEATURE_DIR" ] && [ -f "$KS_FEATURE_DIR/.ports.env" ]; then
    [ -z "$(docker volume ls -q --filter "label=com.docker.compose.project=$feature")" ] || has_docker=1
  fi
fi

has_session=0
if command -v tmux >/dev/null 2>&1 && session_exists "$feature"; then
  if session_is_ours "$feature" "$KS_WORKTREE"; then
    has_session=1
  else
    warn "leaving tmux session '$feature': kstack did not create it for this feature"
  fi
fi

if [ "$dry" = 1 ]; then
  [ "$has_docker" = 0 ] || info "would remove: containers, volumes and locally built images of '$feature'"
  [ "$has_worktree" = 0 ] || info "would remove: worktree $KS_WORKTREE"
  [ "$has_session" = 0 ] || info "would remove: tmux session '$feature'"
  info "would keep: branch '$feature' and ${KS_FEATURE_DIR:-the feature folder}"
  exit 0
fi

if [ "$has_docker" = 1 ]; then
  # Run from features/, where there is no compose file to pick up by accident.
  (cd "$KS_WORKSPACE/features" && docker compose -p "$feature" down --volumes --remove-orphans --rmi local)
  for v in $(docker volume ls -q --filter "label=com.docker.compose.project=$feature"); do
    docker volume rm "$v" >/dev/null
  done
  info "removed: containers and volumes"
fi
[ -z "$KS_FEATURE_DIR" ] || rm -f "$KS_FEATURE_DIR/.ports.env"

if [ "$has_worktree" = 1 ]; then
  if [ "$discard" = 1 ]; then
    git -C "$KS_REPO" worktree remove --force "$KS_WORKTREE"
  else
    git -C "$KS_REPO" worktree remove "$KS_WORKTREE"
  fi
  info "removed: worktree"
fi

if [ "$has_session" = 1 ]; then
  current=''
  [ -z "${TMUX:-}" ] || current=$(tmux display-message -p '#S')
  if [ "$current" = "$feature" ]; then
    # Killing our own session would kill this script and the agent running it.
    warn "you are inside this session; close it with: tmux kill-session -t '=$feature'"
  else
    tmux kill-session -t "=$feature"
    info "removed: tmux session"
  fi
fi
info "kept: branch '$feature' and ${KS_FEATURE_DIR:-the feature folder}"
