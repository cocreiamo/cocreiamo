package pipeline

import "cocreiamo.dev/monorepo/shared/ci"

_concurrencyByRequest: ci.#Concurrency & {cancelInProgress: "${{ github.event_name == 'pull_request' }}"}

workflows: "pull-request": pullRequestWorkflow

pullRequestWorkflow: #Workflow & {
	name: "pull-request"
	about: """
		Both jobs are required checks of the main branch: the title of the pull request and the review of its
		dependencies. They hold no secret and no cloud credential, so they are safe for pull requests from forks.
		In the merge queue there is no pull request to look at: they succeed without work, so that the required
		checks report there too.
		"""
	on:          {pull_request: intoDefaultBranch & {types: ["opened", "edited", "reopened", "synchronize"]}, merge_group: {}}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "pull-request-${{ github.event.pull_request.number || github.sha }}"}
	jobs: {
		title: #Job & {
			name:           "Conventional Commits title"
			timeoutMinutes: 5
			permissions: "pull-requests": "read"
			steps: [harden, #Use & {"if": "github.event_name == 'pull_request'", uses: actions.semanticPullRequest.uses, env: GITHUB_TOKEN: "${{ secrets.GITHUB_TOKEN }}"}]
		}
		dependencies: #Job & {
			name:           "Dependency review"
			timeoutMinutes: 5
			permissions: contents: "read"
			steps: [
				harden,
				#Use & {"if": "github.event_name == 'pull_request'", uses: actions.checkout.uses, with: "persist-credentials": false},
				#Use & {"if": "github.event_name == 'pull_request'", uses: actions.dependencyReview.uses},
			]
		}
	}
}
