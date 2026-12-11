package inhouse

inHouse: "shared/tools/src/bin/github-check-backup.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Restores the latest backup into a scratch folder and checks it"
	keeps:       "the restore drill no tool does on our archives: age with the founder's identity, then sha256 against the manifest, git fsck, the count of refs and the JSON of github-backup"
	replaced_by: "rclone lsf finds the latest day and rclone copy downloads it, with the remote from the environment; the aws command line, which no pin held, is gone"
	remaining:   ""
	alternatives: [
		{name: "rclone copy and rclone check (sizes and hashes), remote from RCLONE_CONFIG_* variables", url: "https://rclone.org/commands/rclone_check/", read: "2026-12-10"},
		{name: "rclone with Cloudflare R2", url: "https://rclone.org/s3/#cloudflare-r2", read: "2026-12-10"},
		{name: "restic (rejected: one repository password both writes and decrypts every snapshot, and asymmetric backups are still an open issue, so the runner would hold the key the founder alone keeps)", url: "https://restic.readthedocs.io/en/stable/100_references.html", read: "2026-12-10"},
	]
}
