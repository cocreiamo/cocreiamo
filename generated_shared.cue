// The files of shared/ that are written from CUE: the typed facts the TypeScript code imports.
package monorepo

import (
	"cocreiamo.dev/monorepo/shared/facts"
	"cocreiamo.dev/monorepo/shared/obligations"
	"cocreiamo.dev/monorepo/shared/compliance"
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
		providers:              facts.providers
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
		part_exceptions: compliance.part_exceptions
		weakenings:      compliance.weakenings
	}
}

// Copybara's configuration, the whole file: the mirrors, the import of their pull requests and one workflow per
// fork of third_party/ (shared/facts/copybara.cue).
generated: "copy.bara.sky": {
	from:    "shared/facts/copybara.cue"
	format:  "text"
	content: facts.copybaraConfig
}
