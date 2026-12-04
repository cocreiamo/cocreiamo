---
id: "2026-11-30-dependency-dashboard-sites"
scope: services/sites
title: "Dependency Dashboard"
type: discussion
state: dropped
owner: platform
author: coordinator-export (sonnet) from sites
created: "2026-11-30"
closed: null
origin: GitHub issue cocreiamo/sites#10
labels: []
---

# Dependency Dashboard

A bot-maintained list of dependency updates; the text below is its last content.

## Issue body (2026-11-30, agent)

This issue lists Renovate updates and detected dependencies. Read the [Dependency Dashboard](https://docs.renovatebot.com/key-concepts/dashboard/) docs to learn more.

## Rate-Limited

The following updates are currently rate-limited. To force their creation now, click on a checkbox below.

- [ ] <!-- unlimit-branch=renovate/cloudflare-workers-types-5.x-lockfile -->chore(deps): update dependency @cloudflare/workers-types to v5.20261201.1
- [ ] <!-- unlimit-branch=renovate/typos-1.x -->chore(deps): update dependency typos to v1.53.0
- [ ] <!-- unlimit-branch=renovate/wrangler-4.x-lockfile -->chore(deps): update dependency wrangler to v4.170.0
- [ ] <!-- unlimit-branch=renovate/node-26.x -->chore(deps): update node.js to v26.14.0
- [ ] <!-- create-all-rate-limited-prs -->🔐 **Create all rate-limited PRs at once** 🔐

## PR Edited (Blocked)

The following updates have been manually edited so Renovate will no longer make changes. To discard all commits and start over, click on a checkbox below.

- [ ] <!-- rebase-branch=renovate/ubuntu-26.x -->chore(deps): update dependency ubuntu to v26

## Open

The following updates have all been created. To force a retry/rebase of any, click on a checkbox below.

- [ ] <!-- rebase-branch=renovate/cloudflare-vitest-plugin-1.x-lockfile -->chore(deps): update dependency @cloudflare/vitest-plugin to v1.10.2
- [ ] <!-- rebase-branch=renovate/uv-0.x -->chore(deps): update dependency uv to v0.13.12
- [ ] <!-- rebase-branch=renovate/actions-setup-node-7.x -->chore(deps): update actions/setup-node action to v7.2.0
- [ ] <!-- rebase-branch=renovate/aws-sdk-js-v3-monorepo -->chore(deps): update dependency @aws-sdk/client-s3 to v3.1184.0
- [ ] <!-- rebase-all-open-prs -->**Click on this checkbox to rebase all open PRs at once**

## Detected Dependencies

<details><summary>github-actions (4)</summary>
<blockquote>

<details><summary>.github/workflows/deploy.yml (3)</summary>

- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `actions/setup-node v7.1.0@949feb2413d6458794dcd2491c4babbbce0c15c1` → [Updates: `v7.2.0`]
- `ubuntu 24.04` → [Updates: `26.04`]

</details>

<details><summary>action.yml (1)</summary>

- `actions/setup-node v7.1.0@949feb2413d6458794dcd2491c4babbbce0c15c1` → [Updates: `v7.2.0`]

</details>

<details><summary>check/action.yml (1)</summary>

- `actions/setup-node v7.1.0@949feb2413d6458794dcd2491c4babbbce0c15c1` → [Updates: `v7.2.0`]

</details>

<details><summary>rollback/action.yml (1)</summary>

- `actions/setup-node v7.1.0@949feb2413d6458794dcd2491c4babbbce0c15c1` → [Updates: `v7.2.0`]

</details>

</blockquote>
</details>

<details><summary>mise (1)</summary>
<blockquote>

<details><summary>mise.toml (12)</summary>

- `node 26.13.1` → [Updates: `26.14.0`]
- `python 3.15.2`
- `uv 0.13.10` → [Updates: `0.13.12`]
- `pipx:reuse 6.3.0`
- `github:joshrotenberg/adrs 0.13.0`
- `gitleaks 8.30.1`
- `zizmor 1.33.1`
- `actionlint 1.7.12`
- `ruff 0.17.6`
- `taplo 0.10.0`
- `typos 1.52.2` → [Updates: `1.53.0`]
- `committed 1.1.12`

</details>

</blockquote>
</details>

<details><summary>nodenv (1)</summary>
<blockquote>

<details><summary>.node-version (1)</summary>

- `node 26.13.1` → [Updates: `26.14.0`]

</details>

</blockquote>
</details>

<details><summary>npm (1)</summary>
<blockquote>

<details><summary>package.json (10)</summary>

- `@aws-sdk/client-s3 ^3.700.0` → [Updates: `lock file @ 3.1184.0`]
- `htmlparser2 ^12.0.0`
- `mime ^4.1.2`
- `@cloudflare/vitest-plugin ^1.10.1` → [Updates: `lock file @ 1.10.2`]
- `@cloudflare/workers-types ^5.20261129.1` → [Updates: `lock file @ 5.20261201.1`]
- `@types/node ^26.6.11`
- `prettier ^3.10.1`
- `typescript ^7.0.2`
- `vitest ^5.1.2`
- `wrangler ^4.0.0` → [Updates: `lock file @ 4.170.0`]

</details>

</blockquote>
</details>
- 2026-12-04T12:00Z dropped by copilot / parent-session (opus): same
- 2026-12-04T06:30Z dropped by copilot / parent-session (opus) in the backlog triage: same: the dashboard is off
