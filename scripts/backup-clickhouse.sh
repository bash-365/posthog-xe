#!/usr/bin/env bash
# Backup of the ClickHouse data volume (clickhouse-data) as a tar archive.
# ClickHouse is paused (docker/podman pause) for the copy so the files are consistent,
# then unpaused. Writes $BACKUP_DIR/clickhouse-<UTC timestamp>.tar.gz and a sha256 checksum.
# Set CLICKHOUSE_BACKUP_ONLINE=1 to skip the pause (faster, but the copy may be inconsistent).
set -euo pipefail
# shellcheck source=scripts/lib.sh
. "$(dirname "$0")/lib.sh"
load_env

BACKUP_DIR="${BACKUP_DIR:-$PXE_ROOT/backups}"
mkdir -p "$BACKUP_DIR"
stamp="$(date -u +%Y%m%dT%H%M%SZ)"
out="$BACKUP_DIR/clickhouse-$stamp.tar.gz"
tmp="$out.partial"

cid="$(dc ps -q clickhouse)"
[ -n "$cid" ] || die "clickhouse container not found; is the stack running?"

engine="docker"; command -v docker >/dev/null 2>&1 || engine="podman"
project="$(dc config 2>/dev/null | awk '/^name:/ {print $2; exit}')"
vol="${project:-runtime}_clickhouse-data"
"$engine" volume inspect "$vol" >/dev/null 2>&1 || die "volume $vol not found; set it by checking '$engine volume ls'"
image="$("$engine" inspect --format '{{.Image}}' "$cid")"

paused=0
unpause() { if [ "$paused" = 1 ]; then "$engine" unpause "$cid" >/dev/null || true; fi; }
trap unpause EXIT
if [ "${CLICKHOUSE_BACKUP_ONLINE:-0}" != 1 ]; then
  "$engine" pause "$cid" >/dev/null
  paused=1
fi
"$engine" run --rm -v "$vol":/data:ro -v "$(cd "$BACKUP_DIR" && pwd)":/backup "$image" \
  tar -C /data -czf "/backup/$(basename "$tmp")" .
unpause; paused=0
gzip -t "$tmp" || die "backup is not a valid gzip file"
mv "$tmp" "$out"
( cd "$BACKUP_DIR" && sha256sum "$(basename "$out")" > "$(basename "$out").sha256" )
log "clickhouse backup written: $out ($(du -h "$out" | cut -f1))"
