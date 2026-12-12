// The configuration of Stryker of shared/tools, written from its floor: the floor is `thresholds.break`, so Stryker
// itself fails below it, and the ratchet reads the same number.
package generated

import "cocreiamo.dev/monorepo/shared/facts"

generated: "shared/tools/stryker.config.json": {
	from:   "shared/facts/mutation.cue"
	format: "json"
	content: {
		"$schema":  "../../node_modules/@stryker-mutator/core/schema/stryker-schema.json"
		testRunner: "vitest"
		vitest: configFile: "vitest.mutation.config.ts"
		mutate:           facts.mutation["shared/tools"].mutate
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
		thresholds:      {high: 80, low: 60, break: facts.mutation["shared/tools"].floor}
	}
}
