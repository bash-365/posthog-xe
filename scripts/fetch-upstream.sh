#!/usr/bin/env bash
# Fetch the pinned upstream PostHog checkout and lay out the hobby runtime exactly as
# upstream bin/deploy-hobby does: docker-compose.hobby.yml becomes docker-compose.yml,
# next to docker-compose.base.yml and .env.services, with the posthog/ checkout beside them
# (the compose files bind-mount ./posthog/...). Nothing here starts a container.
set -euo pipefail
# shellcheck source=scripts/lib.sh
. "$(dirname "$0")/lib.sh"

command -v git >/dev/null 2>&1 || die "git is required"
mkdir -p "$UPSTREAM_DIR"
SRC="$UPSTREAM_DIR/posthog-src"
if [ ! -d "$SRC/.git" ]; then
  log "cloning $POSTHOG_UPSTREAM_REPO (partial clone)"
  git clone -q --filter=blob:none --no-checkout "$POSTHOG_UPSTREAM_REPO" "$SRC"
  git -C "$SRC" checkout -q "$POSTHOG_UPSTREAM_SHA"
fi
if [ "$(git -C "$SRC" rev-parse HEAD 2>/dev/null || true)" != "$POSTHOG_UPSTREAM_SHA" ] || [ ! -f "$SRC/docker-compose.hobby.yml" ]; then
  log "checking out pinned commit $POSTHOG_UPSTREAM_SHA"
  git -C "$SRC" fetch -q origin "$POSTHOG_UPSTREAM_SHA" || git -C "$SRC" fetch -q origin
  git -C "$SRC" checkout -q "$POSTHOG_UPSTREAM_SHA"
fi

mkdir -p "$RUNTIME_DIR"
# Same layout as the installer: the checkout lives at runtime/posthog.
rm -rf "${RUNTIME_DIR:?}/posthog"
cp -a "$SRC/." "$RUNTIME_DIR/posthog/"
rm -rf "${RUNTIME_DIR:?}/posthog/.git"
cp "$RUNTIME_DIR/posthog/docker-compose.base.yml" "$RUNTIME_DIR/docker-compose.base.yml"
cp "$RUNTIME_DIR/posthog/docker-compose.hobby.yml" "$RUNTIME_DIR/docker-compose.yml"
cp "$RUNTIME_DIR/posthog/.env.services" "$RUNTIME_DIR/.env.services"
mkdir -p "$RUNTIME_DIR/compose" "$RUNTIME_DIR/share"
cp "$PXE_ROOT/compose/start" "$PXE_ROOT/compose/wait" "$PXE_ROOT/compose/temporal-django-worker" "$RUNTIME_DIR/compose/"
chmod +x "$RUNTIME_DIR/compose/"*
if [ -f "$PXE_ROOT/.env" ]; then
  cp "$PXE_ROOT/.env" "$RUNTIME_DIR/.env"
  chmod 600 "$RUNTIME_DIR/.env"
fi
log "runtime ready at $RUNTIME_DIR (upstream $POSTHOG_UPSTREAM_SHA)"
