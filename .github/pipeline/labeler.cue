package pipeline

workflows: "labeler": labelerWorkflow

labelerWorkflow: #Workflow & {
	name: "Labeler"
	about: """
		Labels a pull request by the top-level folders it changes (.github/labeler.yml). It runs on the pull
		request event, so a pull request from a fork, whose token cannot write, is not labelled.
		"""
	on: pull_request: intoDefaultBranch
	permissions: {}
	concurrency: {group: "labeler-${{ github.event.pull_request.number }}", cancelInProgress: true}
	jobs: label: #Job & {
		"when":         "github.event.pull_request.head.repo.full_name == github.repository"
		timeoutMinutes: 5
		permissions:    {contents: "read", "pull-requests": "write"}
		steps:          [harden, #Use & {uses: actions.labeler.uses, with: "sync-labels": true}]
	}
}
