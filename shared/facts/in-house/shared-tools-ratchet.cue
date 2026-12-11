package inhouse

inHouse: "shared/tools/src/bin/ratchet.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Fails when a measured test coverage or mutation score is more than a point above its floor, so the floor is raised in the same change"
	keeps:       "the upper half of the mutation ratchet: Stryker fails below thresholds.break but has nothing that raises it; the score is computed by mutation-testing-metrics, the library of the report schema"
	replaced_by: "Vitest coverage.thresholds.autoUpdate for coverage, set in shared/tools and architecture/tools; Stryker thresholds.break for the lower half of the mutation floor"
	remaining:   "the coverage kinds, removed when services/ and infrastructure/ stop calling them"
	alternatives: [
		{name: "Vitest coverage thresholds.autoUpdate", url: "https://vitest.dev/config/coverage#coverage-thresholds-autoupdate", read: "2026-12-10"},
		{name: "Stryker thresholds", url: "https://stryker-mutator.io/docs/stryker-js/configuration/#thresholds-object", read: "2026-12-11"},
		{name: "mutation-testing-metrics", url: "https://github.com/stryker-mutator/mutation-testing-elements/tree/master/packages/metrics", read: "2026-12-11"},
	]
}
