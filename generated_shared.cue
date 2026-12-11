// The files of shared/ that are written from CUE: the typed facts the TypeScript code imports.
package monorepo

import "cocreiamo.dev/monorepo/shared/facts"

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
		flow:         facts.flow
		flags:        facts.flags
	}
}
