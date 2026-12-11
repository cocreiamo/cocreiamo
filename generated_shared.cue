// The files of shared/ that are written from CUE: the typed facts the TypeScript code imports.
package monorepo

import "cocreiamo.dev/monorepo/shared/facts"

generated: "shared/core/src/generated/facts.ts": {
	from:    "shared/facts"
	format:  "ts-const"
	exports: "facts"
	content: {
		repositories:           facts.repositories
		sites:                  facts.sites
		secretSets:             facts.secretSets
		environments:           facts.environments
		clients:                facts.clients
		inHouse:                facts.inHouse
		thirdParty:             facts.thirdParty
		thirdPartyOrganization: facts.thirdPartyOrganization
		notFromAFork:           facts.notFromAFork
		flow:                   facts.flow
		flags:                  facts.flags
		providers:              facts.providers
	}
}

// Copybara's configuration, the whole file: the mirrors, the import of their pull requests and one workflow per
// fork of third_party/ (shared/facts/copybara.cue).
generated: "copy.bara.sky": {
	from:    "shared/facts/copybara.cue"
	format:  "text"
	content: facts.copybaraConfig
}
