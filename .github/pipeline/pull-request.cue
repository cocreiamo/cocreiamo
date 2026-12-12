package pipeline

import (
	"list"

	"cocreiamo.dev/monorepo/shared/ci"
)

_concurrencyByRequest: ci.#Concurrency & {cancelInProgress: "${{ github.event_name == 'pull_request' }}"}

_flowDownloads: #Downloads & {scope: "flow"}

workflows: "pull-request": pullRequestWorkflow

pullRequestWorkflow: #Workflow & {
	name: "pull-request"
	about: """
		The checks of a pull request itself: its title, read from the event that started the run and checked
		as Conventional Commits by the committed the root mise.lock pins (no call to the GitHub API, requirement
		aPullRequestRunStaysWithinItsApiBudget), and the flow: its base is main and an agent's pull request is
		within the limit of work in progress (shared/facts/flow.cue). They hold no secret and no cloud
		credential, so they are safe for pull requests from forks. They run on a pull request into any branch,
		so that a stacked one is seen and refused. In the merge queue there is no pull request to look at: they
		succeed without work.
		"""
	on:          {pull_request: {types: ["opened", "edited", "reopened", "synchronize"]}, merge_group: {}}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "pull-request-${{ github.event.pull_request.number || github.sha }}"}
	accepts:     ["self-repository"]
	jobs: {
		title: #Job & {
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
		flow: #Job & {
			name:           "Flow: base and work in progress"
			timeoutMinutes: 5
			permissions:    {contents: "read", "pull-requests": "read"}
			steps: list.Concat([[
				harden,
				#Use & {"if": _isPullRequest, uses: actions.checkout.uses, with: {"persist-credentials": false, "fetch-depth": 0, filter: "blob:none"}},
				installTools.root & {"if": _isPullRequest},
			], _flowDownloads.restore, [
				#Run & {"if": _isPullRequest, env: GH_TOKEN: "${{ github.token }}", run: "mise run //shared:flow:check"},
			], _flowDownloads.save])
		}
	}
}

_isPullRequest: "github.event_name == 'pull_request'"
