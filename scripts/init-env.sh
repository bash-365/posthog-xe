#!/usr/bin/env bash
# Create .env from .env.example if missing, then replace every CHANGE_ME with a fresh random
# value. Existing non-placeholder values are never changed. Values are never printed.
set -euo pipefail
# shellcheck source=scripts/lib.sh
. "$(dirname "$0")/lib.sh"

command -v openssl >/dev/null 2>&1 || die "openssl is required"
ENV_FILE="$PXE_ROOT/.env"
if [ ! -f "$ENV_FILE" ]; then
  cp "$PXE_ROOT/.env.example" "$ENV_FILE"
  log "created .env from .env.example"
fi
chmod 600 "$ENV_FILE"

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
changed=0
while IFS= read -r line || [ -n "$line" ]; do
  key="${line%%=*}"
  val="${line#*=}"
  if [ "$val" = "CHANGE_ME" ]; then
    case "$key" in
      POSTHOG_SECRET) new="$(head -c 28 /dev/urandom | sha224sum -b | head -c 56)" ;;
      CDP_SEALED_STATE_KEYS) new="$(openssl rand -base64 24)" ;;
      ENCRYPTION_SALT_KEYS) new="$(openssl rand -hex 16)" ;;
      *) new="$(openssl rand -hex 32)" ;;
    esac
    printf '%s=%s\n' "$key" "$new" >> "$tmp"
    changed=$((changed + 1))
  else
    printf '%s\n' "$line" >> "$tmp"
  fi
done < "$ENV_FILE"
cat "$tmp" > "$ENV_FILE"
chmod 600 "$ENV_FILE"
log "filled $changed placeholder secret(s); values not shown. Review DOMAIN before starting."
if [ -d "$RUNTIME_DIR" ]; then cp "$ENV_FILE" "$RUNTIME_DIR/.env"; chmod 600 "$RUNTIME_DIR/.env"; fi
