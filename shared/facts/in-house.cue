// Every in-house component of the monorepo: each typed command (a file of a bin/ folder) and each
// Worker. A component is built only when no adopted tool, official schema, maintained open-source
// tool or named pattern fits; the entry says what was considered and the verdict
// (shared/skills/adopting-before-building/SKILL.md). The contract test
// shared/tools/tests/tree/in-house.test.ts fails on a component with no entry, an entry that points at
// nothing, and an entry under review past its next_check.
package facts

#Alternative: {
	name: string & !=""
	// The documentation page read, and the day it was read.
	url:  =~"^https://"
	read: =~"^[0-9]{4}-[0-9]{2}-[0-9]{2}$"
}

#Role: "platform" | "product"

#Common: {
	purpose:      string & !=""
	owner_role:   #Role
	alternatives: [...#Alternative]
	// Open, so each verdict adds its own fields.
	...
}

// Built: nothing considered fits; the reason says why, and a port with one thin adapter is preferred.
#Built: {
	#Common
	verdict:      "build"
	reason:       string & !=""
	alternatives: [#Alternative, ...#Alternative]
}

// To be replaced by the adopted tool; the component is removed when the replacement lands.
#Adopted: {
	#Common
	verdict:      "adopt"
	replaced_by:  string & !=""
	alternatives: [#Alternative, ...#Alternative]
}

// Not yet judged. The date is the last day the entry may stay under review (the census of
// 2027-01-10 at the latest).
#UnderReview: {
	#Common
	verdict:    "under-review"
	next_check: =~"^[0-9]{4}-[0-9]{2}-[0-9]{2}$" & <="2027-01-10"
}

#Entry: #Built | #Adopted | #UnderReview

// The key is the path of the entry point from the root of the monorepo.
inHouse: [=~"^[a-z0-9._/-]+$"]: #Entry

_seed: #UnderReview & {
	owner_role: "platform"
	next_check: "2027-01-10"
}

