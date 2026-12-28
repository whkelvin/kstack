#!/bin/sh
# Create the worktree, feature folder and tmux session for a feature.
# Safe to run again: it keeps anything that already exists.
# Usage: kstack-feature-init.sh <feature-name>
set -eu
. "$(dirname "$0")/lib.sh"
need git
need tmux

[ $# -eq 1 ] || die "usage: kstack-feature-init.sh <feature-name>"
resolve_feature "$1"
feature=$KS_FEATURE

if session_exists "$feature" && ! session_is_ours "$feature" "$KS_WORKTREE"; then
  die "a tmux session named '$feature' already exists and is not from this feature"
fi

# 1. Worktree from the latest main
if [ -d "$KS_WORKTREE" ]; then
  [ "$(git -C "$KS_WORKTREE" rev-parse --show-toplevel 2>/dev/null)" = "$KS_WORKTREE" ] ||
    die "$KS_WORKTREE exists but is not a git worktree"
  info "worktree: kept $KS_WORKTREE"
else
  cd "$KS_REPO"
  if git show-ref --verify --quiet "refs/heads/$feature"; then
    die "branch '$feature' already exists; pick another name, or check it out with: git -C '$KS_REPO' worktree add '$KS_WORKTREE' $feature"
  fi
  if git remote get-url origin >/dev/null 2>&1; then
    git fetch --quiet origin || die "could not fetch origin, so main may be out of date"
    git remote set-head origin --auto >/dev/null 2>&1 || true
    base=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD || echo origin/main)
  else
    base=main
    warn "no origin remote; starting from the local main"
  fi
  git rev-parse -q --verify "$base^{commit}" >/dev/null || die "cannot find $base"
  mkdir -p "$KS_WORKSPACE/worktree"
  git worktree add --quiet --no-track -b "$feature" "$KS_WORKTREE" "$base"
  info "worktree: $KS_WORKTREE (from $base, $(git rev-parse --short "$base"))"
fi

# 2. Feature folder
if [ -z "$KS_FEATURE_DIR" ]; then
  KS_FEATURE_DIR=$KS_WORKSPACE/features/$(date +%Y-%m-%d)-$feature
fi
mkdir -p "$KS_FEATURE_DIR/artifacts"
info "feature folder: $KS_FEATURE_DIR"

# 3. tmux session with commands typed in but not run
prefill() {
  # Wait for the shell to draw its prompt, or the text can be lost.
  _i=0
  while [ "$_i" -lt 50 ]; do
    [ -n "$(tmux capture-pane -p -t "=$feature:$1" | tr -d '[:space:]')" ] && break
    sleep 0.1
    _i=$((_i + 1))
  done
  sleep 0.3
  tmux send-keys -t "=$feature:$1" -l "$2"
}
if session_exists "$feature"; then
  info "tmux: kept session '$feature'"
else
  # The feature folder is outside the worktree, so give Claude access to it.
  rel="../../features/$(basename "$KS_FEATURE_DIR")"
  tmux new-session -d -s "$feature" -n claude -c "$KS_WORKTREE"
  tmux set-option -t "=$feature:" @kstack_worktree "$KS_WORKTREE"
  tmux new-window -d -t "=$feature:" -n nvim -c "$KS_WORKTREE"
  prefill claude "claude --add-dir $rel"
  prefill nvim "nvim"
  info "tmux: session '$feature' with windows claude and nvim"
fi

# 4. Local stack
if [ -f "$KS_WORKTREE/compose.kstack.yaml" ]; then
  info "stack: compose.kstack.yaml present"
else
  info "stack: compose.kstack.yaml missing"
fi

if [ -n "${TMUX:-}" ]; then
  info "open it with: tmux switch-client -t '=$feature'"
else
  info "open it with: tmux attach -t '=$feature'"
fi
