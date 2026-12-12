package pipeline

import "list"

workflows: "drift": driftWorkflow

driftWorkflow: #Workflow & {
	name: "Drift"
	about: """
		Once a day every unit is compared with the real resources (ADR 0010), and everything that exists
		with what the states hold (everyResourceThatExistsIsHeldOrDeclared). A difference, or a resource nothing declares, becomes a
		pull request that adds a problem report to work/ with the same summary a pull request of a
		change gets: addresses and actions, never a value (ADR 0008). The job that compares signs in as
		the identity that only reads and writes nothing to the repository; the second job holds the App
		that proposes updates, in the Environment only the default branch enters, and receives nothing
		but the summary.
		"""
	on:                       {schedule: [{cron: "17 4 * * *"}], workflow_dispatch: {}}
	permissions:              {}
	defaultsWorkingDirectory: #infrastructure
	concurrency:              {group: "drift", cancelInProgress: false}
	accepts:                  ["self-repository"]
	jobs: {
		drift: #Job & {
			name:           "Plan of every unit"
			runsOn:         _runnerOfPlatform
			timeoutMinutes: 10
			environment:    "plan"
			permissions:    {actions: "read", contents: "read", "id-token": "write"}
			outputs: {
				changes: "${{ steps.plan.outputs.changes }}"
				plan:    "${{ steps.plan.outcome }}"
				reality: "${{ steps.reality.outcome }}"
				summary: "${{ steps.summary.outputs.found }}"
				alarms:  "${{ steps.alarms.outputs.found }}"
			}
			steps: list.Concat([[
				harden,
				checkout,
				installTools.infrastructure,
			], _cloudSignIn, [_atlasSetup], [
				#Run & {id: "plan", run: "mise run pipeline:plan"},
				// What exists and no state holds: the plan above sees only what the code knows (everyResourceThatExistsIsHeldOrDeclared). It reads the
				// plans the step above wrote, so it runs after it even when a unit failed.
				#Run & {id: "reality", "if": "always()", run: "mise run pipeline:check-reality"},
				_planArtifact,
				#Run & {id: "summary", "if": "always()", run: "mise run //:pipeline:summarize -- found"},
				#Use & {
					"if": "always() && steps.summary.outputs.found == 'true'"
					uses: actions.uploadArtifact.uses
					with: {name: "drift-summary", path: "infrastructure/.cache/pipeline/summary.md", "include-hidden-files": true, "retention-days": 1}
				},
				// The public logs of the last runs are searched for a value that must never be public (ADR 0008): a
				// finding fails this run.
				#Run & {env: GH_TOKEN: "${{ github.token }}", run: "mise run pipeline:leak-check"},
				// Said only when the comparison ran to the end, with or without a difference: the heartbeat watches
				// that the check runs, not what it finds.
				#Run & {run: "mise run pipeline:heartbeat"},
				// The alarms that otherwise only send an e-mail, a heartbeat down or a budget threshold crossed,
				// become a work record like a difference (requirement aCostOrStatusAlarmBecomesAWorkRecord).
				#Run & {id: "alarms", "if": "always()", run: "mise run pipeline:fetch-alarms -- .cache/pipeline/alarms.md"},
				#Use & {
					"if": "always() && steps.alarms.outputs.found == 'true'"
					uses: actions.uploadArtifact.uses
					with: {name: "alarms", path: "infrastructure/.cache/pipeline/alarms.md", "include-hidden-files": true, "retention-days": 1}
				},
			]])
		}
		report: #Job & {
			name:  "Record the difference"
			needs: ["drift"]
			// A difference, or a comparison that failed after it wrote a summary: not a later step of the job
			// (the search of the logs), which says nothing of the resources.
			when:           "always() && needs.drift.outputs.summary == 'true' && (needs.drift.outputs.plan == 'failure' || needs.drift.outputs.reality == 'failure' || needs.drift.outputs.changes == 'true')"
			runsOn:         _runnerOfPlatform
			timeoutMinutes: 10
			// Entered only from main: the key of the App that opens pull requests is a secret of this Environment,
			// handed over by the pipeline (ADR 0016).
			environment: environmentOf.updates
			permissions: {contents: "read", "pull-requests": "read"}
			steps: [
				harden,
				checkout,
				installTools.infrastructure,
				#Use & {uses: actions.downloadArtifact.uses, with: {name: "drift-summary", path: "infrastructure/.cache/pipeline"}},
				#Use & {id: "token", uses: actions.createAppToken.uses, with: {
					"client-id":   "${{ vars.BOT_APP_CLIENT_ID }}"
					"private-key": "${{ secrets.BOT_APP_PRIVATE_KEY }}"
					owner:         "${{ github.repository_owner }}"
					// This repository alone, and only to write a branch and a pull request.
					repositories:               "cocreiamo"
					"permission-contents":      "write"
					"permission-pull-requests": "write"
				}},
				// One branch for every drift: the action opens the pull request or updates the open one. The task writes the record.
				#Run & {
					id: "record"
					env: {
						RUN: "${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}"
					}
					run: "mise run pipeline:drift-report -- .cache/pipeline/summary.md \"$RUN\""
				},
				#Use & {id: "pull-request", uses: actions.createPullRequest.uses, with: {
					token:          "${{ steps.token.outputs.token }}"
					"sign-commits": true
					"add-paths":    "infrastructure/work"
					branch:         "drift/open"
					"commit-message": """
						chore: record the drift seen on ${{ steps.record.outputs.day }}

						Authored-By: platform / drift-check (none)
						"""
					title: "chore: record the drift of the resources as a problem report"
					body: """
						The daily drift check found that the resources differ from the code. The record `${{ steps.record.outputs.record }}` holds the plan summary (addresses and actions only, ADR-0008); the run is ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}.

						While this pull request is open, the check updates it and opens no other. The record stays open until a plan of every unit reports no difference.
						"""
				}},
			]
		}
		alarms: #Job & {
			name:           "Record the alarms"
			needs:          ["drift"]
			when:           "always() && needs.drift.outputs.alarms == 'true'"
			runsOn:         _runnerOfPlatform
			timeoutMinutes: 10
			environment:    environmentOf.updates
			permissions:    {contents: "read", "pull-requests": "read"}
			steps: [
				harden,
				checkout,
				installTools.infrastructure,
				#Use & {uses: actions.downloadArtifact.uses, with: {name: "alarms", path: "infrastructure/.cache/pipeline"}},
				#Use & {id: "token", uses: actions.createAppToken.uses, with: {
					"client-id":                "${{ vars.BOT_APP_CLIENT_ID }}"
					"private-key":              "${{ secrets.BOT_APP_PRIVATE_KEY }}"
					owner:                      "${{ github.repository_owner }}"
					repositories:               "cocreiamo"
					"permission-contents":      "write"
					"permission-pull-requests": "write"
				}},
				// One branch for every alarm: the action opens the pull request or updates the open one. The task writes the record.
				#Run & {
					id: "record"
					env: {
						RUN: "${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}"
					}
					run: "mise run pipeline:drift-report -- --alarms .cache/pipeline/alarms.md \"$RUN\""
				},
				#Use & {id: "pull-request", uses: actions.createPullRequest.uses, with: {
					token:          "${{ steps.token.outputs.token }}"
					"sign-commits": true
					"add-paths":    "infrastructure/work"
					branch:         "alarm/open"
					"commit-message": """
						chore: record the alarms raised on ${{ steps.record.outputs.day }}

						Authored-By: platform / drift-check (none)
						"""
					title: "chore: record a cost or status alarm as a problem report"
					body: """
						The daily check read an alarm that otherwise only sends an e-mail: a heartbeat down or a budget threshold crossed. The record `${{ steps.record.outputs.record }}` names each one (shares of the budget, never an amount); the run is ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}.

						While this pull request is open, the check updates it and opens no other.
						"""
				}},
			]
		}
	}
}
