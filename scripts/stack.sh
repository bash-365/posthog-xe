#!/usr/bin/env bash
# Thin wrapper around the upstream hobby compose stack. Any deploy or change on XE needs
# Amr's explicit approval first (hub constitution § 10.5).
#   scripts/stack.sh config     validate the compose files
#   scripts/stack.sh pull       download images
#   scripts/stack.sh up         start the stack (detached)
#   scripts/stack.sh ps         container status
#   scripts/stack.sh logs [svc] follow logs
#   scripts/stack.sh down       stop and remove containers and networks (volumes kept)
set -euo pipefail
# shellcheck source=scripts/lib.sh
. "$(dirname "$0")/lib.sh"
load_env

cmd="${1:-}"
shift || true
case "$cmd" in
  config) dc config --quiet && log "compose config OK" ;;
  pull) dc pull ;;
  up) dc up -d --no-build --remove-orphans ;;
  ps) dc ps ;;
  logs) dc logs -f "$@" ;;
  down) dc down --remove-orphans ;;
  *) sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
