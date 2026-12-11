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

// The kill switch every job of an agent workflow reads (requirement agentJobsReadKillSwitch).
_agentsEnabled: ci.#Switch & {variable: "AGENTS_ENABLED"}

workflows: "agent-review": agentReviewWorkflow

agentReviewWorkflow: #Workflow & {
	name: "Agent review"
	about: """
		The advisory review of a pull request by an agent, after the checks of the pull request finish: `mise run
		agent:fetch-diff` reads the diff of the pull request from the API as text, `mise run agent:run -- review`
		reviews it, the same commands a person runs locally, and `mise run agent:post-review` posts the findings
		as the one comment of the run on the pull request, replaced at each push. Advisory: not a required check,
		and a review that cannot run or a comment that cannot be posted leaves the job green with a warning.
		It runs on workflow_run, so the code that runs is the default branch's, never the pull request's: the
		head is never checked out and the diff is never applied or executed, only read by the agent as text
		(the requirement agentJobsNeverCheckOutPullRequestCode, the accepted finding dangerous-triggers). Only a
		pull request whose head is a branch of this repository is reviewed: the diff of a fork would reach the
		agent that holds the token. The agent reads files and the git history and writes nothing; the token that
		writes the comment is given only to the steps that call the API. One run per pull request at a time: a newer run of
		the checks waits for the review before it, and only the newest waiting one runs, to spare the shared allowance of
		the GitHub API.
		"""
	on: workflow_run: {workflows: [ciWorkflow.name], types: ["completed"]}
	permissions: {}
	concurrency: {group: "agent-review-${{ github.event.workflow_run.pull_requests[0].number || github.run_id }}", cancelInProgress: false}
	accepts:     ["self-repository", "dangerous-triggers"]
	let _pr = {
		GH_TOKEN:  "${{ github.token }}"
		GH_REPO:   "${{ github.repository }}"
		PR_NUMBER: "${{ github.event.workflow_run.pull_requests[0].number }}"
	}
	jobs: review: #Job & {
		let _d = #Downloads & {scope: "agent-review"}
		name:           "Advisory review"
		"when":         "\(_agentsEnabled.expr) && github.event.workflow_run.event == 'pull_request' && github.event.workflow_run.head_repository.full_name == github.repository && github.event.workflow_run.pull_requests[0].number"
		timeoutMinutes: 30
		permissions:    {contents: "read", "pull-requests": "write"}
		steps: list.Concat([[harden, #Checkout, installTools.root], _d.restore, [
			#Run & {id: "diff", "continue-on-error": true, run: "mise run agent:fetch-diff", env: _pr},
			#Run & {id: "review", "if": "steps.diff.outcome == 'success'", "continue-on-error": true, run: "mise run agent:run -- review --output .cache/agent/review.md", env: secretEnv.agentRun},
			#Run & {"if": "steps.review.outcome == 'success'", "continue-on-error": true, run: "mise run agent:post-review", env: _pr},
		], _d.save])
	}
}
