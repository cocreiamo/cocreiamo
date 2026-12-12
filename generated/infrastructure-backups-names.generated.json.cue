package generated

import "cocreiamo.dev/monorepo/infrastructure/names"

// Which repository and Environment writes which backup (unit backups).
generated: "infrastructure/backups/names.generated.json": {
	from:   "infrastructure/names/names.cue"
	format: "json"
	content: {
		targets:       names.backups
		app_client_id: names.backupAppClientId
		restore_drill: names.restoreDrill
	}
}
