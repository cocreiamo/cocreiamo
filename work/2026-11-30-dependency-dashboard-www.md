---
id: "2026-11-30-dependency-dashboard-www"
scope: www
title: "Dependency Dashboard"
type: discussion
state: dropped
owner: platform
author: coordinator-export (sonnet) from cocreiamo-www
created: "2026-11-30"
closed: null
origin: GitHub issue cocreiamo/cocreiamo-www#7
labels: []
---

# Dependency Dashboard

A bot-maintained list of dependency updates; the text below is its last content.

## Issue body (2026-11-30, agent)

This issue lists Renovate updates and detected dependencies. Read the [Dependency Dashboard](https://docs.renovatebot.com/key-concepts/dashboard/) docs to learn more.

## PR Edited (Blocked)

The following updates have been manually edited so Renovate will no longer make changes. To discard all commits and start over, click on a checkbox below.

- [ ] <!-- rebase-branch=renovate/faro-web-sdk-monorepo -->chore(deps): update faro-web-sdk monorepo to v2.16.0 (`@grafana/faro-web-sdk`, `@grafana/faro-web-tracing`)

## Open

The following updates have all been created. To force a retry/rebase of any, click on a checkbox below.

- [ ] <!-- rebase-branch=renovate/uv-0.x -->chore(deps): update dependency uv to v0.13.12
- [ ] <!-- rebase-branch=renovate/typos-1.x -->chore(deps): update dependency typos to v1.53.0
- [ ] <!-- rebase-branch=renovate/major-tailwindcss-monorepo -->chore(deps): update dependency tailwindcss to v4
- [ ] <!-- rebase-branch=renovate/node-26.x -->chore(deps): update node.js to v26.14.0
- [ ] <!-- rebase-all-open-prs -->**Click on this checkbox to rebase all open PRs at once**

## Detected Dependencies

<details><summary>github-actions (1)</summary>
<blockquote>

<details><summary>.github/workflows/ci.yml (2)</summary>

- `cocreiamo/.github main@2c51b0ec40068c5f38df4546ac6b6067d063a63e`
- `cocreiamo/.github main@2c51b0ec40068c5f38df4546ac6b6067d063a63e`

</details>

</blockquote>
</details>

<details><summary>mise (1)</summary>
<blockquote>

<details><summary>mise.toml (6)</summary>

- `node 26.13.1` → [Updates: `26.14.0`]
- `python 3.15.2`
- `uv 0.13.10` → [Updates: `0.13.12`]
- `pipx:reuse 6.3.0`
- `gitleaks 8.30.1`
- `typos 1.52.2` → [Updates: `1.53.0`]

</details>

</blockquote>
</details>

<details><summary>nodenv (1)</summary>
<blockquote>

<details><summary>.node-version (1)</summary>

- `node 22` → [Updates: `26`]

</details>

</blockquote>
</details>

<details><summary>npm (1)</summary>
<blockquote>

<details><summary>package.json (5)</summary>

- `@11ty/eleventy ^3.1.2`
- `@grafana/faro-web-sdk 2.13.0` → [Updates: `2.16.0`]
- `@grafana/faro-web-tracing 2.13.0` → [Updates: `2.16.0`]
- `esbuild ^0.28.0`
- `tailwindcss ^3.4.19` → [Updates: `^4.0.0`]

</details>

</blockquote>
</details>
- 2026-12-04T12:00Z dropped by copilot / parent-session (opus): same
- 2026-12-04T06:30Z dropped by copilot / parent-session (opus) in the backlog triage: same: the dashboard is off
