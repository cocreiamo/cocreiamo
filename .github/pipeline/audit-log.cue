package pipeline

workflows: "audit-log": auditLogWorkflow

auditLogWorkflow: #Workflow & {
	name: "Audit log"
	about: """
		Once a day the audit log of the edge platform account is read through its API with the token that
		only reads, and kept encrypted (requirement edgeAuditLogIsReadDailyThroughTheApi). The entries name
		people, so nothing of them is printed or kept in clear in a public place.
		"""
	on:                       {schedule: [{cron: "41 4 * * *"}], workflow_dispatch: {}}
	permissions:              {}
	defaultsWorkingDirectory: "infrastructure"
	concurrency:              {group: "audit-log", cancelInProgress: false}
	accepts:                  ["self-repository"]
	jobs: edge: #Job & {
		name:           "Read the audit log of the edge platform"
		runsOn:         "ubuntu-26.04"
		timeoutMinutes: 10
		// Main alone enters; its identity is the only writer of the archive.
		environment: environmentOf."audit-archive"
		permissions: {contents: "read", "id-token": "write"}
		steps: [
			harden,
			checkout,
			installTools.infrastructure,
			#Use & {uses: actions.googleAuth.uses, with: {workload_identity_provider: "${{ vars.GOOGLE_WORKLOAD_IDENTITY_PROVIDER }}", service_account: "${{ vars.GOOGLE_SERVICE_ACCOUNT }}"}},
			// The encrypted log goes only to the archive of 400 days: no artifact keeps a second copy.
			#Run & {run: "mise run audit:fetch-edge-log"},
		]
	}
}
