package pipeline

import "cocreiamo.dev/monorepo/shared/ci"

_concurrencyByRequest: ci.#Concurrency & {cancelInProgress: "${{ github.event_name == 'pull_request' }}"}

workflows: "pull-request": pullRequestWorkflow

pullRequestWorkflow: #Workflow & {
	name: "pull-request"
	about: """
		The title of the pull request, read from the event that started the run and checked as Conventional
		Commits by the committed the root mise.lock pins: no call to the GitHub API, so the check never fails on
		the hourly allowance of the repository (requirement aPullRequestRunStaysWithinItsApiBudget). It holds no
		secret and no cloud credential, so it is safe for pull requests from forks. In the merge queue there is
		no pull request to look at: it succeeds without work.
		"""
	on:          {pull_request: intoDefaultBranch & {types: ["opened", "edited", "reopened", "synchronize"]}, merge_group: {}}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "pull-request-${{ github.event.pull_request.number || github.sha }}"}
	jobs: title: #Job & {
		name:           "Conventional Commits title"
		timeoutMinutes: 5
		permissions: contents: "read"
		steps: [
			harden,
			#Use & {"if": _isPullRequest, uses: actions.checkout.uses, with: "persist-credentials": false},
			#Use & {"if": _isPullRequest, uses: actions.miseAction.uses, env: MISE_LOCKED: "1", with: {version: miseVersion, cache: false, install_args: "committed"}},
			#Run & {"if": _isPullRequest, env: PULL_REQUEST_TITLE: "${{ github.event.pull_request.title }}", run: "mise run //:pull-request:check-title"},
		]
	}
}

_isPullRequest: "github.event_name == 'pull_request'"

