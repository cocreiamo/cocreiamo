// What every workflow with a schedule carries beside its own jobs: the report of a failed scheduled run, and
// the heartbeat of a scheduled run that went well, so that a schedule that stops is noticed outside GitHub.
package pipeline

import (
	"list"

	"cocreiamo.dev/monorepo/shared/ci"
	"cocreiamo.dev/monorepo/shared/facts"
)

_readRun: {actions: "read", contents: "read", "pull-requests": "read"}

_recordDownloads:    #Downloads & {scope: "scheduled-failure"}
_heartbeatDownloads: #Downloads & {scope: "heartbeat"}

scheduledFailureReusable: ci.#Reusable & {
	file:    ".github/workflows/scheduled-failure.yml"
	inputs:  {}
	secrets: {from: "environment", names: ["BOT_APP_PRIVATE_KEY"]}
}

workflows: "scheduled-failure": scheduledFailureWorkflow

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
	accepts:     ["self-repository"]
	jobs: record: #Job & {
		name:           "Record the failed run"
		when:           "github.ref_name == github.event.repository.default_branch"
		runsOn:         "ubuntu-26.04"
		timeoutMinutes: 10
		environment:    environmentOf.updates
		concurrency:    {group: "scheduled-failure-${{ github.workflow }}", cancelInProgress: false}
		permissions:    _readRun
		steps: list.Concat([[
			harden,
			checkout,
			installTools.root,
		], _recordDownloads.restore, [
			_botToken,
			#Run & {id: "record", env: {GH_TOKEN: "${{ github.token }}", DEFAULT_BRANCH: "${{ github.event.repository.default_branch }}"}, run: "mise run //:scheduled-failure:report"},
			#Propose & {
				with: {
					"add-paths":      "work"
					branch:           "${{ steps.record.outputs.branch }}"
					"commit-message": "${{ steps.record.outputs.title }}\n\nAuthored-By: platform / scheduled-run-report (none)\n"
					title:            "${{ steps.record.outputs.title }}"
					body: """
						A scheduled run of the workflow `${{ github.workflow }}` failed: ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}. The record `${{ steps.record.outputs.record }}` says which jobs and steps failed.
						While this pull request is open, a later failure of the workflow updates it and opens no other.

						"""
				}
			},
		], _recordDownloads.save])
	}
}

heartbeatReusable: ci.#Reusable & {
	file: ".github/workflows/heartbeat.yml"
	inputs: check: {type: "string", description: "The name of the workflow, as its check is named in infrastructure/monitoring/", required: true}
	secrets: {from: "environment", names: facts.secretSets.heartbeat}
}

workflows: "heartbeat": heartbeatWorkflow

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
	accepts:     ["self-repository"]
	jobs: ping: #Job & {
		name:           "Ping the heartbeat"
		when:           "github.ref_name == github.event.repository.default_branch"
		runsOn:         "ubuntu-26.04"
		timeoutMinutes: 5
		environment:    environmentOf.updates
		permissions: contents: "read"
		steps: list.Concat([[
			harden,
			checkout,
			installTools.root,
		], _heartbeatDownloads.restore, [
			#Run & {env: secretEnv.heartbeat & {CHECK: "${{ inputs.check }}"}, run: "mise run //:heartbeat:post -- \"$CHECK\""},
		], _heartbeatDownloads.save])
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
					reusable: heartbeatReusable
					needs:    _others
					when:     "${{ always() && (\(fullRun)) && github.event_name == 'schedule' && contains(needs.*.result, 'success') && !contains(needs.*.result, 'failure') && !contains(needs.*.result, 'cancelled') }}"
					permissions: contents: "read"
					with: check:           name
				}
			}
			"failed-run": #Call & {
				reusable:    scheduledFailureReusable
				needs:       list.Concat([_others, _beats])
				when:        "${{ always() && (\(fullRun)) && github.event_name == 'schedule' && \(failedWhen) }}"
				permissions: _readRun
			}
		}
	}
}

// What differs from the rule, by workflow: drift tells its own heartbeat from a step of its job, and reports
// only a failure that wrote no summary of a difference (it opens its own record for that), or a failure of the jobs
// that record a difference or an alarm.
watching: [string]: {...}
watching: {
	drift: {
		ownHeartbeat: true
		failedWhen:   "((needs.drift.result == 'failure' && needs.drift.outputs.summary != 'true') || needs.report.result == 'failure' || needs.alarms.result == 'failure')"
	}
}
