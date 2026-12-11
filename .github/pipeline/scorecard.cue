package pipeline

workflows: "scorecard": scorecardWorkflow

scorecardWorkflow: #Workflow & {
	name:        "Scorecard"
	about:       "OpenSSF Scorecard of the monorepo, on a push to main and weekly."
	on:          {push: branches: ["main"], schedule: [{cron: "17 5 * * 1"}]}
	permissions: {}
	jobs: analysis: #Job & {
		timeoutMinutes: 5
		permissions:    {contents: "read", "id-token": "write"}
		steps:          [harden, checkout, #Use & {uses: actions.scorecard.uses, with: {results_file: "results.sarif", results_format: "sarif", publish_results: true}}]
	}
}
