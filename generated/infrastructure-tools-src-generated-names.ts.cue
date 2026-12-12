package generated

import "cocreiamo.dev/monorepo/infrastructure/names"

// The same names as typed constants, for the commands and the tests of infrastructure/tools.
generated: "infrastructure/tools/src/generated/names.ts": {
	from:    "infrastructure/names/names.cue"
	format:  "ts-const"
	exports: "names"
	content: {
		workerRepository:  names.workerRepository
		privateRepository: names.privateRepository
		workers:           names.workers
		environments:      names.environments
		backups:           names.backups
	}
}
