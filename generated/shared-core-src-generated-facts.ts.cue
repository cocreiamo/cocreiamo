package generated

import "cocreiamo.dev/monorepo/shared/facts"

// The typed facts the TypeScript code imports: each file of shared/facts declares its own in `typed`
// beside its definition, so a new fact edits no line of this file.
generated: "shared/core/src/generated/facts.ts": {
	from:    "shared/facts"
	format:  "ts-const"
	exports: "facts"
	content: facts.typed
}
