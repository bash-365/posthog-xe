<!-- kit: sdlc v0.2.1 · AGENTS.md is the CANONICAL agent instructions file (decision D4, UPS-AGENT-07/08).
     CLAUDE.md is a pointer to this file and carries no rules of its own. -->

# posthog-xe

> The deployable parts of the fleet's self-hosted PostHog on the local XE node, shared fleet infrastructure for the fleet's public web surfaces ([constitution](docs/constitution.md) § 1).

## What this repo is

The Compose stack, env templates, backup scripts, monitoring notes and rollback runbook for self-hosted PostHog on XE. It is mounted in the bamr87/bamr87 hub as `projects/posthog-xe`. Planning and tracking live in hub epic [bamr87/bamr87#1368](https://github.com/bamr87/bamr87/issues/1368). Nothing is deployed yet.

A change is done when `scripts/validate.sh` passes, the README and docs say what changed, and any feature change is reflected in `features/features.yml` and the generated PRD block.

## Stack & commands

Bash, Docker Compose (or Podman compose), the upstream PostHog hobby stack pinned in `upstream.pin`.

```bash
scripts/init-env.sh          # create .env from .env.example and fill CHANGE_ME placeholders (never prints values)
scripts/fetch-upstream.sh    # fetch the pinned upstream commit and lay out .upstream/runtime/
scripts/validate.sh          # shellcheck + no tracked env files + compose config (the CI gate)
scripts/stack.sh config      # compose config on the prepared runtime
scripts/check-health.sh      # read-only health and disk snapshot
scripts/backup-postgres.sh   # pg_dumpall of the db service, gzip + sha256
scripts/backup-clickhouse.sh # tar of the ClickHouse data volume while paused, gzip + sha256
```

## Layout

| Path | What lives there |
| --- | --- |
| `upstream.pin` | Upstream PostHog repository and commit |
| `compose/` | Files the upstream installer writes into `compose/` |
| `scripts/` | Fetch, env, stack, backup, health and validate scripts |
| `docs/` | Constitution, amendments, monitoring notes, rollback runbook |
| `features/` | Feature catalog (`features/v1`) |
| `.upstream/`, `.env`, `backups/` | Local only; git-ignored |

## Conventions

- **Backlog of record:** GitHub Issues here, cross-linked to hub epic #1368 and its sub-issues.
- **Commits:** Conventional Commits. **Branches:** `<type>/…` off `main`; open a PR, never push to `main`.
- **Releases:** release-please writes `CHANGELOG.md`. Never edit it by hand.
- **Upstream:** change the stack by changing `upstream.pin` and re-running `scripts/validate.sh`; never hand-edit upstream compose files.
- **Secrets:** only `.env.example` is tracked. Never print, log or commit secret values.
- **Markdown** is one paragraph per line.

## Fleet context

Member of the bamr87 fleet, owned by the `bash-365` organization and mounted in the [bamr87/bamr87 hub](https://github.com/bamr87/bamr87) as a git submodule. Commit and push changes **here** first; the hub only records the pointer afterwards.

## Standard deviations

none (`.github/sdlc.yml` declares `deviations: []`)

## Governance

Read [docs/constitution.md](docs/constitution.md) before changing anything: it wins over this file when they disagree. It changes only through a numbered record in [docs/amendments/](docs/amendments/), ratified by the maintainer merging the PR. Features have stable ids in [features/features.yml](features/features.yml); the PRD "Feature catalog" block is generated from it. Never hand-edit that block or `CHANGELOG.md`.

**Never:** deploy, upgrade, restore or roll back on XE without Amr's explicit approval; merge; force-push; change settings.
