package pipeline

workflows: "codeql": codeqlWorkflow

codeqlWorkflow: #Workflow & {
	name:        "CodeQL"
	about:       "CodeQL over the languages of the monorepo, on a change, on main and weekly."
	on:          {pull_request: intoDefaultBranch, merge_group: {}, push: branches: ["main"], schedule: [{cron: "17 4 * * 1"}]}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "codeql-${{ github.event.pull_request.number || github.sha }}"}
	jobs: analyze: #Job & {
		timeoutMinutes: 60
		permissions:    {contents: "read", "security-events": "write"}
		strategy:       {matrix: language: ["actions", "javascript-typescript"]}
		steps: [
			harden,
			checkout,
			#Use & {uses: actions.codeqlInit.uses, with: {languages: "${{ matrix.language }}", "build-mode": "none", config: "paths-ignore:\n  - third_party\n"}},
			#Use & {uses: actions.codeqlAnalyze.uses, with: category: "/language:${{ matrix.language }}"},
		]
	}
}
