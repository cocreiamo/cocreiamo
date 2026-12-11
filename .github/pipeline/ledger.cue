package pipeline

workflows: "ledger": ledgerWorkflow

ledgerWorkflow: #Workflow & {
	name: "Ledger"
	about: """
		Once a day the metering ledger receives the records of the day before, one file per producer, from
		the sources each producer reads (decision 2026-12-10-the-metering-ledger-starts-now); then the report
		of the month before is computed from the ledger alone, once. The bucket is under a lock without end and
		its token can only add: a record is never changed or deleted. Metadata only, never content.
		"""
	on:          {schedule: [{cron: "29 3 * * *"}], workflow_dispatch: {}}
	permissions: {}
	concurrency: {group: "ledger", cancelInProgress: false}
	accepts:     ["github-app", "self-repository"]
	jobs: record: #Job & {
		name:           "Record the day and report the month"
		runsOn:         "ubuntu-26.04"
		timeoutMinutes: 20
		// Main alone enters; the token of the bucket and of the analytics are secrets of this Environment, written by infrastructure/ledger.
		environment: environmentOf.ledger
		permissions: contents: "read"
		steps: [
			harden,
			checkout,
			// The usage of the organization is read with the App of the ledger, whose one permission is to read the organization's administration.
			#Use & {id: "token", uses: actions.createAppToken.uses, with: {
				"client-id":                              "${{ vars.LEDGER_APP_CLIENT_ID }}"
				"private-key":                            "${{ secrets.LEDGER_APP_PRIVATE_KEY }}"
				owner:                                    "${{ github.repository_owner }}"
				"permission-organization-administration": "read"
				"permission-actions":                     "read"
			}},
			installTools.root,
			#Run & {
				env: {
					GH_TOKEN:                   "${{ steps.token.outputs.token }}"
					GITHUB_ORGANIZATION:        "${{ github.repository_owner }}"
					R2_ACCOUNT_ID:              "${{ secrets.R2_ACCOUNT_ID }}"
					R2_ACCESS_KEY_ID:           "${{ secrets.R2_ACCESS_KEY_ID }}"
					R2_SECRET_ACCESS_KEY:       "${{ secrets.R2_SECRET_ACCESS_KEY }}"
					CLOUDFLARE_ANALYTICS_TOKEN: "${{ secrets.CLOUDFLARE_ANALYTICS_TOKEN }}"
					R2_BUCKET:                  "${{ vars.R2_BUCKET }}"
				}
				run: "mise run //shared:ledger:export-usage"
			},
			#Run & {
				env: {
					R2_ACCOUNT_ID:        "${{ secrets.R2_ACCOUNT_ID }}"
					R2_ACCESS_KEY_ID:     "${{ secrets.R2_ACCESS_KEY_ID }}"
					R2_SECRET_ACCESS_KEY: "${{ secrets.R2_SECRET_ACCESS_KEY }}"
					R2_BUCKET:            "${{ vars.R2_BUCKET }}"
				}
				run: "mise run //shared:ledger:report"
			},
		]
	}
}
