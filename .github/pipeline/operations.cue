// The reporting every scheduled workflow carries, and the workflows of the operations: the report of a failed
// scheduled run, the heartbeat of a scheduled run that went well, the restore drill of the backup, the DORA
// measures, the audit of the break-glass of the owners.
package pipeline

import (
	"list"

	"cocreiamo.dev/monorepo/shared/ci"
)

_readRun: {actions: "read", contents: "read", "pull-requests": "read"}

scheduledFailureReusable: ci.#Reusable & {
	file:   ".github/workflows/scheduled-failure.yml"
	inputs: {}
	secrets: {from: "environment", names: ["BOT_APP_PRIVATE_KEY"]}
}

scheduledFailureWorkflow: #Workflow & {
	reusable: scheduledFailureReusable
	name:     "Scheduled failure"
	about: """
		The one place where a failed scheduled run is told to someone: a work record in a pull request, one
		per workflow, updated while it is open (requirement aFailedScheduledRunOpensOrUpdatesOneWorkRecord).
		Every workflow with a schedule calls this one from a job that waits for its other jobs. The key of the
		App that proposes updates is a secret of the Environment `updates`, which only the default branch
		enters, where a schedule runs.
		"""
	on:          {}
	permissions: {}
	accepts: ["self-repository"]
	jobs: record: #Job & {
		name:           "Record the failed run"
		runsOn:         "ubuntu-26.04"
		timeoutMinutes: 10
		environment:    environmentOf.updates
		concurrency: {group: "scheduled-failure-${{ github.workflow }}", cancelInProgress: false}
		permissions: _readRun
		steps: [
			harden,
			checkout,
			installTools.root,
			_botToken,
			#Run & {id: "record", env: {GH_TOKEN: "${{ github.token }}", DEFAULT_BRANCH: "${{ github.event.repository.default_branch }}"}, run: "mise run //:scheduled-failure:record"},
			#Propose & {with: {
				"add-paths":      "work"
				branch:           "${{ steps.record.outputs.branch }}"
				"commit-message": "${{ steps.record.outputs.title }}\n\nAuthored-By: platform / scheduled-run-report (none)\n"
				title:            "${{ steps.record.outputs.title }}"
				body: """
					A scheduled run of the workflow `${{ github.workflow }}` failed: ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}. The record `${{ steps.record.outputs.record }}` says which jobs and steps failed.
					While this pull request is open, a later failure of the workflow updates it and opens no other.

					"""
			}},
		]
	}
}

heartbeatReusable: ci.#Reusable & {
	file: ".github/workflows/heartbeat.yml"
	inputs: check: {type: "string", description: "The name of the workflow, as its check is named in infrastructure/monitoring/", required: true}
	secrets: {from: "environment", names: ["HEARTBEAT_URLS"]}
}

heartbeatWorkflow: #Workflow & {
	reusable: heartbeatReusable
	name:     "Heartbeat"
	about: """
		The one place where a scheduled workflow says it has run to the end: something outside GitHub expects
		the ping at the time of the schedule and tells the maintainer when it does not come, as when the
		platform has disabled the schedule (requirement everyScheduledWorkflowTellsAHeartbeat). The
		addresses are a secret of the Environment `updates`; the checks are declared in
		infrastructure/monitoring/.
		"""
	on:          {}
	permissions: {}
	jobs: ping: #Job & {
		name:           "Ping the heartbeat"
		runsOn:         "ubuntu-26.04"
		timeoutMinutes: 5
		environment:    environmentOf.updates
		permissions: contents: "read"
		steps: [
			harden,
			checkout,
			installTools.root,
			#Run & {env: {HEARTBEAT_URLS: "${{ secrets.HEARTBEAT_URLS }}", CHECK: "${{ inputs.check }}"}, run: "mise run //:heartbeat:ping -- \"$CHECK\""},
		]
	}
}

