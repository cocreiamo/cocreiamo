// The measures of the quality of the tests and the advisory review of a change by an agent (decision
// 2026-12-11-mutation-testing-renovate-and-the-agent-port).
package pipeline

import (
	"list"
	"strings"

	"cocreiamo.dev/monorepo/shared/ci"
	"cocreiamo.dev/monorepo/shared/facts"
)

// The packages measured by mutation, by their folder under shared/, from the one fact.
_mutationPackages: [for pkg, _ in facts.mutation {pkg}]

_mutationCache: {for pkg in _mutationPackages {(pkg): "\(pkg)/.cache/mutation/incremental.json"}}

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
		pull_request: intoDefaultBranch & {paths: list.Concat([[for pkg in _mutationPackages {"\(pkg)/**"}], ["package-lock.json"]])}
		schedule: [{cron: "41 2 * * *"}]
		workflow_dispatch: {}
	}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "mutation-${{ github.event.pull_request.number || github.sha }}"}
	accepts: ["self-repository"]
	jobs: {for pkg in _mutationPackages {
		let _task = strings.TrimPrefix(pkg, "shared/")
		(_task): #Job & {
			let _d = #Downloads & {scope: "mutation-\(_task)"}
			name:           "Mutation score of \(pkg)"
			timeoutMinutes: 120
			permissions: contents: "read"
			steps: list.Concat([[harden, checkout, installTools.root], _d.restore, [
				#Use & {"if": "github.event_name == 'pull_request'", uses: actions.cacheRestore.uses, with: {path: _mutationCache[pkg], key: "mutation-\(_task)-${{ github.sha }}", "restore-keys": "mutation-\(_task)-"}},
				#Run & {run: "mise run //shared:mutation:\(_task)"},
				#Use & {"if": "success() && github.event_name != 'pull_request' && github.ref == format('refs/heads/{0}', github.event.repository.default_branch)", uses: actions.cacheSave.uses, with: {path: _mutationCache[pkg], key: "mutation-\(_task)-${{ github.sha }}"}},
			], _d.save])
		}
	}}
}

// The kill switch every job of an agent workflow reads (requirement agentJobsReadKillSwitch).
_agentsEnabled: ci.#Switch & {variable: "AGENTS_ENABLED"}

agentReviewWorkflow: #Workflow & {
	name: "Agent review"
	about: """
		The advisory review of a pull request by an agent: `mise run agent:run -- review`, the same command a
		person runs locally, then its findings posted as the one comment of the run on the pull request,
		replaced at each push; they go back to whoever wrote the change. Advisory: not a required check, and a
		review that cannot run or a comment that cannot be posted leaves the job green with a warning.
		Only a pull request whose head is a branch of this repository is reviewed, never one from a fork:
		the job reads the token of the agent, which a fork must not reach, and the event is pull_request,
		never the target variant that runs with the secrets for a fork. The agent reads the repository and its history and writes nothing; the
		token that writes the comment is given only to the step that posts it. One run per pull request:
		a new push cancels the run before it, to spare the shared allowance of the GitHub API.
		"""
	on: pull_request: intoDefaultBranch & {types: ["opened", "synchronize", "reopened", "ready_for_review"]}
	permissions: {}
	concurrency: {group: "agent-review-${{ github.event.pull_request.number }}", cancelInProgress: true}
	accepts: ["self-repository"]
	jobs: review: #Job & {
		let _d = #Downloads & {scope: "agent-review"}
		name:           "Advisory review"
		"when":         "\(_agentsEnabled.expr) && github.event.pull_request.head.repo.full_name == github.repository && !github.event.pull_request.draft"
		timeoutMinutes: 30
		permissions: {contents: "read", "pull-requests": "write"}
		steps: list.Concat([[harden, #Checkout & {with: "fetch-depth": 0}, installTools.root], _d.restore, [
			#Run & {id: "review", "continue-on-error": true, run: "mise run agent:run -- review --output .cache/agent/review.md", env: secretEnv.agentRun},
			#Run & {"if": "steps.review.outcome == 'success'", "continue-on-error": true, run: "mise run agent:comment", env: {GH_TOKEN: "${{ github.token }}", PR_NUMBER: "${{ github.event.pull_request.number }}"}},
		], _d.save])
	}
}
