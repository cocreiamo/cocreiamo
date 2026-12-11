package generated

import "cocreiamo.dev/monorepo/.github/pipeline"

// Every workflow of .github/workflows that is generated, as each file of .github/pipeline declares it, as written.
_base: pipeline.workflows

// A workflow with a schedule also holds the job that tells its heartbeat and the job that reports its failure
// (requirements everyScheduledWorkflowTellsAHeartbeat, aFailedScheduledRunOpensOrUpdatesOneWorkRecord).
_workflows: {for name, w in _base {
	if w.on.schedule != _|_ && pipeline.watching[name] != _|_ {(name): (pipeline.#Watched & {"name": name, workflow: w, pipeline.watching[name]}).result}
	if w.on.schedule != _|_ && pipeline.watching[name] == _|_ {(name): (pipeline.#Watched & {"name": name, workflow: w}).result}
	if w.on.schedule == _|_ {(name): w}
}}

// What GitHub's own schema says of each, evaluated with the registry so a wrong value fails `cue vet`.
rendered: {for name, w in _workflows {(name): w.rendered}}

for name, w in _workflows {
	generated: ".github/workflows/\(name).yml": {
		from:    ".github/pipeline"
		format:  "yaml"
		about:   w.about
		pins:    pipeline.pins
		content: w.out
	}
}
