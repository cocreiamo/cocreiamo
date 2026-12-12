// The measure of the quality of the tests (decision 2026-12-11-mutation-testing-renovate-and-the-agent-port).
package pipeline

import (
	"list"
	"strings"

	"cocreiamo.dev/monorepo/shared/facts"
)

// The packages measured by mutation, by their folder under shared/, from the one fact.
_mutationPackages: [for pkg, _ in facts.mutation {pkg}]

_mutationCache: {for pkg in _mutationPackages {(pkg): "\(pkg)/.cache/mutation/incremental.json"}}

workflows: "mutation": mutationWorkflow

mutationWorkflow: #Workflow & {
	name: "Mutation"
	about: """
		The mutation score of every package that has a floor (requirement mutationScoresFollowTheFloor):
		Stryker mutates the code and the tests must fail on each mutant. A pull request that changes a
		measured package runs it incrementally, from the result the nightly run keeps, so only the mutants
		of changed code and tests run again; the nightly run measures every mutant. Each task fails below
		the floor and when the score is more than a point above it. Too slow for the commit moment, so it
		runs in its own jobs, outside ci.yml. It holds no secret, so it is safe for pull requests from forks.
		"""
	on: {
		pull_request:      intoDefaultBranch & {paths: list.Concat([[for pkg in _mutationPackages {"\(pkg)/**"}], ["package-lock.json"]])}
		schedule:          [{cron: "41 2 * * *"}]
		workflow_dispatch: {}
	}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "mutation-${{ github.event.pull_request.number || github.sha }}"}
	accepts:     ["self-repository"]
	jobs: {for pkg in _mutationPackages {
		let _task = strings.TrimPrefix(pkg, "shared/")
		(_task): #Job & {
			let _d = #Downloads & {scope: "mutation-\(_task)"}
			name:           "Mutation score of \(pkg)"
			timeoutMinutes: 120
			permissions: contents: "read"
			steps: list.Concat([[harden, checkout, installTools.root], _d.restore, [
				#Use & {"if": "github.event_name == 'pull_request'", uses: actions.cacheRestore.uses, with: {path: _mutationCache[pkg], key: "mutation-\(_task)-${{ github.sha }}", "restore-keys": "mutation-\(_task)-"}},
				#Run & {run: "mise run //shared:mutation:check-\(_task)"},
				#Use & {"if": "success() && github.ref == format('refs/heads/{0}', github.event.repository.default_branch)", uses: actions.cacheSave.uses, with: {path: _mutationCache[pkg], key: "mutation-\(_task)-${{ github.sha }}"}},
			], _d.save])
		}
	}}
}
