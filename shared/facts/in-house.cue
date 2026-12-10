// Every in-house component of the monorepo: each typed command (a file of a bin/ folder) and each
// Worker. A component is built only when no adopted tool, official schema, maintained open-source
// tool or named pattern fits; the entry says what was considered and the verdict
// (shared/skills/adopting-before-building/SKILL.md). The contract test
// shared/tools/tests/in-house.test.ts fails on a component with no entry, an entry that points at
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
		keeps:       "what the generators lack: the notice and the pin comment beside each uses line (CUE writes no comments), the key order GitHub documents (CUE orders fields by unification), the TypeScript const of the facts (CUE has no TypeScript output), the union of requirement names, Prettier over each output, and the one comparison that a generated file was not edited by hand, which write and check share"
		replaced_by: "cue export reads the registry once per run; json-schema-to-typescript writes the schema types; Prettier formats"
		remaining:   ""
		alternatives: [
			{name: "cue export", url: "https://cuelang.org/docs/reference/command/cue-help-export/", read: "2026-12-10"},
			{name: "json-schema-to-typescript", url: "https://github.com/bcherny/json-schema-to-typescript", read: "2026-12-10"},
		]
	}
	"shared/core/src/bin/third-party-check.ts": _seed & {purpose: "The typed command third-party-check of shared/core; purpose to be written by the census"}
	"shared/core/src/bin/vet.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Vets the configuration files that are not code against the JSON Schemas the map names"
		keeps:       "the expansion of the globs of the map into one cue vet call per schema, and the JSON copy of a file with comments, which CUE does not read"
		replaced_by: "cue vet reads each JSON Schema natively with the jsonschema: qualifier (the cue def step and its temporary definition are gone); check-jsonschema, a second validator of the same files, is removed with its pin"
		remaining:   ""
		alternatives: [
			{name: "cue vet with the jsonschema: file qualifier", url: "https://cuelang.org/docs/reference/command/cue-help-filetypes/", read: "2026-12-10"},
			{name: "check-jsonschema", url: "https://check-jsonschema.readthedocs.io/", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/branches-check.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Reports work branches of the remote whose last commit is older than two days"
		keeps:       "the age limit of a work branch, which no tool states, and the prefixes of a work branch"
		replaced_by: "git for-each-ref selects the work branches by their prefixes and strips the remote name; GitHub's automatic deletion of merged head branches and the lefthook post-merge job remove the merged ones"
		remaining:   ""
		alternatives: [
			{name: "Managing the automatic deletion of branches", url: "https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-the-automatic-deletion-of-branches", read: "2026-12-10"},
			{name: "git for-each-ref (patterns, refname:lstrip)", url: "https://git-scm.com/docs/git-for-each-ref", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/capped.ts": _seed & {purpose: "The typed command capped of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/comments-check.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Fails on commented-out code and on a to-do without an id"
		keeps:       "the reading of the files Oxlint does not parse (Python, shell, TOML, YAML, SysML, OpenTofu, JavaScript), and the judgement of one comment, which the Oxlint rule calls"
		replaced_by: "Oxlint parses every TypeScript file and runs the judgement as the JS plugin rule comments/no-dead-code-or-unowned-todo (src/oxlint/comments.ts); no built-in rule fits: no-warning-comments refuses every to-do, even one with an id, and there is no rule for commented-out code"
		remaining:   ""
		alternatives: [
			{name: "Oxlint built-in rules (eslint/no-warning-comments)", url: "https://oxc.rs/docs/guide/usage/linter/rules/eslint/no-warning-comments.html", read: "2026-12-10"},
			{name: "Oxlint JS plugins (alpha; loaded only by the npm distribution, observed with 1.97.0)", url: "https://oxc.rs/docs/guide/usage/linter/js-plugins.html", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/components-promote.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Moves the green/ reference of a component forward after its tests pass"
		keeps:       "the order of the gate: the tests and checks of the component and of its dependencies, then the push"
		replaced_by: "one git push of HEAD to green/<folder>, which git refuses when it is not a fast-forward and which creates the ref when it is missing (the three calls to the refs API are gone); Bazel queries name the packages and tests"
		remaining:   ""
		alternatives: [
			{name: "git push (fast-forward only without --force)", url: "https://git-scm.com/docs/git-push", read: "2026-12-10"},
			{name: "GitHub REST API, git references", url: "https://docs.github.com/en/rest/git/refs", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/components-show.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Says which components a change touches, the jobs that check them and the test targets it affects, from one comparison"
		reason:     "target-determinator already computes the affected targets; what stays is the folder of each affected target among the declared components, the static:check split of a folder and the test query. Reading the affected :component targets instead was rejected: a component target holds its dependencies, so a change of shared/ would touch every folder, against the requirement that a change touches only the folders it lies in"
		alternatives: [
			{name: "target-determinator", url: "https://github.com/bazel-contrib/target-determinator", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/components-update-imports.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Brings pull requests of a mirror back into the monorepo"
		keeps:       "the loop over the labelled pull requests of the mirror (Copybara's github_pr_origin imports one pull request per run), closing those merged in the monorepo, and the token in the environment of the children only"
		replaced_by: "Copybara imports each pull request (required_labels); gh pr comment --edit-last --create-if-none keeps one announcement (the marker and the reading of comments are gone); one gh pr list reads state and address"
		remaining:   ""
		alternatives: [
			{name: "Copybara", url: "https://github.com/google/copybara", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/components-update-mirror.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Copies a folder to its public repository"
		keeps:       "the token in the environment of Copybara only, and its exit 4 (nothing to migrate) read as success"
		replaced_by: "Copybara does the whole copy (copy.bara.sky)"
		remaining:   ""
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
		keeps:       "the restore drill no tool does on our archives: age with the founder's identity, then sha256 against the manifest, git fsck, the count of refs and the JSON of github-backup"
		replaced_by: "rclone lsf finds the latest day and rclone copy downloads it, with the remote from the environment; the aws command line, which no pin held, is gone"
		remaining:   ""
		alternatives: [
			{name: "rclone copy and rclone check (sizes and hashes), remote from RCLONE_CONFIG_* variables", url: "https://rclone.org/commands/rclone_check/", read: "2026-12-10"},
			{name: "rclone with Cloudflare R2", url: "https://rclone.org/s3/#cloudflare-r2", read: "2026-12-10"},
			{name: "restic (rejected: one repository password both writes and decrypts every snapshot, and asymmetric backups are still an open issue, so the runner would hold the key the founder alone keeps)", url: "https://restic.readthedocs.io/en/stable/100_references.html", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/github-export-backup.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Backs up the organization to object storage, encrypted with age"
		keeps:       "the order of the run (every repository the organization holds, mirror clone, github-backup JSON, the restore drill on the plaintext, then age to the founder's public recipient) and the manifest the drill reads"
		replaced_by: "rclone copy uploads and rclone check proves the bucket holds every file with the same size and hash (the count of an aws listing is gone); github-backup and age, already adopted"
		remaining:   ""
		alternatives: [
			{name: "rclone copy and rclone check (sizes and hashes), remote from RCLONE_CONFIG_* variables", url: "https://rclone.org/commands/rclone_check/", read: "2026-12-10"},
			{name: "rclone with Cloudflare R2", url: "https://rclone.org/s3/#cloudflare-r2", read: "2026-12-10"},
			{name: "restic (rejected: one repository password both writes and decrypts every snapshot, and asymmetric backups are still an open issue, so the runner would hold the key the founder alone keeps)", url: "https://restic.readthedocs.io/en/stable/100_references.html", read: "2026-12-10"},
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
	"shared/tools/src/bin/naming-check.ts":   _seed & {purpose: "The typed command naming-check of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/ratchet.ts": {
		verdict:     "adopt"
		owner_role:  "platform"
		purpose:     "Fails when the measured test coverage is more than a point above its floor, so the floor is raised in the same change"
		replaced_by: "Vitest coverage.thresholds.autoUpdate, set in shared/tools and architecture/tools; this command is removed when services/ and infrastructure/ stop calling it"
		alternatives: [
			{name: "Vitest coverage thresholds.autoUpdate", url: "https://vitest.dev/config/coverage#coverage-thresholds-autoupdate", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/readiness-report.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Weekly report of the counts that may only fall, the Scorecard result and the framework checklists, compared with the last report"
		keeps:       "the counts and the checklists, which no tool reads"
		replaced_by: "OpenSSF Scorecard JSON for the repository-setting items"
		remaining:   "the repository-setting items are still read by hand in lib/readiness.ts"
		alternatives: [
			{name: "OpenSSF Allstar", url: "https://github.com/ossf/allstar", read: "2026-12-10"},
			{name: "OSCAL compliance-trestle", url: "https://github.com/oscal-compass/compliance-trestle", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/schemas-check.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Checks that every configuration file has a JSON Schema and matches it"
		keeps:       "the discovery of the files that must have a schema, and of the schemas the map names that do not exist"
		replaced_by: "cue vet matches the files (core/src/vet.ts); its own validation (check-jsonschema, then Ajv), which duplicated it, is removed"
		remaining:   ""
		alternatives: [
			{name: "cue vet with the jsonschema: file qualifier", url: "https://cuelang.org/docs/reference/command/cue-help-filetypes/", read: "2026-12-10"},
			{name: "check-jsonschema (needs Python, which the monorepo no longer installs)", url: "https://check-jsonschema.readthedocs.io/en/stable/usage.html", read: "2026-12-10"},
			{name: "Ajv (library; a second validator of the files cue vet already matches)", url: "https://ajv.js.org/api.html", read: "2026-12-10"},
			{name: "the REUSE tool, run from its official image, for licenses:check (no in-house component)", url: "https://reuse.software/dev/", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/secrets-check.ts": _seed & {purpose: "The typed command secrets-check of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/service-generate.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Writes the ADR index and the list of pending tests of a service"
		keeps:       "the list of pending tests and the trace between the model and the tests, which no tool reads; the notice and introduction above the ADR index"
		replaced_by: "adrs generate toc writes the ADR index (the README of docs/adr of each service, left out of Prettier as generated)"
		remaining:   ""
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
