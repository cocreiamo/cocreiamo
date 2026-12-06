---
id: "2026-12-06-nightly-backup-of-the-organization-to-r2"
scope: shared
title: "Nightly backup of the organization to R2, with a restore check"
type: work-item
state: in-progress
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

- The Environment `backup` (entered only from main) with its variable `BACKUP_APP_CLIENT_ID`, its secrets `BACKUP_APP_PRIVATE_KEY`, `R2_ACCOUNT_ID`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY` and its variable `R2_BUCKET`, and the R2 bucket, are created by `infrastructure/` in a separate change. Until then the workflow cannot run.
- Which GitHub App holds the key that is handed over is still to be decided (`skills/using-github-apps/SKILL.md`, rule 2).
- Not yet seen: a real run against the organization, in particular that github-backup accepts an installation token.

## Log

- 2026-12-06: workflow, two tasks and tests added in one pull request.
