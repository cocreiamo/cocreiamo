package inhouse

inHouse: "shared/tools/src/bin/github-restore-drill.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Reads the age identity from Secret Manager with the federated token, opens the latest backup with it and wipes it"
	keeps:       "the weekly restore drill of the backups"
	replaced_by: "restic check --read-data, with the repository key read by the secrets action of the cloud"
	remaining:   "the read of one secret over REST and the private directory; the check is the one of github-check-backup"
	alternatives: [
		{name: "restic", url: "https://restic.readthedocs.io/", read: "2026-12-11"},
		{name: "google-github-actions/get-secretmanager-secrets", url: "https://github.com/google-github-actions/get-secretmanager-secrets", read: "2026-12-11"},
	]
}
