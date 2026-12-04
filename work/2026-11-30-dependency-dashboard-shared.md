---
id: "2026-11-30-dependency-dashboard-shared"
scope: shared
title: "Dependency Dashboard"
type: discussion
state: dropped
owner: platform
author: coordinator-export (sonnet) from .github
created: "2026-11-30"
closed: null
origin: GitHub issue cocreiamo/.github#42
labels: []
---

# Dependency Dashboard

A bot-maintained list of dependency updates; the text below is its last content.

## Issue body (2026-11-30, agent)

This issue lists Renovate updates and detected dependencies. Read the [Dependency Dashboard](https://docs.renovatebot.com/key-concepts/dashboard/) docs to learn more.

## Rate-Limited

The following updates are currently rate-limited. To force their creation now, click on a checkbox below.

- [ ] <!-- unlimit-branch=renovate/typos-1.x -->chore(deps): update dependency typos to v1.53.0
- [ ] <!-- unlimit-branch=renovate/jdx-mise-action-5.x -->chore(deps): update jdx/mise-action action to v5.5.0
- [ ] <!-- unlimit-branch=renovate/node-24.x -->chore(deps): update node.js to v24.23.0
- [ ] <!-- create-all-rate-limited-prs -->🔐 **Create all rate-limited PRs at once** 🔐

## PR Edited (Blocked)

The following updates have been manually edited so Renovate will no longer make changes. To discard all commits and start over, click on a checkbox below.

- [ ] <!-- rebase-branch=renovate/python-3.x -->chore(deps): update python to v3.15.2
- [ ] <!-- rebase-branch=renovate/ubuntu-26.x -->chore(deps): update dependency ubuntu to v26
- [ ] <!-- rebase-branch=renovate/node-26.x -->chore(deps): update node.js to v26

## Open

The following updates have all been created. To force a retry/rebase of any, click on a checkbox below.

- [ ] <!-- rebase-branch=renovate/cocreiamo-sites-digest -->chore(deps): update cocreiamo/sites digest to de20cbc
- [ ] <!-- rebase-branch=renovate/uv-0.x -->chore(deps): update dependency uv to v0.13.12
- [ ] <!-- rebase-branch=renovate/actions-setup-node-7.x -->chore(deps): update actions/setup-node action to v7.2.0
- [ ] <!-- rebase-branch=renovate/shfmt-3.x -->chore(deps): update dependency shfmt to v3.15.0
- [ ] <!-- rebase-all-open-prs -->**Click on this checkbox to rebase all open PRs at once**

## Detected Dependencies

<details><summary>github-actions (6)</summary>
<blockquote>

<details><summary>.github/workflows/check.yml (8)</summary>

- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `actions/cache v6.1.0@55cc8345863c7cc4c66a329aec7e433d2d1c52a9`
- `jdx/mise-action v5.4.0@3277a0f272901982804abc53abd93520db809be4` → [Updates: `v5.5.0`]
- `jdx/mise-action v5.4.0@3277a0f272901982804abc53abd93520db809be4` → [Updates: `v5.5.0`]
- `jdx/mise-action v5.4.0@3277a0f272901982804abc53abd93520db809be4` → [Updates: `v5.5.0`]
- `actions/cache v6.1.0@55cc8345863c7cc4c66a329aec7e433d2d1c52a9`
- `actions/cache v6.1.0@55cc8345863c7cc4c66a329aec7e433d2d1c52a9`
- `ubuntu 24.04` → [Updates: `26.04`]

</details>

<details><summary>.github/workflows/codeql.yml (4)</summary>

- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `github/codeql-action v4.39.5@915412ff23e8b7659517e607487dbeae018f2934`
- `github/codeql-action v4.39.5@915412ff23e8b7659517e607487dbeae018f2934`
- `ubuntu 24.04` → [Updates: `26.04`]

</details>

<details><summary>.github/workflows/pull-request.yml (5)</summary>

- `amannn/action-semantic-pull-request v6.1.4@66e72920af32222769c386d81f89656ebcb6d6d5`
- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `actions/dependency-review-action v5.0.1@bbc44d14a204704ccc493733616cd1e93a0321ec`
- `ubuntu 24.04` → [Updates: `26.04`]
- `ubuntu 24.04` → [Updates: `26.04`]

</details>

<details><summary>.github/workflows/reuse.yml (3)</summary>

- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `fsfe/reuse-action v6.0.0@676e2d560c9a403aa252096d99fcab3e1132b0f5`
- `ubuntu 24.04` → [Updates: `26.04`]

</details>

<details><summary>.github/workflows/scorecard.yml (3)</summary>

- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `ossf/scorecard-action v2.6.0@23f22cd43608bae7a1f1fa2603d7314dee9538a5`
- `ubuntu 24.04` → [Updates: `26.04`]

</details>

<details><summary>.github/workflows/site.yml (12)</summary>

- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `actions/setup-node v7.1.0@949feb2413d6458794dcd2491c4babbbce0c15c1` → [Updates: `v7.2.0`]
- `cocreiamo/sites main@d2b38d915324a79293de1c0352732742004d7600` → [Updates: `main`]
- `actions/upload-artifact v7.0.2@cf430e030ddbb5b0abf93d22962f4752f3646cd9`
- `actions/download-artifact v8.0.2@9000827ccba6bdab643e8b6fd33ac0654aef8333`
- `cocreiamo/sites main@d2b38d915324a79293de1c0352732742004d7600` → [Updates: `main`]
- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `cocreiamo/sites main@d2b38d915324a79293de1c0352732742004d7600` → [Updates: `main`]
- `ubuntu 24.04` → [Updates: `26.04`]
- `ubuntu 24.04` → [Updates: `26.04`]
- `ubuntu 24.04` → [Updates: `26.04`]
- `ubuntu 24.04` → [Updates: `26.04`]

</details>

</blockquote>
</details>

<details><summary>mise (1)</summary>
<blockquote>

<details><summary>mise.toml (15)</summary>

- `python 3.13.18` → [Updates: `3.15.2`]
- `uv 0.13.10` → [Updates: `0.13.12`]
- `node 24.22.3` → [Updates: `24.23.0`, `26.14.0`]
- `pipx:reuse 6.3.0`
- `npm:prettier 3.10.1`
- `zizmor 1.33.1`
- `actionlint 1.7.12`
- `taplo 0.10.0`
- `typos 1.52.2` → [Updates: `1.53.0`]
- `ruff 0.17.6`
- `shellcheck 0.11.0`
- `lefthook 2.2.4`
- `jq 1.8.2`
- `shfmt 3.14.1` → [Updates: `3.15.0`]
- `github:joshrotenberg/adrs 0.13.0`

</details>

</blockquote>
</details>

<details><summary>pep621 (1)</summary>
<blockquote>

<details><summary>pyproject.toml (1)</summary>

- `python ==3.13.*` → [Updates: `==3.15.*`]

</details>

</blockquote>
</details>
- 2026-12-04T12:00Z dropped by copilot / parent-session (opus): same
- 2026-12-04T06:30Z dropped by copilot / parent-session (opus) in the backlog triage: same: the dashboard is off
