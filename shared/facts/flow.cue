// The flow of the work through the pull requests of each monorepo: what the daily measure reads and the
// targets it is judged against (decision 2026-12-11-flow-is-measured-daily-against-targets). The
// measure is computed by shared/tools/src/lib/flow.ts; the typed copy is generated into
// shared/core/src/generated/facts.ts.
package facts

#Queue: {
	// The merge queue of the repository: GitHub's own, or Trunk where the plan has no queue for a private repository.
	kind: "github" | "trunk"
	// The event and the branch prefix of the runs the queue starts.
	event:  "merge_group" | "pull_request"
	prefix: string & !=""
}

#FlowRepository: {
	owner: "cocreiamo"
	// The names of the check runs the main rule requires (infrastructure/source-control/rules.tf).
	required: [string & !="", ...string & !=""]
	queue:    #Queue
}

flow: {
	// The days a measure looks back over: a rolling window ending today.
	window_days: 7 & int & >0
	// At most this many queue runs are read per repository and per day; pull requests are read 50 at a time, the most GitHub allows with their check runs in one query.
	bound: 100 & int & >0
	// A read of the same day is answered from the cache of gh (`gh api --cache`).
	cache: "20h"
	targets: {
		lead_time_median_hours:      4
		wip_agent_pull_requests:     5
		first_pass_yield:            0.8
		queue_run_minutes:           5
		infrastructure_failure_rate: 0.02
	}
	// A target missed on this many consecutive days opens one work item.
	alarm_after_days: 2
	repositories: [string]: #FlowRepository
	repositories: {
		cocreiamo: {
			owner:    "cocreiamo"
			required: ["required"]
			queue:    {kind: "github", event: "merge_group", prefix: "gh-readonly-queue/"}
		}
		"cocreiamo-private": {
			owner:    "cocreiamo"
			required: ["check", "names"]
			queue:    {kind: "trunk", event: "pull_request", prefix: "trunk-merge/"}
		}
	}
}

// For the TypeScript code (shared/core/src/generated/facts.ts).
let _flow = flow
typed: flow: _flow
