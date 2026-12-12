package pipeline

workflows: "coverage": coverageWorkflow

coverageWorkflow: #Workflow & {
	name: "Coverage"
	about: """
		The slow measurements of statement coverage, each in a job of its own so that no folder check carries
		them (requirements statementCoverageHasAFloor and coverageFloorsFollowTheMeasure). Each task fails below
		the floor of its folder and when the measure is more than a point above it. The Workers measure inside
		their own check; www and releases hold no code that a coverage tool can measure.
		"""
	on:          {push: branches: ["main"], workflow_dispatch: {}}
	permissions: {}
	concurrency: {group: "coverage-${{ github.sha }}", cancelInProgress: false}
	accepts:     ["self-repository"]
	jobs: {
		shared:         #Check & {with: {folder: "shared", task: "test-coverage", "timeout-minutes": 30}}
		infrastructure: #Check & {with: {folder: "infrastructure", task: "test-coverage", "timeout-minutes": 20}}
		architecture:   #Check & {with: {folder: "architecture", task: "test-coverage", "timeout-minutes": 10}}
	}
}
