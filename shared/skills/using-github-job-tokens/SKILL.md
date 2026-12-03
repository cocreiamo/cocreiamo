---
name: using-github-job-tokens
description: "Use when a service accepts the token of a GitHub Actions job (OIDC), or a workflow asks for one: who issues it, and which claims to check together so that no branch can start what is accepted."
metadata:
  family: technology
  paths: ".github/workflows/**"
---

# The token of a GitHub Actions job

What the token of a job proves and what it does not, each rule with how it is known. Workflows in general are `skills/using-github-actions/SKILL.md`.

## Use this when

- Writing the code or the policy that accepts the token of a job in place of a stored secret.
- Giving a job `id-token: write`.

## Rules

1. **The token of a GitHub Actions job is issued by `https://token.actions.githubusercontent.com`, signed RS256, with the keys at `/.well-known/jwks` of the issuer.** A job asks for it with `permissions: id-token: write` and an audience it chooses. Read in the vendor's documentation on 2026-11-30 (https://docs.github.com/en/actions/reference/security/oidc).
2. **To accept from a job's token only what no branch can start, check together**: `repository_id` and `repository_owner_id`, compared as strings; `ref` and `ref_type`; `event_name` in an allow-list (push, schedule); `workflow_ref` in a list pinned to the default branch; `job_workflow_ref`; `runner_environment`. Read by the product team in the same documentation; implemented and tested in `cocreiamo/build-cache`. Unverified: no real token has passed through that code yet.
3. **`ref` alone is not enough in a job's token**: `pull_request_target`, `workflow_run` and a manual dispatch can carry the default branch as `ref`, which is why rule 2 also checks the event and the workflow. Read by the product team in the same documentation.

## Questions to answer before proposing

- Is every claim of rule 2 checked, and is the audience the service's own?
- Which events are in the allow-list, and why each?
- Has a real token of a real job passed, and one from a branch been refused?

## Where the result goes

The check of the claims in the service that accepts the token, today `cocreiamo/build-cache`; `id-token: write` on the one job that needs it, in its workflow.
