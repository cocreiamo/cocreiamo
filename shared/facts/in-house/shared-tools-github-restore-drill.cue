package inhouse

inHouse: "shared/tools/src/bin/github-restore-drill.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Reads the age identity of the backups from Secret Manager with a federated token, hands it to the check of the backup as a private file and removes it"
	reason:     "No action both reads a secret of Secret Manager into a private file and removes it when a later step fails; google-github-actions/get-secretmanager-secrets would put the value in an output of the job"
	alternatives: [
		{name: "google-github-actions/get-secretmanager-secrets", url: "https://github.com/google-github-actions/get-secretmanager-secrets", read: "2026-12-10"},
		{name: "the REST interface of Secret Manager through curl in a step", url: "https://cloud.google.com/secret-manager/docs/reference/rest/v1/projects.secrets.versions/access", read: "2026-12-10"},
	]
}
