package pipeline

workflows: "interfaces": interfacesWorkflow

interfacesWorkflow: #Workflow & {
	name: "Interfaces"
	about: """
		Every provider's contract tests against the consumers the map of interfaces declares, across the folders,
		once a day on the default branch and when asked (requirement
		theContractTestsOfEveryProviderRunAgainstItsConsumers). A pull request runs the tests of the folders it
		touches; this run catches a boundary broken by a change on the other side. A failure fails the run, which
		is how the schedule says it found something. The golden path is
		architecture/runbooks/declaring-and-testing-boundaries.md.
		"""
	on:          {schedule: [{cron: "17 4 * * *"}], workflow_dispatch: {}}
	permissions: {}
	accepts:     ["self-repository"]
	jobs: contracts: #Job & {
		timeoutMinutes: 20
		permissions: contents: "read"
		steps: [
			harden,
			checkout,
			installTools.root,
			// The infrastructure's own tools: its contract tests are the tests of its units.
			installTools.infrastructure,
			#Run & {run: "mise run //:typed:install"},
			#Run & {run: "mise run interfaces:test"},
		]
	}
}
