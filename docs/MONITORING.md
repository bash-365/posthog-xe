# Monitoring notes

> What to watch on the self-hosted PostHog stack on XE, and how. Read-only; nothing here changes XE.

Self-hosting is officially unsupported, so the owner detects and fixes failures. Hub task [bamr87/bamr87#1374](https://github.com/bamr87/bamr87/issues/1374) tracks this work.

## What to watch

| Signal | Why | How |
| --- | --- | --- |
| Container state and health | About 54 containers; one crash-looping service can stop ingestion | `scripts/check-health.sh`, or `scripts/stack.sh ps` |
| Memory | The stack needs 8 GB or more and competes with Ollama, Qdrant, Phoenix, ELK and Prometheus | `docker stats` / `podman stats`, or the existing Prometheus/Grafana on XE |
| Disk | More than 30 GB minimum; ClickHouse grows with events and session recordings | `scripts/check-health.sh` (free-disk threshold `DISK_MIN_PCT`, default 15%) |
| Backup freshness | A backup that silently stopped is discovered only at restore time | Check the newest file and its `.sha256` in `BACKUP_DIR` |
| Ingestion | Events stop arriving when capture or Kafka fails | Send a test page view and confirm it appears in the project |

## Rules

- Prefer the existing Prometheus/Grafana on XE. Do not expose new unauthenticated listeners.
- Keep monitoring local-only, like the existing Phoenix/ELK/Prometheus planes.
- Never log secret values.

## Backups

- `scripts/backup-postgres.sh` runs `pg_dumpall` in the `db` service and writes `postgres-<UTC>.sql.gz` plus a checksum.
- `scripts/backup-clickhouse.sh` pauses the ClickHouse container, archives the `clickhouse-data` volume and unpauses it, writing `clickhouse-<UTC>.tar.gz` plus a checksum.
- Store backups on a separate disk or host, define retention, and take a backup before every upgrade.
- Test a restore at least once into a scratch instance and record the result. Restores on XE need Amr's approval.
- Scheduling backups is an operator decision on XE (a systemd timer or cron there), not a GitHub Actions schedule; this repo has no scheduled workflows.

The backup scripts have not yet been run against a live stack.
