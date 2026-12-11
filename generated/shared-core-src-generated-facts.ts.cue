package generated

import (
	"list"

	"cocreiamo.dev/monorepo/.github/pipeline"
	"cocreiamo.dev/monorepo/shared/facts"
)

// The typed facts the TypeScript code imports: each file of shared/facts declares its own in `typed`
// beside its definition, so a new fact edits no line of this file.
generated: "shared/core/src/generated/facts.ts": {
	from:    "shared/facts"
	format:  "ts-const"
	exports: "facts"
	content: facts.typed & {
		// The workflows whose completed run on main is a deployment, which the DORA measures read: the apply of the
		// platform and the deploy of each Worker.
		deployWorkflows: list.Concat([["apply"], [for name, _ in pipeline.deployWorkflows {"deploy-\(name)"}]])
	}
}
