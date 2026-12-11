package generated

import (
	"list"

	"cocreiamo.dev/monorepo/.github/pipeline"
)

// The actions that ask the API with the job's token and the budget of a pull request's run, for the contract
// test of the workflows (shared/tools/tests/tree/api-budget.test.ts).
generated: ".github/tools/src/generated/api-budget.ts": {
	from:    ".github/pipeline"
	format:  "ts-const"
	exports: "ciApiBudget"
	content: {
		actions: list.SortStrings([for _, a in pipeline.actions if a.githubApi {a.uses}])
		budget:  pipeline.pullRequestApiBudget
	}
}
