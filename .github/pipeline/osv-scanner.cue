package pipeline

workflows: "osv-scanner": osvScannerWorkflow

osvScannerWorkflow: #Workflow & {
	name: "OSV scanner"
	about: """
		The lock files of the monorepo against the OSV database of known vulnerabilities, once a week on the
		default branch and when asked. The findings go to code scanning (requirement
		artefactsAndDependenciesAreScannedForKnownVulnerabilities); a finding fails the run, which is how the
		schedule says it found something. Third-party code is not scanned: only the lock files named here.
		"""
	on:          {schedule: [{cron: "41 5 * * 2"}], workflow_dispatch: {}}
	permissions: {}
	jobs: scan: #Job & {
		timeoutMinutes: 15
		permissions:    {contents: "read", "security-events": "write"}
		steps: [
			harden,
			checkout,
			#Use & {uses: actions.osvScanner.uses, with: "scan-args": "--format=sarif\n--output=results.sarif\n--lockfile=package-lock.json\n--lockfile=pnpm-lock.yaml"},
			#Use & {"if": "${{ !cancelled() }}", uses: actions.uploadSarif.uses, with: {sarif_file: "results.sarif", category: "osv-scanner"}},
		]
	}
}
