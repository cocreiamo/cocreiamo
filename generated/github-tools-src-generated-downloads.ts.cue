package generated

import "cocreiamo.dev/monorepo/.github/pipeline"

// What the jobs of CI download and which jobs a stacked pull request runs, for the contract tests of the workflows
// (shared/tools/tests/tree/ci-downloads.test.ts).
generated: ".github/tools/src/generated/downloads.ts": {
	from:    ".github/pipeline"
	format:  "ts-const"
	exports: "ciDownloads"
	content: {
		downloads:     {for name, d in pipeline.downloads {(name): {tools: d.tools, path: d.path, githubApi: d.githubApi}}}
		defaultBranch: pipeline.defaultBranch
		fullRun:       pipeline.fullRun
		stacked:       pipeline.stacked
	}
}
