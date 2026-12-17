#!/usr/bin/env bash
# Logical backup of every PostgreSQL database in the hobby stack (service "db").
# Writes a gzip-compressed pg_dumpall to $BACKUP_DIR/postgres-<UTC timestamp>.sql.gz
# and a sha256 checksum beside it. Read-only against the database.
set -euo pipefail
# shellcheck source=scripts/lib.sh
. "$(dirname "$0")/lib.sh"
load_env

BACKUP_DIR="${BACKUP_DIR:-$PXE_ROOT/backups}"
mkdir -p "$BACKUP_DIR"
stamp="$(date -u +%Y%m%dT%H%M%SZ)"
out="$BACKUP_DIR/postgres-$stamp.sql.gz"
tmp="$out.partial"

dc exec -T db pg_dumpall -U posthog | gzip -c > "$tmp"
gzip -t "$tmp" || die "backup is not a valid gzip file"
mv "$tmp" "$out"
( cd "$BACKUP_DIR" && sha256sum "$(basename "$out")" > "$(basename "$out").sha256" )
log "postgres backup written: $out ($(du -h "$out" | cut -f1))"
