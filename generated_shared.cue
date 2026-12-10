// The files of shared/ that are written from CUE: the typed facts the TypeScript code imports.
package monorepo

import (
	"cocreiamo.dev/monorepo/shared/facts"
	"cocreiamo.dev/monorepo/shared/obligations"
)

generated: "shared/core/src/generated/facts.ts": {
	from:    "shared/facts"
	format:  "ts-const"
	exports: "facts"
	content: {
		repositories: facts.repositories
		sites:        facts.sites
		secretSets:   facts.secretSets
		environments: facts.environments
		clients:      facts.clients
		inHouse:      facts.inHouse
	}
}

// The organization of compliance by traits, read by shared/tools/src/lib/obligations.ts. It is
// JSON so that a check can read the version of a base revision with `git show`.
generated: "shared/obligations/generated/model.json": {
	from:   "shared/obligations"
	format: "json"
	content: {
		layers:  obligations.layers
		traits:  obligations.traits
		presets: obligations.presets
		derived: obligations.derived
		things:  obligations.things
		tracked: obligations.tracked
		legal:   obligations.legal
	}
}
