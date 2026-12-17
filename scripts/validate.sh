#!/usr/bin/env bash
# The local gate, the same checks CI runs:
#   1. shellcheck on every script
#   2. no tracked .env or secret-looking file
#   3. fetch the pinned upstream and validate the composed hobby stack (compose config)
#   4. governance lint, when the hub checkout is available (HUB=/path/to/bamr87)
set -euo pipefail
# shellcheck source=scripts/lib.sh
. "$(dirname "$0")/lib.sh"
cd "$PXE_ROOT"
rc=0

log "shellcheck"
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck -x scripts/*.sh compose/start compose/temporal-django-worker || rc=1
else
  log "shellcheck not installed; skipped"
fi

log "secret files"
if git rev-parse --git-dir >/dev/null 2>&1; then
  tracked="$(git ls-files | grep -E '(^|/)\.env($|\.)' | grep -vE '(^|/)\.env\.example$' || true)"
  if [ -n "$tracked" ]; then log "tracked env file(s): $tracked"; rc=1; fi
fi
if grep -qE '^[A-Z_]+=CHANGE_ME$' .env.example; then :; else log ".env.example must keep CHANGE_ME placeholders"; rc=1; fi

log "compose config (pinned upstream)"
"$PXE_ROOT/scripts/fetch-upstream.sh"
tmpenv=0
if [ ! -f "$RUNTIME_DIR/.env" ]; then
  # Validation only: placeholder values, never real secrets.
  sed 's/=CHANGE_ME$/=validate-only-placeholder/' .env.example > "$RUNTIME_DIR/.env"
  tmpenv=1
fi
if dc config --quiet; then
  log "compose config OK ($(dc config --services | wc -l | tr -d ' ') services)"
else
  rc=1
fi
[ "$tmpenv" = 1 ] && rm -f "$RUNTIME_DIR/.env"

if [ -n "${HUB:-}" ] && [ -f "$HUB/tools/governance_lint.py" ]; then
  log "governance lint"
  python3 "$HUB/tools/governance_lint.py" check . || rc=1
fi

if [ "$rc" = 0 ]; then log "validate: OK"; else log "validate: FAILED"; fi
exit "$rc"
