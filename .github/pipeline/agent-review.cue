// The advisory review of a change by an agent (decision 2026-12-11-mutation-testing-renovate-and-the-agent-port).
package pipeline

import (
	"list"

	"cocreiamo.dev/monorepo/shared/ci"
)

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
