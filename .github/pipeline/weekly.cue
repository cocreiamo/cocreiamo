package pipeline

workflows: "weekly": weeklyWorkflow

weeklyWorkflow: #Workflow & {
	name: "Weekly"
	about: """
		The checks whose answer changes without a commit: links to the outside and newly disclosed
		vulnerabilities, work branches older than their limit and the time the commit moment takes
		(requirements linksInDocumentsResolve, artefactsAndDependenciesAreScannedForKnownVulnerabilities,
		workBranchesAreShortLived and criticalPathOfTheCommitMomentWithinBudget).
		"""
	on:          {schedule: [{cron: "23 5 * * 1"}], workflow_dispatch: {}}
	permissions: {}
	accepts:     ["self-repository"]
	jobs: {
		links:           #Check & {with: {folder: ".", task: "links:check-external", "timeout-minutes": 20}}
		vulnerabilities: #Check & {with: {folder: ".", task: "vulnerabilities:scan", "timeout-minutes": 15}}
		"critical-path": #Check & {with: {folder: ".", task: "ci:check-critical-path", "timeout-minutes": 10}}
		branches:        #Check & {with: {folder: ".", task: "branches:check-age", "timeout-minutes": 10}}
	}
}
