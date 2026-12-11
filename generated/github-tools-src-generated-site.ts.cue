package generated

import "cocreiamo.dev/monorepo/.github/pipeline"

// The inputs of the reusable workflow of the sites, for the contract test that compares them with the file
// (.github/workflows/site.yml is not generated: it runs in repositories that have no task runner).
generated: ".github/tools/src/generated/site.ts": {
	from:    ".github/pipeline"
	format:  "ts-const"
	exports: "siteWorkflow"
	content: {
		file:    pipeline.siteReusable.file
		inputs:  {for k, v in pipeline.siteReusable.inputs {(k): {type: v.type, required: v.required, if v.default != _|_ {default: v.default}}}}
		secrets: pipeline.siteReusable.secrets.names
	}
}
