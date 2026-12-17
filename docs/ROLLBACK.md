# Rollback runbook

> How to undo the PostHog adoption safely: disable analytics on consumer surfaces and/or remove the stack from XE, without breaking the apps or other XE services.

Hub task [bamr87/bamr87#1375](https://github.com/bamr87/bamr87/issues/1375) tracks this work. **Every real rollback on XE needs Amr's approval first**, and the steps are dry-run or reviewed by Amr before then.

## Trigger conditions

- Resource contention on XE with the local AI or observability workloads.
- The stack cannot run on XE's platform (SteamOS with rootless Podman versus the Ubuntu amd64-only installer).
- A security concern, such as data crossing the boundaries in hub #1373.
- Repeated failures that backups and upgrades do not fix.

## 1. App rollback (consumer surfaces)

1. Disable analytics with the consumer's config flag, or revert the posthog-js PR in that consumer repo.
2. Confirm the consumer builds and runs exactly as before, including demo modes such as Gitorio's `?demo=1`.
3. Repeat for each consumer surface that opted in.

## 2. Server rollback (XE)

1. Take a final backup: `scripts/backup-postgres.sh` and `scripts/backup-clickhouse.sh`. Verify the checksums.
2. Record the running version (`POSTHOG_APP_TAG` in `.env`, and `upstream.pin`). Do not print secrets.
3. Stop and remove the stack's containers and networks: `scripts/stack.sh down`. Volumes are kept.
4. After Amr confirms, remove the stack's volumes only (Postgres, ClickHouse, Redis, Redpanda, ZooKeeper, SeaweedFS, Caddy, etcd), never volumes that belong to Ollama, Qdrant, Phoenix, ELK or Prometheus. List volumes first and match names by the compose project prefix.
5. Remove the runtime directory `.upstream/` and local `.env` only after the backup is stored elsewhere.
6. Confirm the other XE services are healthy.

## 3. Data handling

Decide and record whether the final backup is kept for a set period or deleted.

## 4. After rollback

Record what was removed, the backup location, and the date, in hub #1375.
