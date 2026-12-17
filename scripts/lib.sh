#!/usr/bin/env bash
# Shared helpers for posthog-xe scripts. Sourced, never run directly.
# shellcheck shell=bash

PXE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPSTREAM_DIR="$PXE_ROOT/.upstream"
RUNTIME_DIR="$UPSTREAM_DIR/runtime"

# shellcheck source=/dev/null
. "$PXE_ROOT/upstream.pin"

log() { printf '%s %s\n' "[posthog-xe]" "$*" >&2; }
die() { log "error: $*"; exit 1; }

# Pick the compose command: COMPOSE_CMD from .env, else docker compose, else docker-compose, else podman compose.
compose_cmd() {
  if [ -n "${COMPOSE_CMD:-}" ]; then
    echo "$COMPOSE_CMD"; return
  fi
  if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
    echo "docker compose"
  elif command -v docker-compose >/dev/null 2>&1; then
    echo "docker-compose"
  elif command -v podman >/dev/null 2>&1 && podman compose version >/dev/null 2>&1; then
    echo "podman compose"
  else
    die "no compose command found (need docker compose, docker-compose or podman compose)"
  fi
}

load_env() {
  if [ -f "$PXE_ROOT/.env" ]; then
    set -a
    # shellcheck source=/dev/null
    . "$PXE_ROOT/.env"
    set +a
  fi
}

# Run compose inside the runtime directory, the way upstream bin/deploy-hobby lays it out.
dc() {
  local cmd
  cmd="$(compose_cmd)" || exit 1
  [ -d "$RUNTIME_DIR" ] || die "runtime not prepared; run scripts/fetch-upstream.sh first"
  # shellcheck disable=SC2086
  ( cd "$RUNTIME_DIR" && $cmd -f docker-compose.yml "$@" )
}
