// The files of shared/ that are written from CUE: the typed facts the TypeScript code imports.
package monorepo

import (
	"list"

	"cocreiamo.dev/monorepo/.github/pipeline"
	"cocreiamo.dev/monorepo/shared/facts"
)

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
		providers:              facts.providers
		catalog:                facts.catalog
		// The workflows whose completed run on main is a deployment, which the DORA measures read: the apply of the
		// platform and the deploy of each Worker.
		deployWorkflows: list.Concat([["apply"], [for name, _ in pipeline.deployWorkflows {"deploy-\(name)"}]])
	}
}

// Copybara's configuration, the whole file: the mirrors, the import of their pull requests and one workflow per
// fork of third_party/ (shared/facts/copybara.cue).
generated: "copy.bara.sky": {
	from:    "shared/facts/copybara.cue"
	format:  "text"
	content: facts.copybaraConfig
}