inHouse: {
	".github/tools/src/bin/ci-cache-key.ts":                   _seed & {purpose: "The typed command ci-cache-key of .github/tools; purpose to be written by the census"}
	".github/tools/src/bin/ci-run-task.ts":                    _seed & {purpose: "The typed command ci-run-task of .github/tools; purpose to be written by the census"}
	".github/tools/src/bin/ci-stop-bazel.ts":                  _seed & {purpose: "The typed command ci-stop-bazel of .github/tools; purpose to be written by the census"}
	".github/tools/src/bin/pipeline-comment.ts":               _seed & {purpose: "The typed command pipeline-comment of .github/tools; purpose to be written by the census"}
	".github/tools/src/bin/pipeline-handover.ts":              _seed & {purpose: "The typed command pipeline-handover of .github/tools; purpose to be written by the census"}
	".github/tools/src/bin/pipeline-summary.ts":               _seed & {purpose: "The typed command pipeline-summary of .github/tools; purpose to be written by the census"}
	".github/tools/src/bin/pull-request-adopt.ts":             _seed & {purpose: "The typed command pull-request-adopt of .github/tools; purpose to be written by the census"}
	".github/tools/src/bin/release-copy.ts":                   _seed & {purpose: "The typed command release-copy of .github/tools; purpose to be written by the census"}
	".github/tools/src/bin/release-describe.ts":               _seed & {purpose: "The typed command release-describe of .github/tools; purpose to be written by the census"}
	".github/tools/src/bin/release-sign.ts":                   _seed & {purpose: "The typed command release-sign of .github/tools; purpose to be written by the census"}
	".github/tools/src/bin/trivy-scan.ts":                     _seed & {purpose: "The typed command trivy-scan of .github/tools; purpose to be written by the census"}
	".github/tools/src/bin/worker-deploy.ts":                  _seed & {purpose: "The typed command worker-deploy of .github/tools; purpose to be written by the census"}
	".github/tools/src/bin/worker-rollback.ts":                _seed & {purpose: "The typed command worker-rollback of .github/tools; purpose to be written by the census"}
	".github/tools/src/bin/worker-smoke.ts":                   _seed & {purpose: "The typed command worker-smoke of .github/tools; purpose to be written by the census"}
	".github/tools/src/bin/zap-targets.ts":                    _seed & {purpose: "The typed command zap-targets of .github/tools; purpose to be written by the census"}
	"architecture/tools/src/bin/model-sources.ts":             _seed & {purpose: "The typed command model-sources of architecture/tools; purpose to be written by the census"}
	"architecture/tools/src/bin/monthly-review.ts":            _seed & {purpose: "The typed command monthly-review of architecture/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/adopt-draft.ts":             _seed & {purpose: "The typed command adopt-draft of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/audit-fetch-edge-log.ts":    _seed & {purpose: "The typed command audit-fetch-edge-log of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/bootstrap.ts":               _seed & {purpose: "The typed command bootstrap of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/caches-prepare.ts":          _seed & {purpose: "Creates the cache folders the [env] of infrastructure/mise.toml names, which OpenTofu refuses to start without"}
	"infrastructure/tools/src/bin/cells-generate-inputs.ts":   _seed & {purpose: "The typed command cells-generate-inputs of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/cells-generate-scaffold.ts": _seed & {purpose: "The typed command cells-generate-scaffold of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/code-test.ts":               _seed & {purpose: "The typed command code-test of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/generate.ts":                _seed & {purpose: "The typed command generate of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/inventory-show.ts":          _seed & {purpose: "The typed command inventory-show of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/pipeline-alarms.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Reads the alarms that otherwise only send an e-mail, the heartbeats that are down and the budget thresholds crossed, into the evidence of the problem report the daily drift check already opens"
		reason:     "both services push only to their own channels (e-mail, a webhook, a Pub/Sub topic) and a work record is a file in a pull request: a webhook would need a public endpoint and a function, and an action that opens an issue does not fit, issues are off. What is built is two reads of the vendors' own interfaces and one list of lines; the record and the pull request are the drift check's, and the pull request is opened by peter-evans/create-pull-request"
		alternatives: [
			{name: "Healthchecks.io notification integrations (webhook, e-mail)", url: "https://healthchecks.io/docs/configuring_notifications/", read: "2026-12-10"},
			{name: "Cloud Billing programmatic budget notifications to a Cloud Run function", url: "https://cloud.google.com/billing/docs/how-to/budgets-programmatic-notifications", read: "2026-12-10"},
			{name: "create-issue-from-file action", url: "https://github.com/marketplace/actions/create-issue-from-file", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/pipeline-apply.ts":                    _seed & {purpose: "The typed command pipeline-apply of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/pipeline-apps.ts":                     _seed & {purpose: "The typed command pipeline-apps of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/pipeline-classify.ts":                 _seed & {purpose: "The typed command pipeline-classify of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/pipeline-drift-report.ts":             _seed & {purpose: "The typed command pipeline-drift-report of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/pipeline-handover.ts":                 _seed & {purpose: "The typed command pipeline-handover of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/pipeline-heartbeat.ts":                _seed & {purpose: "The typed command pipeline-heartbeat of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/pipeline-leak-check.ts":               _seed & {purpose: "The typed command pipeline-leak-check of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/pipeline-plan.ts":                     _seed & {purpose: "The typed command pipeline-plan of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/pipeline-show-diagnostics.ts":         _seed & {purpose: "The typed command pipeline-show-diagnostics of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/pipeline-update-token-permissions.ts": _seed & {purpose: "The typed command pipeline-update-token-permissions of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/plan-show.ts":                         _seed & {purpose: "The typed command plan-show of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/secrets-set.ts":                       _seed & {purpose: "The typed command secrets-set of infrastructure/tools; purpose to be written by the census"}
	"releases/tools/src/bin/copy.ts":                                    _seed & {purpose: "The typed command copy of releases/tools; purpose to be written by the census"}
	"services/build-cache/src/index.ts":                                 _seed & {purpose: "The Worker of services/build-cache; purpose to be written by the census"}
	"services/sites/bin/site.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "The one typed command of the road of a static site: check what every site must hold, run its Lighthouse budgets once, publish a built folder to its bucket, roll back, list versions"
		reason:     "Lighthouse CI itself is adopted (lighthouse and npx only word the call, pinned in src/lighthouse.ts, cached by that file's hash); the check, the publication to a bucket with a pointer and the rollback have no maintained tool that fits: Workers Static Assets would remove the bucket but was rejected in ADR-0001 because a token cannot be scoped to one Worker (to be reconsidered, not migrated here)"
		alternatives: [
			{name: "treosh/lighthouse-ci-action (bundles its own Lighthouse, documents no tool cache, defaults to one run)", url: "https://github.com/treosh/lighthouse-ci-action", read: "2026-12-10"},
			{name: "Workers Static Assets for each site", url: "https://developers.cloudflare.com/workers/static-assets/", read: "2026-12-10"},
		]
	}
	"services/sites/src/index.ts":                                        _seed & {purpose: "The Worker of services/sites; purpose to be written by the census"}
	"services/status/src/index.ts":                                       _seed & {purpose: "The Worker of services/status; purpose to be written by the census"}
	"shared/core/src/bin/generate.ts":                                    _seed & {purpose: "The typed command generate of shared/core; purpose to be written by the census"}
	"shared/core/src/bin/third-party-check.ts":                           _seed & {purpose: "The typed command third-party-check of shared/core; purpose to be written by the census"}
	"shared/core/src/bin/vet.ts":                                         _seed & {purpose: "The typed command vet of shared/core; purpose to be written by the census"}
	"shared/tools/src/bin/branches-check.ts":                             _seed & {purpose: "The typed command branches-check of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/capped.ts":                                     _seed & {purpose: "The typed command capped of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/comments-check.ts":                             _seed & {purpose: "The typed command comments-check of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/components-promote.ts":                         _seed & {purpose: "The typed command components-promote of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/components-show.ts":                            _seed & {purpose: "The typed command components-show of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/components-update-imports.ts":                  _seed & {purpose: "The typed command components-update-imports of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/components-update-mirror.ts":                   _seed & {purpose: "The typed command components-update-mirror of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/critical-path.ts":                              _seed & {purpose: "The typed command critical-path of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/dispatch.ts":                                   _seed & {purpose: "The typed command dispatch of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/due-scan.ts":                                   _seed & {purpose: "The typed command due-scan of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/flaky-check.ts":                                _seed & {purpose: "The typed command flaky-check of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/generate-claude.ts":                            _seed & {purpose: "The typed command generate-claude of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/github-check-backup.ts":                        _seed & {purpose: "The typed command github-check-backup of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/github-export-backup.ts":                       _seed & {purpose: "The typed command github-export-backup of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/hook-pre-bash.ts":                              _seed & {purpose: "The typed command hook-pre-bash of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/hook-refuse-bare-python.ts":                    _seed & {purpose: "The typed command hook-refuse-bare-python of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/hook-refuse-github-polling.ts":                 _seed & {purpose: "The typed command hook-refuse-github-polling of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/hook-refuse-recursive-rm-of-temporary-root.ts": _seed & {purpose: "The typed command hook-refuse-recursive-rm-of-temporary-root of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/hook-refuse-sleep-loop.ts":                     _seed & {purpose: "The typed command hook-refuse-sleep-loop of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/interfaces-check.ts":                           _seed & {purpose: "The typed command interfaces-check of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/language-tool.ts":                              _seed & {purpose: "The typed command language-tool of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/lots-tool.ts":                                  _seed & {purpose: "The typed command lots-tool of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/merge-drivers.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Writes the git merge driver into the configuration, writes .gitattributes from the generator's output list, and writes again after a merge the generated and lock files the driver kept our side of"
		reason:     "git has no built-in driver that keeps a side (only text, binary and union), and a driver is read from git configuration only, so something must write it; the driver itself is the command `true`, and the lock files are written again by their own tools (mise lock, npm install --package-lock-only, pnpm import, bazel mod deps), so this is a thin adapter that only maps a file to its owner"
		alternatives: [
			{name: "git built-in merge drivers (text, binary, union)", url: "https://git-scm.com/docs/gitattributes", read: "2026-12-10"},
			{name: "a custom driver per file kind, written in code", url: "https://git-scm.com/docs/gitattributes#_defining_a_custom_merge_driver", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/metrics-report.ts":   _seed & {purpose: "The typed command metrics-report of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/naming-check.ts":     _seed & {purpose: "The typed command naming-check of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/ratchet.ts":          _seed & {purpose: "The typed command ratchet of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/readiness-report.ts": _seed & {purpose: "The typed command readiness-report of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/schemas-check.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Discovers the configuration files that must have a schema, checks that shared/schemas/map.toml governs each and that each of its patterns matches, and validates every governed file against its schema"
		reason:     "the validation is adopted: Ajv, the library shared/core already validates records with, and jsonc-parser for the files with comments; what is built is only the discovery of the files that must be governed and the reading of the map, which no validator knows. check-jsonschema did the same validation but needs Python, which the monorepo no longer installs, and ajv-cli takes one schema per call with no map"
		alternatives: [
			{name: "check-jsonschema", url: "https://check-jsonschema.readthedocs.io/en/stable/usage.html", read: "2026-12-10"},
			{name: "Ajv (library)", url: "https://ajv.js.org/api.html", read: "2026-12-10"},
			{name: "ajv-cli", url: "https://github.com/ajv-validator/ajv-cli#readme", read: "2026-12-10"},
			{name: "the REUSE tool, run from its official image, for licenses:check (no in-house component)", url: "https://reuse.software/dev/", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/secrets-check.ts":    _seed & {purpose: "The typed command secrets-check of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/service-generate.ts": _seed & {purpose: "The typed command service-generate of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/set-tool.ts":         _seed & {purpose: "The typed command set-tool of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/setup-tool.ts":       _seed & {purpose: "The typed command setup-tool of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/show-zap-targets.ts": _seed & {purpose: "The typed command show-zap-targets of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/sysml-check.ts":      _seed & {purpose: "The typed command sysml-check of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/sysml-export.ts":     _seed & {purpose: "The typed command sysml-export of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/tofu-test.ts":        _seed & {purpose: "The typed command tofu-test of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/trace-tool.ts":       _seed & {purpose: "The typed command trace-tool of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/view-tool.ts":        _seed & {purpose: "The typed command view-tool of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/work-tool.ts":        _seed & {purpose: "The typed command work-tool of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/workflow-guards.ts":  _seed & {purpose: "The typed command workflow-guards of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/workflows-check.ts":  _seed & {purpose: "The typed command workflows-check of shared/tools; purpose to be written by the census"}
}
