package pipeline

workflows: "fuzzing": fuzzingWorkflow

fuzzingWorkflow: #Workflow & {
	name: "Fuzzing"
	about: """
		ClusterFuzzLite (Jazzer.js): the reader of workflows (shared/tools/src/lib/workflow-guards.ts) takes any text and must either
		read it or say it cannot. On a change to it, for five minutes on the changed code; weekly, for half an
		hour over all of it. The target and how to add one are in .clusterfuzzlite/.
		"""
	on: {
		pull_request:      intoDefaultBranch & {paths: ["shared/tools/src/lib/workflow-guards.ts", "shared/tools/fuzz/**", "shared/core/src/**", ".clusterfuzzlite/**", ".github/workflows/fuzzing.yml"]}
		schedule:          [{cron: "11 3 * * 4"}]
		workflow_dispatch: {}
	}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "fuzzing-${{ github.event.pull_request.number || github.sha }}"}
	jobs: fuzz: #Job & {
		timeoutMinutes: 45
		permissions:    {contents: "read", "security-events": "write"}
		steps: [
			harden,
			checkout,
			// The action accepts address, memory, undefined or coverage; the OSS-Fuzz compile script refuses every JavaScript
			// build except coverage or none. Only "coverage" passes both, and it changes nothing in a Jazzer.js bundle; the run
			// step, which fuzzes, takes "address" (the base runner ignores the sanitizer for JavaScript).
			#Use & {uses: actions.fuzzersBuild.uses, with: {language: "javascript", sanitizer: "coverage"}},
			#Use & {uses: actions.fuzzersRun.uses, with: {
				"github-token": "${{ github.token }}"
				sanitizer:      "address"
				mode:           "${{ github.event_name == 'pull_request' && 'code-change' || 'batch' }}"
				"fuzz-seconds": "${{ github.event_name == 'pull_request' && 300 || 1800 }}"
				"output-sarif": true
			}},
		]
	}
}
