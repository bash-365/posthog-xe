# posthog-xe

> The deployable parts of the fleet's self-hosted PostHog on the local XE node: Compose stack, env templates, backups, monitoring and rollback, for the fleet's public web surfaces ([constitution](docs/constitution.md) § 1).

This repo is shared fleet infrastructure. It is mounted in the [bamr87/bamr87](https://github.com/bamr87/bamr87) hub as the submodule `projects/posthog-xe`. The plan, the ADR and the tracking issues stay in the hub: epic [bamr87/bamr87#1368](https://github.com/bamr87/bamr87/issues/1368) and its sub-issues #1369–#1375. Gitorio's browser UI is one consumer among the fleet's public web surfaces.

**Status: seeded, not deployed.** Nothing has been installed or run on XE. Any deploy on XE needs Amr's explicit approval first.

## XE platform risk

Fleet notes describe XE (hostname `steamdeck`) as **SteamOS with rootless Podman**. PostHog's hobby installer (`bin/deploy-hobby`) supports **Ubuntu amd64 only** ("This installer only supports Ubuntu.", and its Docker apt line is pinned to `arch=amd64`). Whether the hobby compose stack runs on XE as it is today is unverified. Hub task [#1369](https://github.com/bamr87/bamr87/issues/1369) records XE's OS, architecture and container runtime and chooses a supported path, such as an Ubuntu amd64 VM on XE. Kubernetes is not an option: PostHog no longer supports new Kubernetes deployments.

## What you need to know about self-hosting

- Self-hosted deployments are **officially unsupported**, and PostHog does not help recover data after loss, so backups matter.
- The hobby edition allows **one organization and one project**, so every public surface shares one project, separated only by properties such as host. There is no RBAC.
- Resources: 4 vCPU, 16 GB RAM and more than 30 GB disk; about 54 containers.
- **Out of scope:** LLM tracing / AI observability and feature flags for bot behavior. Agent and CI telemetry stays in Phoenix and ELK.

## Layout

| Path | What it is |
| --- | --- |
| `upstream.pin` | The upstream PostHog commit the stack is built against |
| `scripts/fetch-upstream.sh` | Fetches that commit and lays out `.upstream/runtime/` the way `bin/deploy-hobby` does (git-ignored) |
| `compose/` | The `start`, `wait` and `temporal-django-worker` files the installer writes, mounted into the web container |
| `.env.example` | Env template with `CHANGE_ME` placeholders; no secrets |
| `scripts/init-env.sh` | Creates `.env` and fills the placeholders with random values, without printing them |
| `scripts/stack.sh` | Wrapper: `config`, `pull`, `up`, `ps`, `logs`, `down` |
| `scripts/backup-postgres.sh`, `scripts/backup-clickhouse.sh` | Backups with sha256 checksums |
| `scripts/check-health.sh` | Read-only health and disk snapshot |
| `scripts/validate.sh` | The local gate, also run by CI |
| `docs/MONITORING.md` | Monitoring notes |
| `docs/ROLLBACK.md` | Rollback runbook |

The upstream compose files are not vendored: they bind-mount files from the PostHog source tree, so the pinned checkout is fetched instead.

## Quick start (planning only until approved)

```bash
scripts/init-env.sh          # creates .env; edit DOMAIN
scripts/fetch-upstream.sh    # pinned upstream checkout and runtime layout
scripts/validate.sh          # shellcheck, secret check, compose config
scripts/stack.sh up          # ONLY after Amr approves a deploy on XE
```

The upstream installer also downloads a GeoIP database into `share/`, which the feature-flags service needs. Record that step when the install is done for real (hub #1370).

## Governance

Read [docs/constitution.md](docs/constitution.md) first, then [AGENTS.md](AGENTS.md). Requirements are in [PRD.md](PRD.md); capabilities are in [features/features.yml](features/features.yml). `CHANGELOG.md` is written by release-please; never edit it by hand.
