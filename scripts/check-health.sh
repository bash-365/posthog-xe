#!/usr/bin/env bash
# Read-only health snapshot: container states, unhealthy containers, volume disk use and free disk.
# Exit 1 if any container is exited or unhealthy, or free disk is under DISK_MIN_PCT (default 15).
set -euo pipefail
# shellcheck source=scripts/lib.sh
. "$(dirname "$0")/lib.sh"
load_env

DISK_MIN_PCT="${DISK_MIN_PCT:-15}"
rc=0
engine="docker"; command -v docker >/dev/null 2>&1 || engine="podman"

log "containers"
dc ps --format 'table {{.Service}}\t{{.State}}\t{{.Health}}' || rc=1
bad="$(dc ps -a --format '{{.Service}} {{.State}} {{.Health}}' | awk '$2 != "running" || $3 == "unhealthy" {print}' || true)"
if [ -n "$bad" ]; then log "containers not running or unhealthy:"; printf '%s\n' "$bad" >&2; rc=1; fi

log "volumes"
"$engine" system df -v 2>/dev/null | awk '/VOLUME NAME/ {p=1} p && /^$/ {exit} p' || true

used_pct="$(df -P "$PXE_ROOT" | awk 'NR==2 {gsub("%","",$5); print $5}')"
free_pct=$((100 - used_pct))
log "free disk: ${free_pct}% (minimum ${DISK_MIN_PCT}%)"
if [ "$free_pct" -lt "$DISK_MIN_PCT" ]; then log "disk space below threshold"; rc=1; fi
exit "$rc"
