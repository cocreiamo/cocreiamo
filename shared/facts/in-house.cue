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

// Smaller than it was: a vendor tool or library covers part of it; `keeps` is what stays in-house and
// why, `replaced_by` what covers the rest, and `remaining` what is still to be removed (empty when done).
#Shrink: {
	#Common
	verdict:      "shrink"
	keeps:        string & !=""
	replaced_by:  string & !=""
	remaining:    string
	alternatives: [#Alternative, ...#Alternative]
}

#Entry: #Built | #Adopted | #UnderReview | #Shrink

// The key is the path of the entry point from the root of the monorepo.
inHouse: [=~"^[a-z0-9._/-]+$"]: #Entry

_seed: #UnderReview & {
	owner_role: "platform"
	next_check: "2027-01-10"
}

inHouse: {
	".github/tools/src/bin/worker-smoke.ts": _seed & {purpose: "The typed command worker-smoke of .github/tools; purpose to be written by the census"}
	"architecture/tools/src/bin/model-sources.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Checks that every requirement of the architecture model names a source (a decision, a standard clause or a stakeholder) and prints the compliance matrix"
		keeps:       "only the rules particular to this folder: a decision source names a file of decisions/, a clause source has an applicability"
		replaced_by: "the one reader of the SysML export and the one set of source rules of shared/core (the local copies of sysml.ts and trace.ts are deleted)"
		remaining:   ""
		alternatives: [
			{name: "SysML v2 Pilot Implementation JSON export, read by shared/core", url: "https://github.com/Systems-Modeling/SysML-v2-Pilot-Implementation", read: "2026-12-10"},
		]
	}
	"architecture/tools/src/bin/monthly-review.ts":                      _seed & {purpose: "The typed command monthly-review of architecture/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/adopt-draft.ts":                       _seed & {purpose: "The typed command adopt-draft of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/audit-fetch-edge-log.ts":              _seed & {purpose: "The typed command audit-fetch-edge-log of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/bootstrap.ts":                         _seed & {purpose: "The typed command bootstrap of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/code-test.ts":                         _seed & {purpose: "The typed command code-test of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/generate.ts":                          _seed & {purpose: "The typed command generate of infrastructure/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/inventory-show.ts":                    _seed & {purpose: "The typed command inventory-show of infrastructure/tools; purpose to be written by the census"}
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
	"services/sites/bin/site.ts":                                        _seed & {purpose: "The Worker of services/sites; purpose to be written by the census"}
	"services/sites/src/index.ts":                                       _seed & {purpose: "The Worker of services/sites; purpose to be written by the census"}
	"services/status/src/index.ts":                                      _seed & {purpose: "The Worker of services/status; purpose to be written by the census"}
	"shared/core/src/bin/generate.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Writes the generated files from the CUE registry, the JSON Schemas and the SysML model, and fails when a generated file was edited by hand"
		keeps:       "the check that no generated file was edited by hand"
		replaced_by: "cue export for the CUE files and json-schema-to-typescript for the schema types"
		remaining:   "the writers are still here"
		alternatives: [
			{name: "cue export", url: "https://cuelang.org/docs/reference/command/cue-help-export/", read: "2026-12-10"},
		]
	}
	"shared/core/src/bin/third-party-check.ts": _seed & {purpose: "The typed command third-party-check of shared/core; purpose to be written by the census"}
	"shared/core/src/bin/vet.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Vets configuration files against schemas with CUE"
		keeps:       "nothing once check-jsonschema covers the files"
		replaced_by: "check-jsonschema"
		remaining:   "still called by the checks"
		alternatives: [
			{name: "check-jsonschema", url: "https://check-jsonschema.readthedocs.io/", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/branches-check.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Reports work branches of the remote whose last commit is older than two days"
		keeps:       "the age limit and the list of work branch names"
		replaced_by: "GitHub's automatic deletion of merged head branches and the lefthook post-merge job that removes local branches whose remote is gone"
		remaining:   "the report could become a gh api listing; not done"
		alternatives: [
			{name: "Managing the automatic deletion of branches", url: "https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-the-automatic-deletion-of-branches", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/capped.ts": _seed & {purpose: "The typed command capped of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/comments-check.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Fails on commented-out code and on a to-do without an id"
		keeps:       "the check for TOML, YAML and CUE files"
		replaced_by: "Oxlint rules for TypeScript files"
		remaining:   "the TypeScript part is still here until an Oxlint rule for commented-out code is enabled"
		alternatives: [
			{name: "Oxlint rules", url: "https://oxc.rs/docs/guide/usage/linter/rules.html", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/components-promote.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Moves the green/ reference of a component forward after its tests pass"
		keeps:       "about twenty lines of git logic"
		replaced_by: "target-determinator for the affected components"
		remaining:   "the shrink to the git logic is not done"
		alternatives: [
			{name: "target-determinator", url: "https://github.com/bazel-contrib/target-determinator", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/components-show.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Says which components a change touches"
		keeps:       "the mapping from affected Bazel targets to components"
		replaced_by: "target-determinator, already used for the affected tests"
		remaining:   "the component walk of lib/components.ts is still here"
		alternatives: [
			{name: "target-determinator", url: "https://github.com/bazel-contrib/target-determinator", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/components-update-imports.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Brings pull requests of a mirror back into the monorepo"
		keeps:       "a thin adapter for the token and the labels"
		replaced_by: "Copybara does the copy"
		remaining:   "the copy logic of lib/mirror.ts is still here"
		alternatives: [
			{name: "Copybara", url: "https://github.com/google/copybara", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/components-update-mirror.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Copies a folder to its public repository"
		keeps:       "a thin adapter for the token and the labels"
		replaced_by: "Copybara does the copy"
		remaining:   "the copy logic of lib/mirror.ts is still here"
		alternatives: [
			{name: "Copybara", url: "https://github.com/google/copybara", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/critical-path.ts":   _seed & {purpose: "The typed command critical-path of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/dispatch.ts":        _seed & {purpose: "The typed command dispatch of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/due-scan.ts":        _seed & {purpose: "The typed command due-scan of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/flaky-check.ts":     _seed & {purpose: "The typed command flaky-check of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/generate-claude.ts": _seed & {purpose: "The typed command generate-claude of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/github-check-backup.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Restores the latest backup into a scratch folder and checks it"
		keeps:       "the restore drill"
		replaced_by: "rclone check, or restic check"
		remaining:   "the custom manifest check is still here"
		alternatives: [
			{name: "restic", url: "https://restic.readthedocs.io/", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/github-export-backup.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Backs up the organization to object storage, encrypted with age"
		keeps:       "github-backup and age, already used"
		replaced_by: "rclone copy to the bucket, or restic for an encrypted, deduplicated, verifiable store (not yet evaluated)"
		remaining:   "the custom upload and manifest of lib/backup.ts and lib/r2.ts are still here"
		alternatives: [
			{name: "restic", url: "https://restic.readthedocs.io/", read: "2026-12-10"},
		]
	}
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
	"shared/tools/src/bin/metrics-report.ts": _seed & {purpose: "The typed command metrics-report of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/obligations.ts": {
		verdict:    "under-review"
		owner_role: "platform"
		purpose:    "Computes what applies to a client project, a product or an internal tool from its facts and traits (the union of the OSCAL-shaped profiles of its traits, the strictest parameter winning), checks the model, writes the statement of applicability and runs the regulatory watch"
		next_check: "2027-01-10"
	}
	"shared/tools/src/bin/naming-check.ts": _seed & {purpose: "The typed command naming-check of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/ratchet.ts": {
		verdict:     "adopt"
		owner_role:  "platform"
		purpose:     "Fails when the measured test coverage is more than a point above its floor, so the floor is raised in the same change"
		replaced_by: "Vitest coverage.thresholds.autoUpdate, set in shared/tools and architecture/tools; this command is removed when services/ and infrastructure/ stop calling it"
		alternatives: [
			{name: "Vitest coverage thresholds.autoUpdate", url: "https://vitest.dev/config/coverage#coverage-thresholds-autoupdate", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/compliance.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Computes the applicability and the status of every readiness item from the facts, gates a pull request that makes an item apply unmet or weakens one, and writes the OSCAL component definition, the OSCAL assessment results and the statement of applicability"
		reason:     "No tool evaluates conditions over our own facts (CUE facts, the tracked tree, the test titles of the models) and emits OSCAL: compliance-trestle authors and validates OSCAL in Python, which new logic may not be; Lula is early and changing; C2P maps rules to Kubernetes policy engines; complyctl scans hosts through plugins. The mapping is typed CUE (shared/compliance) and the output follows the NIST OSCAL v1.2.3 schemas; SCF ids are cited, never copied (Creative Commons Attribution-NoDerivatives 4.0)"
		alternatives: [
			{name: "OSCAL compliance-trestle", url: "https://github.com/oscal-compass/compliance-trestle", read: "2026-12-10"},
			{name: "Lula (Defense Unicorns)", url: "https://github.com/defenseunicorns/lula", read: "2026-12-10"},
			{name: "OSCAL Compass compliance-to-policy (C2P)", url: "https://github.com/oscal-compass/compliance-to-policy", read: "2026-12-10"},
			{name: "complyctl (ComplyTime)", url: "https://github.com/complytime/complyctl", read: "2026-12-10"},
			{name: "NIST OSCAL JSON schemas v1.2.3", url: "https://github.com/usnistgov/OSCAL/releases", read: "2026-12-10"},
			{name: "oscal-bindings (npm)", url: "https://www.npmjs.com/package/oscal-bindings", read: "2026-12-10"},
			{name: "Secure Controls Framework 2026.4 and its terms", url: "https://securecontrolsframework.com/terms-conditions/", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/readiness-report.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Weekly report of the counts that may only fall, the Scorecard result and the framework checklists, compared with the last report"
		keeps:       "the counts, which no tool reads; the checklists are computed by shared/tools/src/bin/compliance.ts"
		replaced_by: "OpenSSF Scorecard JSON for the repository-setting items"
		remaining:   "the repository-setting items are still read by hand in lib/readiness.ts"
		alternatives: [
			{name: "OpenSSF Allstar", url: "https://github.com/ossf/allstar", read: "2026-12-10"},
			{name: "OSCAL compliance-trestle", url: "https://github.com/oscal-compass/compliance-trestle", read: "2026-12-10"},
		]
	}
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
	"shared/tools/src/bin/secrets-check.ts": _seed & {purpose: "The typed command secrets-check of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/service-generate.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Writes the ADR index and the list of pending tests of a service"
		keeps:       "the list of pending tests"
		replaced_by: "adrs generate toc for the ADR index; tofu test is native"
		remaining:   "the ADR index is still written here because its generated files are in services/, owned by another lane"
		alternatives: [
			{name: "adrs", url: "https://github.com/joshrotenberg/adrs", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/set-tool.ts":   _seed & {purpose: "The typed command set-tool of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/setup-tool.ts": _seed & {purpose: "The typed command setup-tool of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/show-zap-targets.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Prints the public addresses the ZAP baseline scans, from the Worker facts; the one copy of the list"
		reason:     "the ZAP automation framework takes addresses from a plan file but has nothing that derives them from our Worker facts, so one typed command writes the list once (the duplicate in .github/tools was deleted by the census)"
		alternatives: [
			{name: "ZAP automation framework", url: "https://www.zaproxy.org/docs/automate/automation-framework/", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/sysml-check.ts":  _seed & {purpose: "The typed command sysml-check of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/sysml-export.ts": _seed & {purpose: "The typed command sysml-export of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/tofu-test.ts":    _seed & {purpose: "The typed command tofu-test of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/trace-tool.ts":   _seed & {purpose: "The typed command trace-tool of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/view-tool.ts":    _seed & {purpose: "The typed command view-tool of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/work-tool.ts":    _seed & {purpose: "The typed command work-tool of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/workflow-guards.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Checks the generated workflows for rules no vendor tool checks: the agent kill switch, the required merge check, the runner hardening, the standard runner, the allowed-actions list"
		keeps:       "the kill switch, the merge gate, the runner hardening, the agent checkout rule, the runner names and the allowed-actions list"
		replaced_by: "zizmor audits dangerous-triggers, template-injection and excessive-permissions (tests/tree/workflow-rules-by-vendor.test.ts runs it on wrong workflows); the CUE vocabulary requires the timeout of every job"
		remaining:   "the allowed-actions list moves to zizmor forbidden-uses once .github/zizmor.yml, owned by the pipeline lane, carries it"
		alternatives: [
			{name: "zizmor audits", url: "https://docs.zizmor.sh/audits/", read: "2026-12-10"},
			{name: "zizmor configuration", url: "https://docs.zizmor.sh/configuration/", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/workflows-check.ts": _seed & {purpose: "The typed command workflows-check of shared/tools; purpose to be written by the census"}
}
