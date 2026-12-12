// The vocabulary of the workflows of this repository, over shared/ci: a step is a pinned action or one
// call to a mise task (never a free `run:`), a job states its permissions and its timeout, a call of a
// reusable workflow takes its inputs and secrets from the callee's declaration, and a switch is
// compared with "true" in one place. It adds what the workflows here need and shared/ci does not
// say yet: the id and the environment of a step, the matrix and the outputs of a job, the defaults and
// the concurrency of a workflow. Each workflow is a value of #Workflow in this package, and
// generated/github-workflows-name.yml.cue writes one file of .github/workflows for each.
package pipeline

import (
	"list"

	"cue.dev/x/githubactions"

	"cocreiamo.dev/monorepo/shared/ci"
	"cocreiamo.dev/monorepo/shared/facts"
)

#Pin: =~"^[A-Za-z0-9_./-]+@[0-9a-f]{40}$" | =~"^\\./\\.github/actions/[a-z-]+$" | #SiteTool

// The actions of services/sites, which the reusable workflow of the sites checks out beside the site (at the commit of the run, or the one a caller of another repository pins).
#SiteTool: =~"^\\./\\.cache/tools/services/sites(/[a-z]+)?$"
#Task:     =~"^mise run (//[a-z./-]*:)?[a-z][a-z0-9:_-]*( -- .*)?$"
#Duration: int & >0 & <=360 | ci.#Expression

// A pinned action. `with` is the action's own inputs; the other fields are what GitHub allows on any step.
#Use: {
	id?:                  string
	name?:                string
	"if"?:                string
	"continue-on-error"?: bool
	"working-directory"?: string
	env?: [string]: string
	uses:  #Pin
	with?: {...}
	if uses == actions.uploadArtifact.uses {with: ci.#UploadArtifact}
}

// One call to a mise task: the command a person runs, the same one locally and in CI. The secrets and
// variables the task reads are passed by name in `env`.
#Run: {
	id?:                  string
	name?:                string
	"if"?:                string
	"continue-on-error"?: bool | ci.#Expression
	"working-directory"?: string
	env?: [string]: string
	run: #Task
}

#Step: #Use | #Run

// The secrets of a set of shared/facts as the environment of a step that reads them: the names come
// from the one list the typed command reads through `requireEnv`.
secretEnv: {for set, names in facts.secretSets {(set): {for n in names {(n): "${{ secrets.\(n) }}"}}}}

// The Environments of shared/facts by name: a workflow that enters one writes `environmentOf.<name>`, so a name that is not a fact does not evaluate.
environmentOf: {for name, _ in facts.environments {(name): name}}

#Strategy: {
	failFast: bool | *false
	matrix:   {...}
	out:      {"fail-fast": failFast, "matrix": matrix}
}

#Job: {
	name?:          string
	runsOn:         ci.#Runner | *"ubuntu-24.04"
	timeoutMinutes: #Duration
	permissions:    ci.#Permissions
	environment?:   string
	concurrency?:   ci.#Concurrency
	when?:          string
	needs?:         [...string]
	strategy?:      #Strategy
	env: [string]:     string
	outputs: [string]: string
	defaultsWorkingDirectory?: string
	steps:                     [#Step, ...#Step]
	// A job that may write attestations releases an artefact: it attests both its provenance and its bill
	// of materials, itself or through the composite action of the Workers
	// (requirement releasedArtefactsCarryProvenanceAndBillOfMaterials).
	_uses: [for s in steps if s.uses != _|_ {s.uses}]
	if permissions.attestations != _|_ if permissions.attestations == "write" {
		_attested: {provenance: true, billOfMaterials: true} & {
			provenance:      list.Contains(_uses, actions.attestBuildProvenance.uses) || list.Contains(_uses, attestWorker)
			billOfMaterials: (list.Contains(_uses, actions.attest.uses) && list.Contains(_uses, actions.sbom.uses)) || list.Contains(_uses, attestWorker)
		}
	}
	out: {
		if name != _|_ {"name": name}
		"runs-on":         runsOn
		"timeout-minutes": timeoutMinutes
		"permissions":     permissions
		if environment != _|_ {"environment": environment}
		if concurrency != _|_ {"concurrency": concurrency.out}
		if when != _|_ {"if": when}
		if needs != _|_ {"needs": needs}
		if strategy != _|_ {"strategy": strategy.out}
		if len(outputs) > 0 {"outputs": outputs}
		if defaultsWorkingDirectory != _|_ {"defaults": run: "working-directory": defaultsWorkingDirectory}
		if len(env) > 0 {"env": env}
		"steps": steps
	}
}

