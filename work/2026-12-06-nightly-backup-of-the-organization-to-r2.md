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
---

# Nightly backup of the organization to R2, with a restore check

## Description

Every night the workflow `backup.yml` copies every repository the backup App reaches to Cloudflare R2 under `github/<date>/`, then downloads the copy and checks it. Storage is R2 only, never Google Cloud Storage.

- `shared:github:export-backup`: a mirror clone of each repository (the token only in the environment of git), the issues, pull requests, comments, reviews, labels, milestones and releases written by the maintained tool github-backup (not by hand-written API calls), one archive per repository, a `manifest.json` with refs, sha256 and sizes, then the upload with the AWS CLI.
- `shared:github:check-backup`: downloads the latest day, checks each sha256, unpacks, runs `git fsck --full`, compares the ref counts with the manifest and parses every JSON file; any mismatch fails the run.

## Not done here

- The Environment `backup` (entered only from main), its variable and secrets and the R2 bucket are created by `infrastructure/` in a separate change (pull request 74): the App key is handed over as `BACKUP_APP_PRIVATE_KEY` from the App `cocreiamo-updates`, which reaches only the repositories it is installed on. Until that change is applied the workflow cannot run.
- Decided by the founder on 2026-12-06: the backup covers every repository, read only, with an App of its own, `cocreiamo-backup` (`infrastructure/apps/cocreiamo-backup.json`), installed on all repositories by a person. The export fails when a repository of the organization is not reached. The App was created on 2026-12-07 and the client identifier in `infrastructure/backups/backups.tf` is its own. No person can encrypt with the key of `secrets/apply/`, so its private key is set by the founder straight into the secret `BACKUP_APP_PRIVATE_KEY` of the Environment `backup`, and the handover from `cocreiamo-updates` is removed.
- Not yet seen: a real run against the organization, in particular that github-backup accepts an installation token.

## Log

- 2026-12-06: workflow, two tasks and tests added in one pull request.
- 2026-12-07: every copy is encrypted with age before it leaves the runner (the founder's key in Secret Manager and offline); the restore drill runs before encryption; the App `cocreiamo-backup` created, read only.
- 2026-12-09T11:00Z audit / platform-folders (sonnet) from cocreiamo: audit of the platform folders (blocker): No scheduled run of the Backup workflow has succeeded: the runs of 2026-12-07 and 2026-12-08 both failed (the second with a 401 from the platform in the export task), so no backup of the organization exists in the bucket yet, and the runs start nine to eleven hours after their time (none had started by 10:30 UTC on 2026-12-09). Acceptance added: three green scheduled runs in a row, the bucket holding one folder for each day, the restore check of the same job green, and the failure of a run reported (records `scheduled-runs-report-nothing-when-they-fail`, `heartbeats-for-every-scheduled-run`, `backup-bucket-keeps-objects-the-token-cannot-delete`).
- 2026-12-09, platform / restore-drill (sonnet) from cocreiamo: a weekly restore drill (workflow restore-drill.yml) downloads the latest stored backup with a read-only token, fetches the age identity from Secret Manager by federation as a service account of its own, opens the backup and runs check-backup, then wipes; the account, its one grant and its token are declared in infrastructure/bootstrap and infrastructure/backups and take effect when those are applied. Not yet seen: a real run.
