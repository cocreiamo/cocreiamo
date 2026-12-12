// The packages whose tests are measured by mutation (Stryker, with the Vitest runner), each with the floor
// of its mutation score (requirement mutationScoresFollowTheFloor). The score is the evidence that a test
// sees its code fail; a floor may only rise: the ratchet fails when the measure is more than a point above
// it, so the change that raises the score raises the floor (decision
// 2026-12-11-mutation-testing-renovate-and-the-agent-port). The Stryker configuration of each package is
// generated from here (generated_shared.cue).
package facts

#MutationPackage: {
	// The percentage of mutants killed (Killed and Timeout over every valid mutant), rounded down.
	floor: int & >=0 & <=100
	// The files Stryker mutates, as its `mutate` globs relative to the package.
	mutate: [string, ...string]
}

mutation: [=~"^[a-z0-9/-]+$"]: #MutationPackage
typed: mutation: _mutation

_mutation: mutation

mutation: {
	"shared/core":  {floor: 4, mutate: ["src/**/*.ts", "!src/generated/**", "!src/bin/**"]}
	"shared/tools": {floor: 16, mutate: ["src/lib/**/*.ts"]}
}
