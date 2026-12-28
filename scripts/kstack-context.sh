#!/bin/sh
# Print the paths for a feature.
# Usage: kstack-context.sh [feature-name]
set -eu
. "$(dirname "$0")/lib.sh"

resolve_feature "${1:-}"
info "feature=$KS_FEATURE"
info "workspace=$KS_WORKSPACE"
info "repo=$KS_REPO"
info "worktree=$KS_WORKTREE"
info "feature_dir=$KS_FEATURE_DIR"
[ -d "$KS_WORKTREE" ] || die "no worktree for '$KS_FEATURE'; run /kstack-feature-init"
[ -n "$KS_FEATURE_DIR" ] || die "no feature folder for '$KS_FEATURE'; run /kstack-feature-init"
for f in description design build review; do
  if [ -f "$KS_FEATURE_DIR/$f.md" ]; then info "$f.md=present"; else info "$f.md=missing"; fi
done
