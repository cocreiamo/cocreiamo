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
	".github/tools/src/bin/worker-smoke.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "After a deploy, asks the Worker what it should answer (the table of expected answers of each Worker) and fails when it does not, trying again for about a minute because a new version takes a moment to reach every place"
		keeps:       "curl --retry --fail treats the answers this check expects (404 and 401 of the build-cache Worker) as errors and cannot read a body, so the table of answers stays typed; the deploy, the migrations and the rollback around it are wrangler commands in mise.toml (verdict of the census of 2026-12-10, shrunk)"
		replaced_by: "curl --retry --retry-all-errors --fail per URL"
		remaining:   ""
		alternatives: [
			{name: "curl --retry --retry-all-errors --fail per URL", url: "https://curl.se/docs/manpage.html", read: "2026-12-10"},
			{name: "wrangler rollback and wrangler deploy from mise tasks", url: "https://developers.cloudflare.com/workers/wrangler/commands/workers/", read: "2026-12-10"},
		]
	}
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
	"architecture/tools/src/bin/monthly-review.ts": _seed & {purpose: "The typed command monthly-review of architecture/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/adopt-draft.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Writes a draft of the code of what exists on a platform with read-only credentials, into .cache/, for a person to clean"
		keeps:       "Shrink pending: the Cloudflare part is already cf-terraforming; what remains is the choice of the tool and the read-only sign-in per platform, which no tool does"
		replaced_by: "cf-terraforming (Cloudflare's own tool)"
		remaining:   "the shrink the census names, as the keeps field says"
		alternatives: [
			{name: "cf-terraforming (Cloudflare's own tool)", url: "https://github.com/cloudflare/cf-terraforming", read: "2026-12-10"},
			{name: "tofu plan -generate-config-out", url: "https://opentofu.org/docs/language/import/", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/audit-fetch-edge-log.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Reads the audit log of the edge platform account once a day with the reading token and keeps it only encrypted"
		keeps:       "Shrink pending: Cloudflare Logpush of audit logs to R2 would replace the fetch, but it was not verified in the census (plan, destination and encryption of the entries that name people); the encrypted archive stays until it is"
		replaced_by: "Cloudflare Logpush"
		remaining:   "the shrink the census names, as the keeps field says"
		alternatives: [
			{name: "Cloudflare Logpush", url: "https://developers.cloudflare.com/logs/", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/bootstrap.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Plans or applies the bootstrap by hand with the maintainer's own sign-in"
		keeps:       "Shrink pending: the wrapper stays as the census says (the sign-in and the arguments are ours); terragrunt run --all covers the rest"
		replaced_by: "terragrunt run --all"
		remaining:   "the shrink the census names, as the keeps field says"
		alternatives: [
			{name: "terragrunt run --all", url: "https://terragrunt.gruntwork.io/docs/features/units/", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/caches-prepare.ts": _seed & {purpose: "Creates the cache folders the [env] of infrastructure/mise.toml names, which OpenTofu refuses to start without"}
	"infrastructure/tools/src/bin/code-test.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Runs the OpenTofu tests of every unit that has them, in parallel, each with its own plugin directory"
		keeps:       "Shrink pending: tofu test is native and the Bazel macro tofu_suite already runs it per unit; this runner stays for the shared plugin cache and the parallel run on a maintainer's machine until the macro replaces it"
		replaced_by: "tofu test"
		remaining:   "the shrink the census names, as the keeps field says"
		alternatives: [
			{name: "tofu test", url: "https://opentofu.org/docs/cli/commands/test/", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/generate.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Writes the map of the platform, the list of tests not yet written and the index of the ADRs"
		keeps:       "Shrink pending: the index of the ADRs is the adrs tool (already pinned); the map is drawn by hand-written code from architecture.toml, and D2 or Structurizr would replace it with a dependency for one diagram"
		replaced_by: "adrs"
		remaining:   "the shrink the census names, as the keeps field says"
		alternatives: [
			{name: "adrs", url: "https://github.com/joshrotenberg/adrs", read: "2026-12-10"},
			{name: "D2", url: "https://d2lang.com/", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/inventory-show.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Prints the inventory of production (components, artefacts, kinds of account) from architecture.toml"
		keeps:       "Shrink pending: a rendering of one TOML file; the generator of the map above will carry it"
		replaced_by: "D2"
		remaining:   "the shrink the census names, as the keeps field says"
		alternatives: [
			{name: "D2", url: "https://d2lang.com/", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/pipeline-apply.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Applies the plan that was approved, from the encrypted saved plans of the same run"
		reason:     "No tool applies an approved plan while keeping the plan encrypted and every value out of the public log (ADR-0008)"
		alternatives: [
			{name: "OpenTofu plan and apply", url: "https://opentofu.org/docs/cli/commands/plan/", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/pipeline-apps.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Compares the GitHub Apps of the organization with apps/*.json"
		reason:     "The Terraform GitHub provider cannot manage Apps, and Scorecard and Allstar do not read them"
		alternatives: [
			{name: "Terraform GitHub provider", url: "https://registry.terraform.io/providers/integrations/github/latest/docs", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/pipeline-classify.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Decides whether the pipeline may approve a plan by itself: no destroy, replace, import or one-way door, nothing the apply runs from changed"
		keeps:       "Shrink pending: the destroy and replace rules over tofu show -json are Rego for conftest; the gate (the reviewer verdict and the switch) stays typed. Not applied in this change: it needs conftest pinned and its lock written, and the 562 lines carry per-type narrowing rules that must be ported with tests"
		replaced_by: "conftest (OPA policies on JSON)"
		remaining:   "the shrink the census names, as the keeps field says"
		alternatives: [
			{name: "conftest (OPA policies on JSON)", url: "https://www.conftest.dev/", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/pipeline-drift-report.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Writes the plan summary of a drift as a problem report of work/ for the pull request the workflow opens"
		keeps:       "Shrunk: the pull request is peter-evans/create-pull-request on the fixed branch drift/open; only the text of the record is ours"
		replaced_by: "peter-evans/create-pull-request"
		remaining:   ""
		alternatives: [
			{name: "peter-evans/create-pull-request", url: "https://github.com/peter-evans/create-pull-request", read: "2026-12-10"},
			{name: "gh issue create and edit", url: "https://cli.github.com/manual/gh_issue", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/pipeline-handover.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Hands credentials listed in secrets/handovers to the Environments that need them, without printing a value"
		keeps:       "Shrink pending: github_actions_environment_secret would replace it where the value may enter the state; these values must not (ADR-0008), so the command stays until each is classified"
		replaced_by: "github_actions_environment_secret"
		remaining:   "the shrink the census names, as the keeps field says"
		alternatives: [
			{name: "github_actions_environment_secret", url: "https://registry.terraform.io/providers/integrations/github/latest/docs", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/pipeline-heartbeat.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Tells the heartbeat service that the drift check ran to the end, trying again four times"
		reason:     "Healthchecks is a plain ping and its Terraform provider only creates checks; curl --retry would do and then this command is deleted (effort S, not done here)"
		alternatives: [
			{name: "Healthchecks HTTP API", url: "https://healthchecks.io/docs/http_api/", read: "2026-12-10"},
			{name: "curl --retry", url: "https://curl.se/docs/manpage.html", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/pipeline-leak-check.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Searches the public logs of the pipeline runs for any value of the encrypted files, and fails on a finding"
		keeps:       "Shrink pending: GitHub masking covers registered secrets and gitleaks covers patterns, but only this search knows the exact values of our encrypted files; the pattern part can move to gitleaks --no-git later"
		replaced_by: "gitleaks"
		remaining:   "the shrink the census names, as the keeps field says"
		alternatives: [
			{name: "gitleaks", url: "https://github.com/gitleaks/gitleaks", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/pipeline-plan.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Plans every unit that changed, saves the plans encrypted and writes the public summary without values"
		reason:     "Atlantis, Terragrunt run --all and OpenTofu cover plan and apply but not a public log without values with encrypted plans (ADR-0008)"
		alternatives: [
			{name: "OpenTofu plan", url: "https://opentofu.org/docs/cli/commands/plan/", read: "2026-12-10"},
			{name: "Atlantis", url: "https://www.runatlantis.io/", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/pipeline-show-diagnostics.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Prints the errors of the units that failed, without the detail that may hold a value"
		reason:     "The redaction rule is ours (ADR-0008); no tool knows which parts of a provider error are values"
		alternatives: [
			{name: "OpenTofu plan", url: "https://opentofu.org/docs/cli/commands/plan/", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/pipeline-update-token-permissions.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Sets the permissions of the platform's tokens from the lines of secrets/token-permissions"
		keeps:       "Shrink pending: Cloudflare token resources would replace it where the token value may enter the state; the token that changes tokens cannot (ADR-0008, requirement R42)"
		replaced_by: "Cloudflare provider account tokens"
		remaining:   "the shrink the census names, as the keeps field says"
		alternatives: [
			{name: "Cloudflare provider account tokens", url: "https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/plan-show.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Shows the full detail of the plans and logs of a pipeline run to a maintainer, with their own sign-in"
		keeps:       "Shrink pending: gh run view and gh run download give the logs; the decryption of the saved plans with the maintainer's key is the part that stays"
		replaced_by: "gh run download"
		remaining:   "the shrink the census names, as the keeps field says"
		alternatives: [
			{name: "gh run download", url: "https://cli.github.com/manual/gh_run_download", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/secrets-set.ts": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "Adds or replaces a secret in an encrypted file without echoing it"
		keeps:       "Shrink pending: sops set takes the value as an argument, which a process list shows, so the no-echo prompt stays until sops reads it from the standard input"
		replaced_by: "sops set"
		remaining:   "the shrink the census names, as the keeps field says"
		alternatives: [
			{name: "sops set", url: "https://github.com/getsops/sops", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/models/architecture.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Reads architecture.toml and finds a node of a kind with no group or an edge to nowhere"
		reason:     "A guard, kept by the decision of 2026-12-10: no vendor tool checks our map file; it is not a reader of the requirements model"
		alternatives: [
			{name: "Structurizr or D2 from architecture.toml", url: "https://d2lang.com/", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/models/by-hand.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Reads the register of things configured by hand and the deadlines, with typed accessors"
		reason:     "A guard, kept by the decision of 2026-12-10: the register is our own format and no tool reads it"
		alternatives: [
			{name: "OSCAL catalogs", url: "https://github.com/oscal-compass/compliance-trestle", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/models/cell-inputs.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Checks that the inputs of every cell have the typed structure and every value is encrypted"
		reason:     "A guard, kept by the decision of 2026-12-10: it is the only test that an inputs file holds no value in clear; sops filestatus and gitleaks do not know the structure of a cell"
		alternatives: [
			{name: "sops filestatus", url: "https://github.com/getsops/sops", read: "2026-12-10"},
			{name: "gitleaks", url: "https://github.com/gitleaks/gitleaks", read: "2026-12-10"},
		]
	}
	"releases/tools/src/bin/copy.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "The gate between a tested image and a public package: copies by digest and never moves an existing tag"
		reason:     "skopeo copies, but neither crane (go-containerregistry) nor oras has a mode that refuses to move a tag; the gate is about 120 lines over skopeo"
		alternatives: [
			{name: "skopeo", url: "https://github.com/containers/skopeo", read: "2026-12-10"},
			{name: "go-containerregistry (crane)", url: "https://github.com/google/go-containerregistry", read: "2026-12-10"},
			{name: "oras", url: "https://oras.land/docs/", read: "2026-12-10"},
		]
	}
	"services/build-cache/src/index.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "The Worker that mints short-lived R2 credentials for GitHub OIDC writers"
		reason:     "No off-the-shelf broker from a GitHub OIDC token to R2 temporary credentials; it uses the R2 temporary credentials API and jose (already used)"
		alternatives: [
			{name: "R2 temporary access credentials", url: "https://developers.cloudflare.com/r2/api/s3/tokens/", read: "2026-12-10"},
		]
	}
	"services/sites/bin/site.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "The command that publishes, rolls back and checks a site served from R2 by the sites Worker"
		reason:     "Thin wrapper over the versioned pointer in R2 that is the product; Workers Static Assets keep versions and rollback and are a candidate to evaluate (effort L, not done)"
		alternatives: [
			{name: "Workers Static Assets", url: "https://developers.cloudflare.com/workers/static-assets/", read: "2026-12-10"},
		]
	}
	"services/sites/src/index.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "The Worker that serves versioned sites from R2"
		reason:     "The versioned pointer in R2 is the product; Workers Static Assets are a candidate to evaluate (effort L, not done)"
		alternatives: [
			{name: "Workers Static Assets", url: "https://developers.cloudflare.com/workers/static-assets/", read: "2026-12-10"},
		]
	}
	"services/status/src/index.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "The Worker of the status page: schedule, queue checks, uptime history and the check of OIDC claims"
		reason:     "UptimeFlare is the closest and the code follows its day-uptime method, but it has no per-site GitHub OIDC configuration; Kysely or Drizzle would add a dependency for eleven raw queries"
		alternatives: [
			{name: "UptimeFlare", url: "https://github.com/lyc8503/UptimeFlare", read: "2026-12-10"},
			{name: "Drizzle", url: "https://orm.drizzle.team/", read: "2026-12-10"},
		]
	}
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
	"shared/tools/src/lib/user-content-logs.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Refuses a console or logger call whose argument is a request or response body, form data, a prompt, messages or a whole request or response (requirement noLogCallCarriesUserContent)"
		reason:     "no rule of the pinned Oxlint reads what a log call takes (no-console refuses every call); its JS plugins are alpha and the standalone binary that mise pins ran a plugin config without loading it, as tried on 2026-12-10; ast-grep would fit, as a YAML rule with valid and invalid cases, but it is one more tool in mise, CI and the lock for one rule; the reading here is a pure function on the tracked text with its companion, to be replaced by the Oxlint rule when JS plugins leave alpha in the pinned binary"
		alternatives: [
			{name: "Oxlint JS plugins (jsPlugins)", url: "https://oxc.rs/docs/guide/usage/linter/js-plugins.html", read: "2026-12-10"},
			{name: "ast-grep rules and rule tests", url: "https://ast-grep.github.io/guide/test-rule.html", read: "2026-12-10"},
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
	"shared/tools/src/bin/workflows-check.ts":        _seed & {purpose: "The typed command workflows-check of shared/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/pipeline-scope.ts": _seed & {purpose: "The typed command pipeline-scope of infrastructure/tools; purpose to be written by the census"}
	"shared/tools/src/bin/third-party-update.ts":     _seed & {purpose: "The typed command third-party-update of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/worktrees-tool.ts":         _seed & {purpose: "Keeps worktrees sparse, removes the finished ones and orphaned output bases, and reports the disk against its budget"}
}

// The commands of the scheduled and operational workflows (the lane port-ops).
inHouse: {
	".github/tools/src/bin/scheduled-failure-record.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Writes the failed scheduled run as one problem report per workflow, for the pull request the workflow opens or updates"
		reason:     "The platform's own failure mail tells nobody of this repository, and a repository without issues has no action that files a record in work/; the command is a thin adapter over `gh` and the record writer of shared/core"
		alternatives: [
			{name: "GitHub notifications of failed workflow runs", url: "https://docs.github.com/en/actions/monitoring-and-troubleshooting-workflows/notifications-for-workflow-runs", read: "2026-12-10"},
			{name: "an action that opens an issue on failure", url: "https://github.com/JasonEtco/create-an-issue", read: "2026-12-10"},
		]
	}
	".github/tools/src/bin/heartbeat-ping.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Tells the heartbeat service that a scheduled workflow ended well, with the address of that workflow only"
		reason:     "A ping is one request to an address kept as a secret; the check of the address and the retries are the whole command, and curl in a workflow step would be logic in YAML or shell"
		alternatives: [
			{name: "a curl step as the Healthchecks documentation shows", url: "https://healthchecks.io/docs/http_api/", read: "2026-12-09"},
			{name: "the Healthchecks slug addresses with one ping key", url: "https://healthchecks.io/docs/slug_urls/", read: "2026-12-09"},
		]
	}
	"infrastructure/tools/src/bin/pipeline-heartbeat-handover.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Hands the addresses of the heartbeats, read from the state of the unit that declares them, to one secret of an Environment without printing them"
		reason:     "The pipeline's own handover (pipeline-handover) writes credentials of secrets/apply/ and never an output of a state; this one reads one output and sets one secret through the input of gh"
		alternatives: [
			{name: "the handover of the pipeline (secrets/handovers)", url: "https://cli.github.com/manual/gh_secret_set", read: "2026-12-10"},
			{name: "the GitHub provider's environment secret resource in the unit", url: "https://registry.opentofu.org/providers/integrations/github/latest/docs/resources/actions_environment_secret", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/github-restore-drill.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Reads the age identity of the backups from Secret Manager with a federated token, hands it to the check of the backup as a private file and removes it"
		reason:     "No action both reads a secret of Secret Manager into a private file and removes it when a later step fails; google-github-actions/get-secretmanager-secrets would put the value in an output of the job"
		alternatives: [
			{name: "google-github-actions/get-secretmanager-secrets", url: "https://github.com/google-github-actions/get-secretmanager-secrets", read: "2026-12-10"},
			{name: "the REST interface of Secret Manager through curl in a step", url: "https://cloud.google.com/secret-manager/docs/reference/rest/v1/projects.secrets.versions/access", read: "2026-12-10"},
		]
	}
	"shared/tools/src/bin/dora-report.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Computes the four DORA measures per week from the deploy runs on main and the merged pull requests of GitHub"
		reason:     "The maintained tools read the measures from a hosted service or a database with its own agent; the monorepo has two sources, both on GitHub, and a definition of its own (what a deployment is), so the command is a pure computation over what `gh api` returns"
		alternatives: [
			{name: "Four Keys of Google", url: "https://github.com/dora-team/fourkeys", read: "2026-12-10"},
			{name: "the DORA metrics of GitHub's own insights", url: "https://docs.github.com/en/actions/administering-github-actions/viewing-github-actions-metrics", read: "2026-12-10"},
		]
	}
	"infrastructure/tools/src/bin/audit-check-break-glass.ts": {
		verdict:    "build"
		owner_role: "platform"
		purpose:    "Looks in the rule suites, the audit log of the organization and the log of the access manager for uses of the break-glass of the owners and writes one work record for them"
		reason:     "The platforms alert on a use inside their own consoles and to people; none writes a record into the backlog of this repository, and the record must name what and when and never who or why, so the command reads three sources and keeps only that"
		alternatives: [
			{name: "audit log streaming of GitHub to a SIEM", url: "https://docs.github.com/en/enterprise-cloud@latest/admin/monitoring-activity-in-your-enterprise/reviewing-audit-logs-for-your-enterprise/streaming-the-audit-log-for-your-enterprise", read: "2026-12-10"},
			{name: "alerting on Privileged Access Manager audit logs", url: "https://cloud.google.com/iam/docs/pam-audit-logging", read: "2026-12-10"},
		]
	}
}
