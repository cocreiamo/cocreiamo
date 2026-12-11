package inhouse

inHouse: "shared/tools/src/bin/github-check-backup.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Restores the latest backup into a scratch folder and checks it"
	keeps:       "the restore drill"
	replaced_by: "rclone check, or restic check"
	remaining:   "the custom manifest check is still here"
	alternatives: [
		{name: "restic", url: "https://restic.readthedocs.io/", read: "2026-12-10"},
	]
}