// The composite action that bundles a Worker and attests its provenance and its bill of materials.
attestWorker: "./.github/actions/attest-worker"

// The step every job starts with.
harden: #Use & {uses: actions.hardenRunner.uses, with: "egress-policy": "audit"}

checkout: #Use & {uses: actions.checkout.uses, with: "persist-credentials": false}

// A checkout that keeps no credential, with the inputs the step names.
#Checkout: #Use & {uses: actions.checkout.uses, with: {"persist-credentials": false, ...}}

// The tools of a folder, installed from its lock file, with the retries of the composite action of this repository.
installTools: {for folder in ["root", "infrastructure"] {
	(folder): #Use & {
		uses: "./.github/actions/install-tools"
		with: {"folder": [if folder == "root" {"."}, folder][0], "mise-version": miseVersion}
	}
}}

// A job that calls a reusable workflow of the same commit (or of another repository, pinned): its inputs come
// from the callee's declaration, so a caller that omits what the callee needs is an error of this file; the
// secrets of an Environment reach the callee only through `inherit`, as the declaration says.
#Call: {
	reusable: ci.#Reusable
	with: {
		for k, v in reusable.inputs {
			let _value = [
				if v.type == "string" {string},
				if v.type == "boolean" {bool},
				number,
			][0]
			if v.required {(k): _value | ci.#Expression}
			if !v.required {(k)?: _value | ci.#Expression}
		}
	}
	permissions:  ci.#Permissions
	concurrency?: ci.#Concurrency
	when?:        string
	needs?:       [...string]
	strategy?:    #Strategy
	out: {
		"uses": [
			if reusable.source == _|_ {"./\(reusable.file)"},
			"\(reusable.source.repository)/\(reusable.file)@\(reusable.source.ref)",
		][0]
		if len(with) > 0 {"with": with}
		if needs != _|_ {"needs": needs}
		if when != _|_ {"if": when}
		if strategy != _|_ {"strategy": strategy.out}
		"permissions": permissions
		if concurrency != _|_ {"concurrency": concurrency.out}
		if reusable.secrets.from == "environment" {"secrets": "inherit"}
		if reusable.secrets.from == "repository" {"secrets": {for s in reusable.secrets.names {(s): "${{ secrets.\(s) }}"}}}
	}
}

#Workflow: {
	name: string
	// The comment at the top of the generated file: why the workflow exists, never what the steps do.
	about:     string
	reusable?: ci.#Reusable
	// What a reusable workflow hands back to its caller.
	outputs?: [string]: {description: string, value: string}
	on:                        ci.#On
	permissions:               ci.#Permissions
	defaultsWorkingDirectory?: string
	concurrency?:              ci.#Concurrency
	// What zizmor is told to accept in this file, because it is the design and not a mistake (zizmor.cue).
	accepts: [...("self-repository" | "secrets-inherit" | "github-app" | "dangerous-triggers")] | *[]
	jobs: [string]: #Job | #Call
	if reusable != _|_ {
		on: workflow_call: {
			inputs: {for k, v in reusable.inputs {(k): {description: v.description, type: v.type, required: v.required, if v.default != _|_ {default: v.default}}}}
			if reusable.secrets.from == "repository" {
				secrets: {for s in reusable.secrets.names {(s): required: true}}
			}
			if outputs != _|_ {"outputs": outputs}
		}
	}
	out: {
		"name":        name
		"on":          on
		"permissions": permissions
		// A step with no shell runs as `bash -e {0}`, without pipefail; only `bash` runs as `bash -eo pipefail {0}`.
		"defaults": run: {
			"shell": "bash"
			if defaultsWorkingDirectory != _|_ {"working-directory": defaultsWorkingDirectory}
		}
		if concurrency != _|_ {"concurrency": concurrency.out}
		"jobs": {for k, j in jobs {(k): j.out}}
	}
	// What GitHub's own schema says of the result.
	rendered: githubactions.#Workflow & out
}

// Every workflow that is generated, by its file name without the extension: each file of this package declares its own beside its definition (requirement aRegisterEveryLaneAddsToHoldsOneEntryPerFile), so two changes that add different workflows never edit the same line.
workflows: [string]: #Workflow
