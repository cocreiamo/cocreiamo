// The files of shared/ that are written from CUE: the typed facts the TypeScript code imports.
package monorepo

import (
	"cocreiamo.dev/monorepo/shared/facts"
	"cocreiamo.dev/monorepo/shared/compliance"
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

// The compliance model as JSON for the engine of `mise run compliance:check` to read; JSON and not a
// `ts-const`, because the literal types of every item would weigh on every compile.
generated: "shared/core/src/generated/compliance.json": {
	from:   "shared/compliance"
	format: "json"
	content: {
		components:      compliance.components
		detectors:       compliance.detectors
		facts:           compliance.facts
		controls:        compliance.controls
		catalogs:        compliance.catalogs
		attestations:    compliance.attestations
		providers:       compliance.providers
		private_records: compliance.private_records
		exceptions:      compliance.exceptions
		weakenings:      compliance.weakenings
	}
}
