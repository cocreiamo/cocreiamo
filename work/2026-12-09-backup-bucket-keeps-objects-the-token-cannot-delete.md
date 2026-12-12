---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: normal
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: ["work/2026-12-06-nightly-backup-of-the-organization-to-r2.md"]
touches: ["infrastructure/backups/**"]
value: 8
time-criticality: 3
risk-reduction: 13
size: 3
---

# The token that writes the nightly backups can also overwrite or delete them

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

`infrastructure/backups/backups.tf` gives each backup workflow a token with the permission group "Workers R2 Storage Bucket Item Write" on its bucket, and the only protection of the objects is the age rule that removes them after the configured days. A write permission on the objects of a bucket allows replacing and deleting them (to be confirmed in the vendor's documentation when this record is taken, and the source written in the skill `using-cloudflare-r2`). A compromised run of the `backup` Environment, or a bug in the export, can therefore empty the backups with the same token that makes them. The backups also sit in the same Cloudflare account as the production they protect.

Acceptance:

1. The vendor's documentation is read and the skill `using-cloudflare-r2` says what a write token can do to existing objects and which retention control (bucket lock, versioning) the platform offers.
2. The backup buckets carry a retention rule, as code, under which no object can be deleted or replaced before the age the backup keeps it, even with the write token; or the record says in one line why the platform cannot and what is done instead (for example a second token, held elsewhere, that copies the latest day).
3. A test in the unit's `tftest` file asserts the rule; a trial with the write token shows a delete of a fresh object is refused.

Verified by: the unit test; the trial recorded in the Log.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
