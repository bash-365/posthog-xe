<!-- kit: governance v0.1.1 · seeded from bamr87/bamr87 templates/governance/. Owned by this repo after seeding;
     change it ONLY through an amendment record in docs/amendments/ (see § 8). Validate: python3 <hub>/tools/governance_lint.py check . -->
# posthog-xe — Constitution

> The rules every change to this repo must satisfy, whoever makes it — a human or an AI agent.
> Agents read this before [AGENTS.md](../AGENTS.md) conventions, the [PRD](../PRD.md), or the
> [feature catalog](../features/features.yml). Ratified by merged PR; amended only per § 8.

## 1. Mission

This repo's direction is to hold the deployable parts of the fleet's self-hosted PostHog on the local XE node, as shared fleet infrastructure for the fleet's public web surfaces.

1. Keep browser analytics, session replay and browser error data for the fleet's public web surfaces on Amr's own hardware.
2. Make the stack reproducible: pinned upstream, env templates only, and every change reviewed as a PR.
3. Make the stack recoverable and removable: tested backups, monitoring, and a rollback runbook that leaves the rest of XE untouched.

The README and AGENTS.md one-liners match this direction and link here.

_Source: this section; [PRD.md](../PRD.md) § 1; hub epic [bamr87/bamr87#1368](https://github.com/bamr87/bamr87/issues/1368) and proposed hub ADR 0032._

## 2. Invariants (non-negotiable)

- **No secrets in git.** Only `.env.example` with `CHANGE_ME` placeholders is tracked. `.env` and every other env file are git-ignored. Secrets are never printed or logged.
- **Upstream stays upstream.** The PostHog compose files are fetched at the commit in `upstream.pin`, never hand-edited. Local changes live in separate, documented files.
- **Nothing runs on XE without approval.** Any deploy, upgrade, restore or rollback on XE needs Amr's explicit approval first (hub constitution § 10.5).
- **Scope is browser data from public web surfaces.** No LLM tracing / AI observability and no feature flags for bot behavior. Agent and CI telemetry stays in Phoenix and ELK.
- **No sensitive data.** No API keys, tokens, GitHub PATs, prompts, LLM traces, AI chats or SQL queries are ever sent to PostHog.
- **Changes go through branches and PRs.** Agents never merge, force-push, or change settings.

## 3. Authority and precedence

When two documents disagree, the higher one wins and the lower one is fixed in the same PR:

1. This constitution (and its ratified amendments in [docs/amendments/](amendments/))
2. [AGENTS.md](../AGENTS.md) — how to work here (commands, conventions, Definition of Done)
3. The PRD — what the product must do (requirement ids `FRn` / `NFRn`)
4. [features/features.yml](../features/features.yml) — what it does today (stable feature ids)
5. ADRs in [docs/adr/](adr/) and specs — why and how a specific change was made
6. Code, tests, generated files

The hub constitution ([bamr87/bamr87 docs/constitution.md](https://github.com/bamr87/bamr87/blob/main/docs/constitution.md)) governs fleet-wide rules such as § 10.5 and § 22.

## 4. Roles: humans and AI agents

| Actor | May | May not |
| --- | --- | --- |
| Maintainer (Amr) | Ratify amendments and releases by merging PRs; approve any deploy on XE; change settings and secrets | — |
| AI agent | Read this file first; open PRs on a branch with Conventional Commit titles; update the feature catalog, PRD block and docs in the same PR as the change; propose amendments | Merge its own PRs; push to the default branch; force-push; deploy on XE without approval; change repo settings; print or commit secrets; invent features or requirements (unknown = **TBD**) |

## 5. How the artifacts relate

| Artifact | Answers | Owned by | Rule |
| --- | --- | --- | --- |
| `docs/constitution.md` | What must always hold | Maintainer | Changes only by amendment (§ 8) |
| `docs/amendments/NNNN-*.md` | How and why the rules changed | Proposer → maintainer | Append-only; ratified by merged PR |
| `AGENTS.md` / `CLAUDE.md` | How to work here | Repo | Must link this file; `CLAUDE.md` imports `@AGENTS.md` |
| PRD | What the product must do | Maintainer | Requirements carry stable ids (`FRn`, `NFRn`) |
| `features/features.yml` | What the product does, where, proven how | Repo | Every user-facing feature has an id, `status`, location and `prd:` refs |
| PRD "Feature catalog" block | PRD → feature trace | Generated | `governance_lint.py prd-sync`; never hand-edit |
| `CHANGELOG.md` | What shipped | release-please | Generated from Conventional Commits; never hand-edit |

## 6. Change process

| Change | Required in the same PR |
| --- | --- |
| Typo, docs fix, refactor with no user-visible effect | Conventional Commit title |
| New or changed user-facing feature | Entry in `features/features.yml`, regenerated PRD block |
| Upstream pin change | `upstream.pin` edit, `scripts/validate.sh` output in the PR |
| Change to this constitution | Amendment record in `docs/amendments/` (§ 8) |

## 7. Quality gates

Every PR passes `scripts/validate.sh`: shellcheck on all scripts, no tracked env files, and `compose config` on the pinned upstream hobby stack. CI (`.github/workflows/ci.yml`) runs the same script on push to `main` and on pull requests.

## 8. Amendments

This constitution changes only through a numbered record in [docs/amendments/](amendments/) (`NNNN-kebab-slug.md`, copied from [0000-template.md](amendments/0000-template.md)):

1. **Propose** — open a PR that adds the record (`Status: proposed`) *and* the edit to this file it describes.
2. **Review** — the maintainer reviews; an agent never approves or merges its own amendment.
3. **Ratify** — merging the PR ratifies it.
4. **Supersede** — a later amendment may replace an earlier one; mark the old record `superseded by NNNN`.

[0001](amendments/0001-ratify-constitution.md) ratifies this document.
