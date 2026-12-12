// The weekly restore drill of the backups of the organization.
package pipeline

import (
	"list"

	"cocreiamo.dev/monorepo/shared/facts"
)

_drillDownloads:  #Downloads & {scope: "restore-drill"}
_reportDownloads: #Downloads & {scope: "restore-drill-report"}

workflows: "restore-drill": restoreDrillWorkflow

// The drill is switched by the fact `backupIdentity.drill` (shared/facts/backups.cue): off, it runs only by
// hand, until the founder has applied the bootstrap that creates its identity.
_restoreDrillOn: {
	if facts.backupIdentity.drill == "on" {schedule: [{cron: "41 5 * * 1"}], workflow_dispatch: {}}
	if facts.backupIdentity.drill == "off" {workflow_dispatch: {}}
}

restoreDrillWorkflow: #Workflow & {
	name: "Restore drill"
	about: """
		Once a week the latest stored backup of the organization is downloaded from R2 with a token that only
		reads, opened with the age identity that the job reads from Secret Manager by federation (no key of a
		service account exists), checked as the nightly backup is, and the identity is removed whatever happens
		(requirement theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes). A failure becomes one work item
		in one pull request (requirement aFailedRestoreDrillIsRecordedAsAWorkItem). Both jobs enter Environments
		that only the main branch enters. DISABLED while the fact backupIdentity.drill is "off": only
		`workflow_dispatch`, until the identity of the drill exists.
		"""
	on:          _restoreDrillOn
	permissions: {}
	concurrency: {group: "restore-drill", cancelInProgress: false}
	accepts:     ["self-repository"]
	jobs: {
		drill: #Job & {
			name:           "Restore the latest backup"
			timeoutMinutes: 60
			environment:    environmentOf."restore-drill"
			permissions: {contents: "read", "id-token": "write"}
			steps: list.Concat([[
				harden,
				checkout,
				installTools.root,
			], _drillDownloads.restore, [
				// The token of the federated identity lasts minutes; no credentials file is written.
				#Use & {id: "auth", uses: actions.googleAuth.uses, with: {
					workload_identity_provider: "${{ vars.GOOGLE_WORKLOAD_IDENTITY_PROVIDER }}"
					service_account:            "${{ vars.GOOGLE_SERVICE_ACCOUNT }}"
					token_format:               "access_token"
					create_credentials_file:    false
				}},
				#Run & {
					env: {
						GOOGLE_ACCESS_TOKEN:  "${{ steps.auth.outputs.access_token }}"
						R2_ACCOUNT_ID:        "${{ secrets.R2_ACCOUNT_ID }}"
						R2_ACCESS_KEY_ID:     "${{ secrets.R2_ACCESS_KEY_ID }}"
						R2_SECRET_ACCESS_KEY: "${{ secrets.R2_SECRET_ACCESS_KEY }}"
						R2_BUCKET:            "${{ vars.R2_BUCKET }}"
					}
					run: "mise run //shared:github:check-restore-drill"
				},
			], _drillDownloads.save])
		}
		report: #Job & {
			name:           "Record the failure"
			needs:          ["drill"]
			when:           "always() && needs.drill.result == 'failure'"
			timeoutMinutes: 10
			environment:    environmentOf.updates
			permissions: {contents: "read", "pull-requests": "read"}
			steps: list.Concat([[
				harden,
				_fullCheckout,
				installTools.root,
			], _reportDownloads.restore, [
				// The record the open pull request holds is brought in, so a later failure adds to its Log.
				#Run & {name: "Take the record of the open pull request", env: {BRANCH: "restore-drill/open", TAKE: "work"}, run: "mise run //:pull-request:fetch"},
				#Run & {
					id: "record"
					env: RUN: "${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}"
					run: "mise run //:restore-drill:report -- \"$RUN\""
				},
				_botToken,
				#Propose & {name: "Commit, signed, and open or update the pull request", with: {
					"add-paths": "work"
					branch:      "restore-drill/open"
					"commit-message": """
						chore(work): record the failure of the restore drill of ${{ steps.record.outputs.day }}

						Authored-By: platform / restore-drill (none)
						"""
					title: "chore(work): record the failure of the weekly restore drill"
					body: """
						The weekly restore drill could not open and check the latest stored backup. The record `${{ steps.record.outputs.record }}` names it; the run is ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}.

						While this pull request is open, the drill updates it and opens no other.
						"""
				}},
			], _reportDownloads.save])
		}
	}
}
