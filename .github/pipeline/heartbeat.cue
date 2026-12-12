package pipeline

import (
	"list"

	"cocreiamo.dev/monorepo/shared/ci"
	"cocreiamo.dev/monorepo/shared/facts"
)

_heartbeatDownloads: #Downloads & {scope: "heartbeat"}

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
