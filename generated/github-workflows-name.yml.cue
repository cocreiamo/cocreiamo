package generated

import "cocreiamo.dev/monorepo/.github/pipeline"

// Every workflow of .github/workflows that is generated, as each file of .github/pipeline declares it.
_workflows: pipeline.workflows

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
