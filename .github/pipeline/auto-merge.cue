package pipeline

workflows: "auto-merge": autoMergeWorkflow

autoMergeWorkflow: #Workflow & {
	name: "Auto-merge"
	about: """
		Puts a pull request in the merge queue as soon as it is ready, so that nobody switches auto-merge on by
		hand (requirement everyPullRequestIsQueuedByDefaultUnlessHeld). Not a draft, not from a fork (its token
		cannot write), not the update bot (which decides its own automerge: its one-way-door group never
		merges by itself), and not one labelled hold. The queue still waits for every required check.
		"""
	on: pull_request: intoDefaultBranch & {types: ["opened", "reopened", "ready_for_review"]}
	permissions: {}
	concurrency: {group: "auto-merge-${{ github.event.pull_request.number }}", cancelInProgress: true}
	jobs: enable: #Job & {
		"when": "github.event.pull_request.draft == false && github.event.pull_request.head.repo.full_name == github.repository && github.event.pull_request.user.login != 'renovate[bot]' && !startsWith(github.event.pull_request.head.ref, 'renovate/') && !contains(github.event.pull_request.labels.*.name, 'hold')"
		timeoutMinutes: 5
		permissions:    {contents: "write", "pull-requests": "write"}
		steps: [harden, #Use & {uses: actions.enableAutoMerge.uses, with: {"pull-request-number": "${{ github.event.pull_request.number }}"}}]
	}
}
