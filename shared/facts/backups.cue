// The age identity that opens the backups of the organization, and the weekly drill that proves a stored
// backup can be opened with it. The workflow, the typed command and the two units of the infrastructure
// (bootstrap: who may read the secret; backups: the Environment of the drill) take these names from here.
package facts

backupIdentity: {
	// The project and the regional secret of Secret Manager that hold the private age identity; its value is
	// set by hand and never written in code or in a state (infrastructure/configured-by-hand.yaml).
	project:  "cocreiamo-infrastructure"
	location: "europe-west1"
	secret:   "backup-age-identity"
	// The service account of the drill, of its own: one role on that one secret, reached by federation from
	// the Environment of the drill on the main branch alone.
	reader: "backup-restore"
	// The Environment the drill enters.
	environment: "restore-drill"
	// Off until the founder has applied the bootstrap that creates the reader and its grant: while off, the
	// workflow runs only by hand.
	drill: "off" | "on"
	drill: "off"
}

environments: (backupIdentity.environment): {
	repository: "cocreiamo"
	secrets: []
	variables: ["R2_BUCKET", "GOOGLE_SERVICE_ACCOUNT"]
}

// For the TypeScript code (shared/core/src/generated/facts.ts).
let _backupIdentity = backupIdentity
typed: backupIdentity: _backupIdentity
