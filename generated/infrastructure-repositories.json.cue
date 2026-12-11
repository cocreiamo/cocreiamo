package generated

import "cocreiamo.dev/monorepo/shared/facts"

generated: "infrastructure/repositories.json": {
	from:    "shared/facts/repositories.cue"
	format:  "json"
	content: facts.repositories
}
