#!/bin/sh
# Run a feature's copy of the app with Docker Compose.
# Usage: kstack-stack.sh <command> [--feature name] [args]
#   up             check, pick free ports, build, start, wait until healthy
#   down           stop and remove the containers; keeps the data volumes
#   urls           print each port variable and its local address
#   ps             list the containers
#   logs [args]    show logs; args go to docker compose logs
#   exec <args>    run a command in a service
#   check          check that the compose file can run in parallel
#
# The app is described by compose.kstack.yaml in the worktree. Host ports must
# use variables named KSTACK_PORT_<NAME>; this script gives each one a free port
# and remembers it in the feature folder.
set -eu
. "$(dirname "$0")/lib.sh"
need docker
need jq

[ $# -ge 1 ] || die "usage: kstack-stack.sh up|down|urls|ps|logs|exec|check [--feature name]"
cmd=$1
shift
name=''
if [ "${1:-}" = --feature ]; then
  [ $# -ge 2 ] || die "--feature needs a name"
  name=$2
  shift 2
fi

resolve_feature "$name"
[ -d "$KS_WORKTREE" ] || die "no worktree for '$KS_FEATURE'"
[ -n "$KS_FEATURE_DIR" ] || die "no feature folder for '$KS_FEATURE'"
file=$KS_WORKTREE/compose.kstack.yaml
ports=$KS_FEATURE_DIR/.ports.env
[ -f "$file" ] || die "missing $file; /kstack-feature-init explains how to write it"

dc() {
  if [ -f "$KS_WORKTREE/.env" ]; then
    docker compose -p "$KS_FEATURE" --project-directory "$KS_WORKTREE" \
      --env-file "$KS_WORKTREE/.env" --env-file "$ports" -f "$file" "$@"
  else
    docker compose -p "$KS_FEATURE" --project-directory "$KS_WORKTREE" \
      --env-file "$ports" -f "$file" "$@"
  fi
}

port_vars() { grep -v '^[[:space:]]*#' "$file" | grep -oE 'KSTACK_PORT_[A-Z0-9_]+' | sort -u; }

# Ports that are taken: listening now, published by docker, or reserved by
# another feature in this workspace.
used_ports() {
  if command -v ss >/dev/null 2>&1; then
    ss -Htln | awk '{print $4}' | sed 's/.*://'
  elif command -v lsof >/dev/null 2>&1; then
    lsof -nP -iTCP -sTCP:LISTEN | awk 'NR>1 {print $9}' | sed 's/.*://'
  else
    die "need ss or lsof to find free ports"
  fi
  docker ps --format '{{.Ports}}' | grep -oE ':[0-9]+->' | tr -dc '0-9\n' || true
  for f in "$KS_WORKSPACE"/features/*/.ports.env; do
    [ -f "$f" ] && [ "$f" != "$ports" ] && sed -n 's/^KSTACK_PORT_[A-Z0-9_]*=//p' "$f"
  done
  return 0
}

lock=${TMPDIR:-/tmp}/kstack-ports-$(id -u).lock
locked=0
unlock() { [ "$locked" = 0 ] || { rmdir "$lock" 2>/dev/null || true; locked=0; }; }
trap unlock EXIT
trap 'exit 130' INT TERM

assign_ports() {
  i=0
  until mkdir "$lock" 2>/dev/null; do
    i=$((i + 1))
    [ "$i" -lt 100 ] || die "another run holds $lock; if none is running, remove that folder"
    sleep 0.2
  done
  locked=1
  used=$(used_ports | sort -u)
  running=$(docker ps -q --filter "label=com.docker.compose.project=$KS_FEATURE")
  # Start at a different place per feature so ports tend to stay the same.
  next=$((20000 + $(printf '%s' "$KS_WORKTREE" | cksum | cut -d' ' -f1) % 9000))
  tmp=$ports.tmp
  printf 'KSTACK_FEATURE=%s\n' "$KS_FEATURE" >"$tmp"
  for var in $(port_vars); do
    port=''
    [ -f "$ports" ] && port=$(sed -n "s/^$var=//p" "$ports")
    # Keep the old port if our own stack is using it, or if it is still free.
    if [ -n "$port" ] && [ -z "$running" ] && printf '%s\n' "$used" | grep -qx "$port"; then
      port=''
    fi
    if [ -z "$port" ]; then
      while printf '%s\n' "$used" | grep -qx "$next"; do next=$((next + 1)); done
      port=$next
    fi
    used=$(printf '%s\n%s' "$used" "$port")
    printf '%s=%s\n' "$var" "$port" >>"$tmp"
  done
  mv "$tmp" "$ports"
  unlock
}

urls() {
  sed -n 's/^KSTACK_PORT_\([A-Z0-9_]*\)=\(.*\)$/\1 127.0.0.1:\2/p' "$ports"
}

# Reject settings that would make two copies of the stack collide.
check() {
  config=$(dc config --format json) || die "compose.kstack.yaml is not valid"
  mine=$(sed -n 's/^KSTACK_PORT_[A-Z0-9_]*=//p' "$ports" | jq -R . | jq -sc .)
  found=$(printf '%s' "$config" | jq -r --arg f "$KS_FEATURE" --argjson mine "$mine" '
    (.services | to_entries[] | .key as $s | .value |
      (select(.container_name) | "\($s): remove container_name"),
      (select(.network_mode == "host") | "\($s): remove network_mode: host"),
      (.ports[]? |
        (select(.published != null) | select((.published | tostring) as $p | $mine | index($p) | not)
          | "\($s): host port \(.published) is fixed; use a KSTACK_PORT_ variable"),
        (select(.published == null) | "\($s): port \(.target) needs a KSTACK_PORT_ variable"),
        (select(.host_ip != "127.0.0.1") | "\($s): publish port \(.target) on 127.0.0.1 only"))),
    ((.volumes // {}, .networks // {}) | to_entries[]
      | select(.value.external == true or ((.value.name // "") | startswith($f + "_") | not))
      | "\(.key): shared between stacks; remove external and name")
  ')
  if [ -n "$found" ]; then
    printf '%s\n' "$found" | sed 's/^/  - /' >&2
    die "compose.kstack.yaml cannot run in parallel until these are fixed"
  fi
}

case $cmd in
  up)
    assert_project_is_ours "$KS_FEATURE" "$KS_WORKTREE"
    try=1
    out=$(mktemp)
    while :; do
      assign_ports
      check
      # Keep the exit code of compose while still showing its output.
      { dc up -d --build --wait --wait-timeout "${KSTACK_WAIT:-300}" 2>&1 && echo 0 >"$out.rc" || echo 1 >"$out.rc"; } | tee "$out"
      rc=$(cat "$out.rc")
      [ "$rc" != 0 ] || break
      if [ "$try" -lt 3 ] && grep -qiE 'port is already allocated|address already in use' "$out"; then
        warn "a port was taken while starting; trying other ports"
        dc down >/dev/null 2>&1 || true
        rm -f "$ports"
        try=$((try + 1))
        continue
      fi
      rm -f "$out" "$out.rc"
      die "the stack did not start; see: kstack-stack.sh logs --feature $KS_FEATURE"
    done
    rm -f "$out" "$out.rc"
    info "stack '$KS_FEATURE' is up"
    urls ;;
  check)
    [ -f "$ports" ] || assign_ports
    for var in $(port_vars); do grep -q "^$var=" "$ports" || { assign_ports; break; }; done
    check
    info "ok: compose.kstack.yaml can run in parallel" ;;
  down | urls | ps | logs | exec)
    [ -f "$ports" ] || die "stack '$KS_FEATURE' has not been started"
    assert_project_is_ours "$KS_FEATURE" "$KS_WORKTREE"
    case $cmd in
      urls) urls ;;
      down) dc down --remove-orphans ;;
      logs) dc logs --no-color "$@" ;;
      ps) dc ps -a "$@" ;;
      exec) dc exec -T "$@" ;;
    esac ;;
  *) die "unknown command: $cmd" ;;
esac