// The jobs every workflow with a schedule gets: the heartbeat of a run that went well, and the report of a
// run that failed. The other jobs of the workflow are the ones it had; each of these waits for all of them.
#Watched: {
	name:     string
	workflow: #Workflow
	// A workflow that tells its own heartbeat (drift: a step of its job) takes no job for it.
	ownHeartbeat: bool | *false
	// What makes the report run, when it is not any failed job.
	failedWhen: string | *"contains(needs.*.result, 'failure')"
	let _others = [for k, _ in workflow.jobs {k}]
	let _beats = [if !ownHeartbeat {"heartbeat"}]
	result: workflow & {
		jobs: {
			if !ownHeartbeat {
				heartbeat: #Call & {
					reusable:    heartbeatReusable
					needs:       _others
					when:        "${{ always() && github.event_name == 'schedule' && contains(needs.*.result, 'success') && !contains(needs.*.result, 'failure') && !contains(needs.*.result, 'cancelled') }}"
					permissions: contents: "read"
					with: check: name
				}
			}
			"failed-run": #Call & {
				reusable:    scheduledFailureReusable
				needs:       list.Concat([_others, _beats])
				when:        "${{ always() && github.event_name == 'schedule' && \(failedWhen) }}"
				permissions: _readRun
			}
		}
	}
}

// What differs from the rule, by workflow: drift tells its own heartbeat from a step of its job, and reports
// only a failure that wrote no summary of a difference (it opens its own record for that).
watching: [string]: {...}
watching: {
	drift: {
		ownHeartbeat: true
		failedWhen:   "((needs.drift.result == 'failure' && needs.drift.outputs.summary != 'true') || needs.report.result == 'failure')"
	}
}

restoreDrillWorkflow: #Workflow & {
	name: "Restore drill"
	about: """
		Once a week the latest stored backup of the organization is downloaded from R2 with a token that only
		reads, opened with the age identity that the job reads from Secret Manager by federation (no key file of
		the service account exists), and checked by the task of the nightly backup. The identity lives in a
		private directory of the runner's temp and is removed when the step ends. The Environment is entered
		only from the main branch (requirement theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes). A failed
		drill is reported by the job every scheduled workflow holds.
		"""
	on:          {schedule: [{cron: "41 5 * * 1"}], workflow_dispatch: {}}
	permissions: {}
	concurrency: {group: "restore-drill", cancelInProgress: false}
	accepts:     ["self-repository"]
	jobs: drill: #Job & {
		name:           "Restore the latest backup"
		runsOn:         "ubuntu-24.04"
		timeoutMinutes: 60
		environment:    "restore-drill"
		permissions: {contents: "read", "id-token": "write"}
		steps: [
			harden,
			checkout,
			installTools.root,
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
					RUNNER_TEMP:          "${{ runner.temp }}"
					R2_ACCOUNT_ID:        "${{ secrets.R2_ACCOUNT_ID }}"
					R2_ACCESS_KEY_ID:     "${{ secrets.R2_ACCESS_KEY_ID }}"
					R2_SECRET_ACCESS_KEY: "${{ secrets.R2_SECRET_ACCESS_KEY }}"
					R2_BUCKET:            "${{ vars.R2_BUCKET }}"
				}
				run: "mise run //shared:github:restore-drill"
			},
		]
	}
}

doraWorkflow: #Workflow & {
	name: "DORA"
	about: """
		The four DORA measures per week, read from the deploy runs and the merged pull requests of this
		repository (requirement theFourDoraMeasuresAreReadFromThePipelineRuns), written to a report that the job
		keeps as an artifact and shows in its summary. The job holds only the default token with read rights: no
		Environment, no App; committing the report back would need the App of the Environment `updates`, so that
		step is not here. Weekly on Monday; enabled by the founder's decision of 2026-12-09 because it needs no
		new key.
		"""
	on:          {schedule: [{cron: "11 6 * * 1"}], workflow_dispatch: {}}
	permissions: {}
	concurrency: {group: "dora", cancelInProgress: false}
	accepts:     ["self-repository"]
	jobs: report: #Job & {
		name:           "DORA measures"
		runsOn:         _runnerOfPlatform
		timeoutMinutes: 15
		permissions:    _readRun
		steps: [
			harden,
			_fullCheckout,
			installTools.root,
			#Run & {name: "Report", env: GH_TOKEN: "${{ github.token }}", run: "mise run //shared:metrics:report-dora -- --write dora.md"},
			#Run & {name: "Show", run: "mise run //:pipeline:summarize -- append dora.md"},
			#Use & {uses: actions.uploadArtifact.uses, with: {name: "dora", path: "dora.md", "if-no-files-found": "error", "retention-days": 7}},
		]
	}
}
