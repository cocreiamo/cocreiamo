---
id: "2026-12-06-nightly-backup-of-the-organization-to-r2"
scope: shared
title: "Nightly backup of the organization to R2, with a restore check"
type: work-item
state: in-progress
assignee: copilot / subagent (sonnet)
created: "2026-12-06"
satisfies: none
satisfies-reason: "A capability the founder asked for; its requirement is written when the backup is accepted."
owner: platform
author: copilot / subagent (sonnet) from cocreiamo
links: []
value: 13
time-criticality: 8
risk-reduction: 20
size: 5
---

# Nightly backup of the organization to R2, with a restore check

## Description

Every night the workflow `backup.yml` copies every repository the backup App reaches to Cloudflare R2 under `github/<date>/`, then downloads the copy and checks it. Storage is R2 only, never Google Cloud Storage.

- `shared:github:export-backup`: a mirror clone of each repository (the token only in the environment of git), the issues, pull requests, comments, reviews, labels, milestones and releases written by the maintained tool github-backup (not by hand-written API calls), one archive per repository, a `manifest.json` with refs, sha256 and sizes, then the upload with the AWS CLI.
- `shared:github:check-backup`: downloads the latest day, checks each sha256, unpacks, runs `git fsck --full`, compares the ref counts with the manifest and parses every JSON file; any mismatch fails the run.

## Not done here

- The Environment `backup` (entered only from main), its variable and secrets and the R2 bucket are created by `infrastructure/backups/`.
- Decided by the founder on 2026-12-06: the backup covers every repository, read only, with an App of its own, `cocreiamo-backup` (`infrastructure/apps/cocreiamo-backup.json`), installed on all repositories by a person. The export fails when a repository of the organization is not reached. The App was created on 2026-12-07 and the client identifier in `infrastructure/backups/backups.tf` is its own. No person can encrypt with the key of `secrets/apply/`, so its private key is set by the founder straight into the secret `BACKUP_APP_PRIVATE_KEY` of the Environment `backup`, and no handover from another App exists.
- Not yet seen: a green scheduled run against the organization (every scheduled run since 2026-12-07 failed, read on 2026-12-12), in particular that github-backup accepts an installation token.

## Log

- 2026-12-06: workflow, two tasks and tests added in one pull request.
- 2026-12-07: every copy is encrypted with age before it leaves the runner (the founder's key in Secret Manager and offline); the restore drill runs before encryption; the App `cocreiamo-backup` created, read only.
- 2026-12-09T11:00Z audit / platform-folders (sonnet) from cocreiamo: audit of the platform folders (blocker): No scheduled run of the Backup workflow has succeeded: the runs of 2026-12-07 and 2026-12-08 both failed (the second with a 401 from the platform in the export task), so no backup of the organization exists in the bucket yet, and the runs start nine to eleven hours after their time (none had started by 10:30 UTC on 2026-12-09). Acceptance added: three green scheduled runs in a row, the bucket holding one folder for each day, the restore check of the same job green, and the failure of a run reported (records `scheduled-runs-report-nothing-when-they-fail`, `heartbeats-for-every-scheduled-run`, `backup-bucket-keeps-objects-the-token-cannot-delete`).
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. The text spoke of a handover from another App and of pull request 74, both past; no green scheduled run is shown.
