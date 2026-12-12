// What every workflow with a schedule carries beside its own jobs: the report of a failed scheduled run, and
// the heartbeat of a scheduled run that went well, so that a schedule that stops is noticed outside GitHub.
package pipeline

import "list"

_readRun: {actions: "read", contents: "read", "pull-requests": "read"}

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
