package inhouse

inHouse: "shared/tools/src/bin/github-export-backup.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Backs up the organization to object storage, encrypted with age"
	keeps:       "github-backup and age, already used"
	replaced_by: "rclone copy to the bucket, or restic for an encrypted, deduplicated, verifiable store (not yet evaluated)"
	remaining:   "the custom upload and manifest of lib/backup.ts and lib/r2.ts are still here"
	alternatives: [
		{name: "restic", url: "https://restic.readthedocs.io/", read: "2026-12-10"},
	]
}
