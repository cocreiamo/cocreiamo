package inhouse

inHouse: "shared/tools/src/bin/github-export-backup.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Backs up the organization to object storage, encrypted with age"
	keeps:       "the order of the run (every repository the organization holds, mirror clone, github-backup JSON, the restore drill on the plaintext, then age to the founder's public recipient) and the manifest the drill reads"
	replaced_by: "rclone copy uploads and rclone check proves the bucket holds every file with the same size and hash (the count of an aws listing is gone); github-backup and age, already adopted"
	remaining:   ""
	alternatives: [
		{name: "rclone copy and rclone check (sizes and hashes), remote from RCLONE_CONFIG_* variables", url: "https://rclone.org/commands/rclone_check/", read: "2026-12-10"},
		{name: "rclone with Cloudflare R2", url: "https://rclone.org/s3/#cloudflare-r2", read: "2026-12-10"},
		{name: "restic (rejected: one repository password both writes and decrypts every snapshot, and asymmetric backups are still an open issue, so the runner would hold the key the founder alone keeps)", url: "https://restic.readthedocs.io/en/stable/100_references.html", read: "2026-12-10"},
	]
}
