---
type: problem-report
state: open
owner: platform
author: platform / drift-check (none) from infrastructure
created: "2026-12-09"
priority: high
outcome: change
---

# Drift: the resources differ from the code

## Description

The daily comparison of every unit with the real resources found a difference (ADR-0010). Either the code changes to say what the resources are, or the resources are changed back. This record is closed when a plan of every unit reports no difference.

## Evidence

### Plan

**backups**: 2 to create, 1 to update

- `github_actions_environment_variable.app`: update
- `github_actions_variable.age_recipient["github"]`: create
- `github_actions_variable.age_recipient["sites"]`: create

**build-cache**: no change

**cells/clever-meadow**: no change

**cells/clients/nimble-harbor**: no change

**cells/clients/silver-falcon**: no change

**cells/hidden-quartz**: no change

**cells/mellow-river**: no change

**cells/quiet-ember**: no change

**cells/swift-lagoon**: no change

**dns**: no change

**edge**: no change

**email**: no change

**organization**: no change

**sites**: no change

**source-control**: 6 to create

- `github_repository_environment.private_site_deploy["deploy-nimble-harbor"]`: create
- `github_repository_environment.private_site_deploy["deploy-silver-falcon"]`: create
- `github_repository_environment.private_site_deploy["publish-personal-site"]`: create
- `github_repository_environment_deployment_policy.private_site_deploy_from_main["deploy-nimble-harbor"]`: create
- `github_repository_environment_deployment_policy.private_site_deploy_from_main["deploy-silver-falcon"]`: create
- `github_repository_environment_deployment_policy.private_site_deploy_from_main["publish-personal-site"]`: create

**status**: no change

**tenants/freelance/nimble-harbor**: no change

**tenants/freelance/silver-falcon**: no change

Addresses and actions only. The detail is in the encrypted artifact of the run: `mise run plan:show -- <run id>`.
### Apps

apps/trunk-io.json: installed in the organization, but no file describes it

## Log

- 2026-12-09T18:02Z, platform / drift-check (none): opened by the daily drift check, https://github.com/cocreiamo/cocreiamo/actions/runs/48368225841.
