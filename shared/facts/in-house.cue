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
	"shared/bazel/node.bzl": {
		verdict:     "shrink"
		owner_role:  "platform"
		purpose:     "The npm packages of the monorepo in Bazel: the links to the npm store, the type check and the Vitest run of each TypeScript package, with nothing installed on the machine"
		keeps:       "only what Gazelle cannot see: the Vitest run of a package and the files it reads at run time (the sources of shared/core and the JSON Schemas, in one list), reached through `# gazelle:map_kind npm_link_all_packages node_package`; and shared/bazel/typescript.bzl (`# gazelle:map_kind ts_project`): a ts_project that emits nothing gives no types to its importers, so in Bazel each package emits only its declarations; Node strips the types at run time, so nothing is transpiled"
		replaced_by: "Gazelle (aspect_gazelle_prebuilt, Aspect's JS/TS language) writes the BUILD files of the TypeScript packages and keeps them (`mise run generate`, checked by `generate:check`); rules_ts `ts_project` type-checks every package with the TypeScript of the lock (the native compiler, noEmit), as a Bazel test: TypeScript is no longer checked beside Bazel by a tsc of the machine. The founder decided that Bazel stays and TypeScript is not an outlier beside it."
		remaining:   "the three Workers of services/ are not yet type-checked in Bazel: their types are generated by wrangler into .cache/, and the helpers of services/ import the vitest of the root, which the pnpm lock does not link at the root"
		alternatives: [
			{name: "rules_ts ts_project (aspect_rules_ts 3.10.1, TypeScript 7 native compiler)", url: "https://github.com/aspect-build/rules_ts/blob/v3.10.1/docs/transpiler.md", read: "2026-12-10"},
			{name: "Aspect Gazelle, JavaScript/TypeScript language", url: "https://github.com/aspect-build/aspect-gazelle/tree/main/language/js", read: "2026-12-10"},
			{name: "aspect_gazelle_prebuilt", url: "https://github.com/aspect-build/aspect-gazelle/tree/main/prebuilt", read: "2026-12-10"},
			{name: "aspect_rules_js js_test and npm_link_all_packages", url: "https://github.com/aspect-build/rules_js", read: "2026-12-10"},
		]
	}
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
	"shared/tools/src/bin/workflows-check.ts":        _seed & {purpose: "The typed command workflows-check of shared/tools; purpose to be written by the census"}
	"infrastructure/tools/src/bin/pipeline-scope.ts": _seed & {purpose: "The typed command pipeline-scope of infrastructure/tools; purpose to be written by the census"}
	"shared/tools/src/bin/third-party-update.ts":     _seed & {purpose: "The typed command third-party-update of shared/tools; purpose to be written by the census"}
	"shared/tools/src/bin/worktrees-tool.ts":         _seed & {purpose: "Keeps worktrees sparse, removes the finished ones and orphaned output bases, and reports the disk against its budget"}
}
