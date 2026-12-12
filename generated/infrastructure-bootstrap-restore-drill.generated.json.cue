package generated

import "cocreiamo.dev/monorepo/shared/facts"

// Who may read the age identity of the backups, and from which Environment (unit bootstrap): the drill.
generated: "infrastructure/bootstrap/restore-drill.generated.json": {
	from:   "shared/facts/backups.cue"
	format: "json"
	content: {
		secret:      facts.backupIdentity.secret
		location:    facts.backupIdentity.location
		reader:      facts.backupIdentity.reader
		environment: facts.backupIdentity.environment
	}
}
