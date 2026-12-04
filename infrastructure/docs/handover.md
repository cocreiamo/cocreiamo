# Handover of the infrastructure repository

State on 2026-12-03. It is replaced, not appended to, at the next handover.

## What waits for the product repository

- Delete the secret `FORK_SYNC_APP_PRIVATE_KEY` and the variables `FORK_SYNC_APP_ID` and `PROMOTE_APP_ID` only after pull requests 131 and 138 of the product are on its main and the `sync-forks` and `promote` workflows have each passed once. Search every workflow for the names first. The `BOT_*` secrets and variables are already deleted.
- The scheduled `promote` of the product failed on 2026-12-01 and 2026-12-03: creating the release `v0.0.2` was refused, because tag creation is restricted and the tag was used by an immutable release. The requirement that a release exists moves to `publish`: its gate verifies an approved release pull request, and a nightly attack test runs with the credentials of a requester.

## Open items

- Issue 101: require the status `judge/verdict` (the integration of the reviewer App) only after a real pull request has written it.
- `CLAUDE_CODE_OAUTH_TOKEN` exists in the Environments `writer` (the author) and `reviewer`. Its renewal is on 2027-12-02 in `deadlines.yaml`. No workflow reads it before the guard tests exist.
- Repositories are created by hand by the founder (ADR 0019, GAP-007); the pipeline applies their settings afterwards.
- GAP-010: an existing GitHub App cannot be edited through any API, so its permissions stay by hand.

## Traps

- Read an apply with `mise run plan:show -- <run id>` before approving it.
- The hooks refuse loops that read GitHub.
- REST hides the merge settings from a read-only identity; GraphQL shows them (GAP-007).
- A ruleset that forbids deletion on every branch blocked the merge queue (see the learning of 2026-12-01).
- After an apply of the bootstrap that sets merge settings (ADR 0019), read the settings back to verify that it really applied.
- Learnings of the same period, already filed: `ignore_changes` on an attribute the provider misreads, the Terragrunt cache found as units, plans under HEAD, organization interfaces needing a counted project, the federation subject naming the repository by id.
