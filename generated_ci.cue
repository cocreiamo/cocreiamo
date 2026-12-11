// The workflows of this repository that are written from CUE. The lane of CI, services/ and www/
// adds its entries here and no other file of this directory (see generated.cue).
package monorepo

import (
	"list"
	"cocreiamo.dev/monorepo/.github/pipeline"
	"cocreiamo.dev/monorepo/services"
)

// Every workflow of .github/workflows that is generated, by its file name without the extension, as written.
_base: {
	"scheduled-failure":   pipeline.scheduledFailureWorkflow
	heartbeat:             pipeline.heartbeatWorkflow
	"restore-drill":       pipeline.restoreDrillWorkflow
	dora:                  pipeline.doraWorkflow
	"break-glass-audit":   pipeline.breakGlassAuditWorkflow
	"www-preview":         pipeline.wwwPreviewWorkflow
	"www-preview-publish": pipeline.wwwPreviewPublishWorkflow
	"pull-request":        pipeline.pullRequestWorkflow
	labeler:               pipeline.labelerWorkflow
	scorecard:             pipeline.scorecardWorkflow
	codeql:                pipeline.codeqlWorkflow
	"osv-scanner":         pipeline.osvScannerWorkflow
	fuzzing:               pipeline.fuzzingWorkflow
	trivy:                 pipeline.trivyWorkflow
	zap:                   pipeline.zapWorkflow
	interfaces:            pipeline.interfacesWorkflow
	check:                 pipeline.checkWorkflow
	ci:                    pipeline.ciWorkflow
	coverage:              pipeline.coverageWorkflow
	weekly:                pipeline.weeklyWorkflow
	"www-site":            pipeline.wwwSiteWorkflow
	backup:                pipeline.backupWorkflow
	mirror:                pipeline.mirrorWorkflow
	updates:               pipeline.updatesWorkflow
	readiness:             pipeline.readinessWorkflow
	"audit-log":           pipeline.auditLogWorkflow
	promote:               pipeline.promoteWorkflow
	plan:                  pipeline.planWorkflow
	apply:                 pipeline.applyWorkflow
	drift:                 pipeline.driftWorkflow
	publish:               pipeline.publishWorkflow
	due:                   pipeline.dueWorkflow
	review:                pipeline.reviewWorkflow
	"metrics-series":      pipeline.metricsSeriesWorkflow
	for name, w in pipeline.deployWorkflows {"deploy-\(name)": w}
}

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

// The configuration of each Worker, written from services/workers.cue: its bindings, buckets, routes and
// hostnames are facts, not text kept in step by hand.
for name, w in services.workers {
	generated: "services/\(name)/wrangler.jsonc": {
		from:    "services/workers.cue"
		format:  "json"
		content: w.wrangler
	}
}

// What the typed commands of the workflows know of the Workers: where each lives, what a smoke test asks,
// and the public audiences a scan targets.
generated: ".github/tools/src/generated/workers.ts": {
	from:    "services/workers.cue"
	format:  "ts-const"
	exports: "platform"
	content: {
		workers:   {for name, w in services.workers {(name): {"name": w.name, folder: w.folder, environment: w.environment, smokeUrl: w.smokeUrl}}}
		audiences: services.audiences
	}
}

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

// The inputs and secrets of the two reusable workflows of the previews, for the contract test that compares them with
// the files (written by hand like site.yml).
generated: ".github/tools/src/generated/preview.ts": {
	from:    ".github/pipeline"
	format:  "ts-const"
	exports: "previewWorkflows"
	content: [for r in [pipeline.previewBuildReusable, pipeline.previewPublishReusable] {
		file:    r.file
		inputs:  {for k, v in r.inputs {(k): {type: v.type, required: v.required, if v.default != _|_ {default: v.default}}}}
		secrets: r.secrets.names
	}]
}

// What zizmor is told to accept in a file, and why: it is the design and not a mistake (the reason of each is
// in the `about` of the file that asks), so it is read beside the rule and nowhere else.
generated: ".github/zizmor.yml": {
	from:   ".github/pipeline"
	format: "yaml"
	about: """
		The findings of zizmor that the generated workflows accept, each asked for by the workflow's `accepts`.
		self-repository: the reusable workflow or the composite action is the one of this same commit, which is the code under review.
		secrets-inherit: the secrets of an Environment reach a reusable workflow only through inherit; the called job reads only those of its Environment.
		github-app: a backup must reach every repository of the installation, with read-only permissions.
		dangerous-triggers: a workflow_run workflow is the file of the default branch and treats the artifact it downloads as data (ADR 0002 of services/sites).
		"""
	pins: {}
	content: rules: {
		for rule in ["self-repository", "secrets-inherit", "github-app", "dangerous-triggers"] {
			(rule): ignore: [for name, w in _workflows if list.Contains(w.accepts, rule) || (_base[name].on.schedule != _|_ && list.Contains(["self-repository", "secrets-inherit"], rule)) {"\(name).yml"}]
		}
	}
}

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
