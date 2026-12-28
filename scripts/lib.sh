# shellcheck shell=sh
# shellcheck disable=SC2034  # the KS_ variables are used by the scripts that source this
# Shared helpers for the kstack scripts. Source this file; do not run it.
#
# Layout (for a repo called "shop"):
#   shop-workspace/
#     features/YYYY-MM-DD-<feature>/   docs and artifacts, outside git
#     shop/                            the git repo
#     worktree/<feature>/              one git worktree per feature

info() { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || die "$1 is required but not installed"; }

valid_feature() {
  printf '%s\n' "$1" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$'
}

# Print the main checkout of the repo we are in, even from a linked worktree.
main_repo() {
  git worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p'
}

# Set KS_REPO, KS_REPO_NAME and KS_WORKSPACE. Works from the repo, any of its
# worktrees, or anywhere inside the workspace folder.
resolve_workspace() {
  KS_REPO=''
  _dir=$(pwd -P)
  while [ "$_dir" != / ]; do
    _base=$(basename "$_dir")
    case $_base in
      ?*-workspace)
        if [ -e "$_dir/${_base%-workspace}/.git" ]; then
          KS_REPO=$_dir/${_base%-workspace}
          break
        fi ;;
    esac
    _dir=$(dirname "$_dir")
  done
  [ -n "$KS_REPO" ] || die "not inside a kstack workspace; run /kstack:init first"
  KS_REPO_NAME=$(basename "$KS_REPO")
  KS_WORKSPACE=$(dirname "$KS_REPO")
}

# Set KS_FEATURE, KS_WORKTREE and KS_FEATURE_DIR (empty if there is no folder).
# With no name, work it out from the current directory.
resolve_feature() {
  resolve_workspace
  KS_FEATURE=${1:-}
  if [ -z "$KS_FEATURE" ]; then
    _here=$(pwd -P)
    case $_here in
      "$KS_WORKSPACE"/worktree/*)
        KS_FEATURE=${_here#"$KS_WORKSPACE"/worktree/}
        KS_FEATURE=${KS_FEATURE%%/*} ;;
      "$KS_WORKSPACE"/features/*)
        KS_FEATURE=${_here#"$KS_WORKSPACE"/features/}
        KS_FEATURE=${KS_FEATURE%%/*}
        KS_FEATURE=$(printf '%s\n' "$KS_FEATURE" | sed -E 's/^[0-9]{4}-[0-9]{2}-[0-9]{2}-//') ;;
      *) die "no feature name given, and the current folder is not a feature worktree" ;;
    esac
  fi
  valid_feature "$KS_FEATURE" || die "feature name must be kebab-case: '$KS_FEATURE'"
  KS_WORKTREE=$KS_WORKSPACE/worktree/$KS_FEATURE
  KS_FEATURE_DIR=''
  for _d in "$KS_WORKSPACE"/features/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-"$KS_FEATURE"; do
    [ -d "$_d" ] && KS_FEATURE_DIR=$_d
  done
  return 0
}

# Is the tmux session with this name the one kstack made for this worktree?
session_exists() { tmux has-session -t "=$1" 2>/dev/null; }
session_is_ours() {
  [ "$(tmux show-options -t "=$1:" -qv @kstack_worktree 2>/dev/null)" = "$2" ]
}

# Container ids for a compose project, running or not.
project_containers() {
  docker ps -aq --filter "label=com.docker.compose.project=$1"
}

# Stop if a compose project with this name was started from another folder, so
# two repos that share a feature name never touch each other's containers.
assert_project_is_ours() {
  for _id in $(project_containers "$1"); do
    _wd=$(docker inspect -f '{{index .Config.Labels "com.docker.compose.project.working_dir"}}' "$_id")
    [ "$_wd" = "$2" ] || die "docker project '$1' belongs to $_wd, not $2"
  done
}
