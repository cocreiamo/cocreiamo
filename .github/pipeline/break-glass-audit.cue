// The daily check of the break-glass of the owners.
package pipeline

import "cocreiamo.dev/monorepo/shared/facts"

workflows: "break-glass-audit": breakGlassAuditWorkflow

_breakGlassAuditOn: {
	if facts.breakGlass.audit == "on" {schedule: [{cron: "23 6 * * *"}], workflow_dispatch: {}}
	if facts.breakGlass.audit == "off" {workflow_dispatch: {}}
}

breakGlassAuditWorkflow: #Workflow & {
	name: "Break-glass audit"
	about: """
		Once a day every use of the break-glass of the owners in the last day (a bypass of the rule of a main
		branch, a branch rule overridden, a ruleset changed outside the pipeline, a grant of the cloud's access
		manager) becomes one work record through one pull request (requirement everyUseOfTheBreakGlassOpensAWorkRecord).
		The record names what and when, never who or why. The job that reads enters the Environment of the daily
		read of the audit log; the second holds the App that proposes updates and receives only the record.
		DISABLED while the fact breakGlass.audit is "off": only `workflow_dispatch`, until the bootstrap that
		creates the entitlement and the read of the audit view is applied.
		"""
	on:          _breakGlassAuditOn
	permissions: {}
	concurrency: {group: "break-glass-audit", cancelInProgress: false}
	accepts:     ["self-repository"]
	jobs: {
		read: #Job & {
			name:                     "Read the uses of the last day"
			runsOn:                   "ubuntu-26.04"
			timeoutMinutes:           10
			environment:              environmentOf."audit-archive"
			permissions:              {contents: "read", "id-token": "write"}
			defaultsWorkingDirectory: "infrastructure"
			outputs: found: "${{ steps.found.outputs.found }}"
			steps: [
				harden,
				checkout,
				installTools.infrastructure,
				#Use & {id: "auth", uses: actions.googleAuth.uses, with: {
					workload_identity_provider: "${{ vars.GOOGLE_WORKLOAD_IDENTITY_PROVIDER }}"
					service_account:            "${{ vars.GOOGLE_SERVICE_ACCOUNT }}"
					token_format:               "access_token"
				}},
				#Run & {
					id: "found"
					env: {
						GOOGLE_ACCESS_TOKEN: "${{ steps.auth.outputs.access_token }}"
						RUN:                 "${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}"
					}
					run: "mise run audit:check-break-glass -- ../work \"$RUN\""
				},
				#Use & {
					"if": "steps.found.outputs.found == 'true'"
					uses: actions.uploadArtifact.uses
					with: {name: "break-glass-record", path: "work/*-the-break-glass-of-the-owners-was-used.md", "retention-days": 1}
				},
			]
		}
		propose: #Job & {
			name:           "Open the record"
			needs:          ["read"]
			when:           "needs.read.outputs.found == 'true'"
			timeoutMinutes: 10
			environment:    environmentOf.updates
			permissions:    {contents: "read", "pull-requests": "read"}
			steps: [
				harden,
				checkout,
				#Use & {uses: actions.downloadArtifact.uses, with: {name: "break-glass-record", path: "work"}},
				_botToken,
				#Propose & {name: "Commit, signed, and open the pull request", with: {
					"add-paths": "work"
					branch:      "break-glass/used"
					"commit-message": """
						chore(work): record a use of the break-glass of the owners

						Authored-By: platform / break-glass-audit (none)
						"""
					title: "chore(work): record a use of the break-glass of the owners"
					body:  "The daily check of the break-glass found uses in the last day. The record names what and when; an owner writes in its Log whether each was a drill, an emergency or a misuse. The run is ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}."
				}},
			]
		}
	}
}
