package pipeline

workflows: "dora": doraWorkflow

doraWorkflow: #Workflow & {
	name: "DORA measures"
	about: """
		Once a week reports the four DORA measures from the completed runs on main of the deploy workflows
		(requirement theFourDoraMeasuresAreReadFromThePipelineRuns), as an artifact of the run. The job holds
		only the default token, which reads actions and nothing else: no Environment, no App, nothing written.
		"""
	on:          {schedule: [{cron: "11 6 * * 1"}], workflow_dispatch: {}}
	permissions: {}
	concurrency: {group: "dora", cancelInProgress: false}
	accepts:     ["self-repository"]
	jobs: report: #Job & {
		name:           "Report the DORA measures"
		timeoutMinutes: 15
		permissions:    {actions: "read", contents: "read"}
		steps: [
			harden,
			checkout,
			installTools.root,
			#Run & {name: "Report", env: GH_TOKEN: "${{ github.token }}", run: "mise run //shared:metrics:report-dora -- --write dora.md"},
			#Use & {uses: actions.uploadArtifact.uses, with: {
				name:                "dora"
				path:                "dora.md"
				"if-no-files-found": "error"
				"retention-days":    7
			}},
		]
	}
}
