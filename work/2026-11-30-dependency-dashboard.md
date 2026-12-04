---
id: "2026-11-30-dependency-dashboard"
scope: infrastructure
title: "Dependency Dashboard"
type: discussion
state: dropped
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-30"
closed: null
origin: GitHub issue cocreiamo/infrastructure#116
labels: []
---

# Dependency Dashboard

A bot-maintained list of dependency updates; the text below is its last content.

## Issue body (2026-11-30, agent)

This issue lists Renovate updates and detected dependencies. Read the [Dependency Dashboard](https://docs.renovatebot.com/key-concepts/dashboard/) docs to learn more.

## Repository Problems

Renovate tried to run on this repository, but found these problems.

- ⚠️ WARN: Error updating branch: update failure
- ⚠️ WARN: Package lookup failures

## Rate-Limited

The following updates are currently rate-limited. To force their creation now, click on a checkbox below.

- [ ] <!-- unlimit-branch=renovate/ghcr.io-renovatebot-renovate-45.x -->chore(deps): update ghcr.io/renovatebot/renovate docker tag to v45.12.1
- [ ] <!-- unlimit-branch=renovate/jdx-mise-action-5.x -->chore(deps): update jdx/mise-action action to v5.5.0
- [ ] <!-- unlimit-branch=renovate/node-26.x -->chore(deps): update node.js to v26.14.0
- [ ] <!-- create-all-rate-limited-prs -->🔐 **Create all rate-limited PRs at once** 🔐

## Errored

The following updates encountered an error and will be retried. To force a retry now, click on a checkbox below.

- [ ] <!-- retry-branch=renovate/pin-dependencies -->chore(deps): pin ghcr.io/renovatebot/renovate docker tag to 5fc81aa

---

> [!WARNING]
> Renovate failed to look up the following dependencies: `Failed to look up github-releases package aquasecurity/trivy: no-result`.
>
> Files affected: `mise.toml`

---

## Open

The following updates have all been created. To force a retry/rebase of any, click on a checkbox below.

- [ ] <!-- rebase-branch=renovate/aws-actions-configure-aws-credentials-6.x -->chore(deps): update aws-actions/configure-aws-credentials action to v6.3.2
- [ ] <!-- rebase-branch=renovate/uv-0.x -->chore(deps): update dependency uv to v0.13.12
- [ ] <!-- rebase-branch=renovate/jdx-mise-2026.x -->chore(deps): update dependency jdx/mise to v2026.12.1
- [ ] <!-- rebase-branch=renovate/typos-1.x -->chore(deps): update dependency typos to v1.53.0
- [ ] <!-- rebase-all-open-prs -->**Click on this checkbox to rebase all open PRs at once**

## Detected Dependencies

<details><summary>devcontainer (1)</summary>
<blockquote>

<details><summary>.devcontainer/devcontainer.json (2)</summary>

- `mcr.microsoft.com/devcontainers/base debian-13@sha256:2e826a6ae92e5744cc0a471a03b4411e64f6b7cc6af3adaecddad697f0018f10`
- `ghcr.io/devcontainers-extra/features/mise sha256:5c389ab1e3c8e44e5e0ff119f6868d54dbb781bc860bd8587dc66209cb8c4a8c`

</details>

</blockquote>
</details>

<details><summary>github-actions (7)</summary>
<blockquote>

<details><summary>.github/workflows/apply.yml (15)</summary>

- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `jdx/mise-action v5.4.0@3277a0f272901982804abc53abd93520db809be4` → [Updates: `v5.5.0`]
- `google-github-actions/auth v3@7c6bc770dae815cd3e89ee6cdf493a5fab2cc093`
- `aws-actions/configure-aws-credentials v6.3.1@45666896f5d8e0f10ae255413f3a4cdd03bdc8f5` → [Updates: `v6.3.2`]
- `actions/upload-artifact v7.0.2@cf430e030ddbb5b0abf93d22962f4752f3646cd9`
- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `jdx/mise-action v5.4.0@3277a0f272901982804abc53abd93520db809be4` → [Updates: `v5.5.0`]
- `google-github-actions/auth v3@7c6bc770dae815cd3e89ee6cdf493a5fab2cc093`
- `aws-actions/configure-aws-credentials v6.3.1@45666896f5d8e0f10ae255413f3a4cdd03bdc8f5` → [Updates: `v6.3.2`]
- `actions/download-artifact v8.0.2@9000827ccba6bdab643e8b6fd33ac0654aef8333`
- `actions/upload-artifact v7.0.2@cf430e030ddbb5b0abf93d22962f4752f3646cd9`
- `ubuntu 26.04`
- `jdx/mise 2026.11.16` → [Updates: `2026.12.1`]
- `ubuntu 26.04`
- `jdx/mise 2026.11.16` → [Updates: `2026.12.1`]

</details>

<details><summary>.github/workflows/ci.yml (5)</summary>

- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `jdx/mise-action v5.4.0@3277a0f272901982804abc53abd93520db809be4` → [Updates: `v5.5.0`]
- `actions/cache v6.1.0@55cc8345863c7cc4c66a329aec7e433d2d1c52a9`
- `ubuntu 26.04`
- `jdx/mise 2026.11.16` → [Updates: `2026.12.1`]

</details>

<details><summary>.github/workflows/drift.yml (7)</summary>

- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `jdx/mise-action v5.4.0@3277a0f272901982804abc53abd93520db809be4` → [Updates: `v5.5.0`]
- `google-github-actions/auth v3@7c6bc770dae815cd3e89ee6cdf493a5fab2cc093`
- `aws-actions/configure-aws-credentials v6.3.1@45666896f5d8e0f10ae255413f3a4cdd03bdc8f5` → [Updates: `v6.3.2`]
- `actions/upload-artifact v7.0.2@cf430e030ddbb5b0abf93d22962f4752f3646cd9`
- `ubuntu 26.04`
- `jdx/mise 2026.11.16` → [Updates: `2026.12.1`]

</details>

<details><summary>.github/workflows/plan.yml (7)</summary>

- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `jdx/mise-action v5.4.0@3277a0f272901982804abc53abd93520db809be4` → [Updates: `v5.5.0`]
- `google-github-actions/auth v3@7c6bc770dae815cd3e89ee6cdf493a5fab2cc093`
- `aws-actions/configure-aws-credentials v6.3.1@45666896f5d8e0f10ae255413f3a4cdd03bdc8f5` → [Updates: `v6.3.2`]
- `actions/upload-artifact v7.0.2@cf430e030ddbb5b0abf93d22962f4752f3646cd9`
- `ubuntu 26.04`
- `jdx/mise 2026.11.16` → [Updates: `2026.12.1`]

</details>

<details><summary>.github/workflows/pull-request.yml (5)</summary>

- `amannn/action-semantic-pull-request v6.1.4@66e72920af32222769c386d81f89656ebcb6d6d5`
- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `actions/dependency-review-action v5.0.1@bbc44d14a204704ccc493733616cd1e93a0321ec`
- `ubuntu 26.04`
- `ubuntu 26.04`

</details>

<details><summary>.github/workflows/scorecard.yml (3)</summary>

- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `ossf/scorecard-action v2.6.0@23f22cd43608bae7a1f1fa2603d7314dee9538a5`
- `ubuntu 26.04`

</details>

<details><summary>.github/workflows/updates.yml (5)</summary>

- `actions/checkout v7.0.1@3d3c42e5aac5ba805825da76410c181273ba90b1`
- `actions/create-github-app-token v3.4.0@f418cff399f7aef4c2f0ad47e25ca7a6abbdd6fc`
- `renovatebot/github-action v48.0.1@6ade2f452bcca36cb9f578a9ca21cb1f16894fa5`
- `ubuntu 26.04`
- `ghcr.io/renovatebot/renovate 45.6.3` → [Updates: `45.12.1`, `45.6.3`]

</details>

</blockquote>
</details>

<details><summary>mise (1)</summary>
<blockquote>

<details><summary>mise.toml (22)</summary>

- `opentofu 1.13.11`
- `terragrunt 1.2.3`
- `sops 3.13.3`
- `aqua:cloudflare/cf-terraforming 0.31.0`
- `tflint 0.66.0`
- `trivy 0.76.2`
- `gh 2.106.0`
- `github:joshrotenberg/adrs 0.13.0`
- `jq 1.8.2`
- `python 3.15.2`
- `node 26.13.1` → [Updates: `26.14.0`]
- `uv 0.13.10` → [Updates: `0.13.12`]
- `pipx:reuse 6.3.0`
- `npm:prettier 3.10.1`
- `gitleaks 8.30.1`
- `zizmor 1.33.1`
- `ruff 0.17.6`
- `shellcheck 0.11.0`
- `actionlint 1.7.12`
- `taplo 0.10.0`
- `typos 1.52.2` → [Updates: `1.53.0`]
- `committed 1.1.12`

</details>

</blockquote>
</details>

<details><summary>pep621 (1)</summary>
<blockquote>

<details><summary>pyproject.toml (1)</summary>

- `python ==3.15.*`

</details>

</blockquote>
</details>

<details><summary>terraform (12)</summary>
<blockquote>

<details><summary>bootstrap/identity.tf (1)</summary>

- `terraform-google-modules/github-actions-runners/google 6.0.0`

</details>

<details><summary>bootstrap/versions.tf (3)</summary>

- `github 6.13.0`
- `google 8.12.0`
- `google-beta 8.12.0`

</details>

<details><summary>build-cache/versions.tf (2)</summary>

- `cloudflare 5.29.0`
- `github 6.13.0`

</details>

<details><summary>dns/versions.tf (1)</summary>

- `cloudflare 5.29.0`

</details>

<details><summary>edge/versions.tf (1)</summary>

- `cloudflare 5.29.0`

</details>

<details><summary>email/versions.tf (3)</summary>

- `aws 6.74.0`
- `cloudflare 5.29.0`
- `mailtrap 0.1.3`

</details>

<details><summary>modules/tenant/versions.tf (1)</summary>

- `google 8.12.0`

</details>

<details><summary>monitoring/versions.tf (1)</summary>

- `healthchecksio 2.3.0`

</details>

<details><summary>organization/versions.tf (1)</summary>

- `google 8.12.0`

</details>

<details><summary>sites/versions.tf (2)</summary>

- `cloudflare 5.29.0`
- `github 6.13.0`

</details>

<details><summary>source-control/versions.tf (1)</summary>

- `github 6.13.0`

</details>

<details><summary>status/versions.tf (2)</summary>

- `cloudflare 5.29.0`
- `github 6.13.0`

</details>

</blockquote>
</details>
- 2026-12-04T12:00Z dropped by copilot / parent-session (opus): same
- 2026-12-04T06:30Z dropped by copilot / parent-session (opus) in the backlog triage: same: the dashboard is off
