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
		mutation:               facts.mutation
		flow:                   facts.flow
		providers:              facts.providers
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

// The configuration of Stryker of each package measured by mutation, written from its floor: the floor is
// `thresholds.break`, so Stryker itself fails below it, and the ratchet reads the same number.
for pkg, m in facts.mutation {
	generated: "\(pkg)/stryker.config.json": {
		from:   "shared/facts/mutation.cue"
		format: "json"
		content: {
			"$schema":  "../../node_modules/@stryker-mutator/core/schema/stryker-schema.json"
			testRunner: "vitest"
			vitest: configFile: "vitest.mutation.config.ts"
			mutate:           m.mutate
			coverageAnalysis: "perTest"
			// In place: the tests import the core of the monorepo by relative paths, which a sandbox copy breaks.
			inPlace:     true
			tempDirName: ".cache/stryker-tmp"
			reporters:   ["json", "clear-text"]
			jsonReporter: fileName: ".cache/mutation/mutation.json"
			ignoreStatic: true
			// A run reuses the results of the mutants whose code and tests did not change since the kept file (the mutation workflow restores it).
			incremental:     true
			incrementalFile: ".cache/mutation/incremental.json"
			thresholds:      {high: 80, low: 60, break: m.floor}
		}
	}
}
