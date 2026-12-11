// The vocabulary every workflow of the monorepo is written in, and the one place a workflow is
// checked at generation. A workflow is never written as YAML: it is a value of #Workflow (or of
// #ReusableWorkflow), and `mise run generate` writes the YAML from it. What the vocabulary
// forbids cannot be generated:
//
//   - a step is a pinned action (#Use) or one call to a mise task (#Task): there is no free `run:`;
//   - a job states its permissions and its timeout;
//   - a call of a reusable workflow (#CallJob) takes its `with:` from the callee's declared inputs
//     and its `secrets:` from the callee's declared secrets, so a caller that omits what the callee
//     reads is not a smaller workflow, it is an error of this file;
//   - the switch of a deploy is a #Switch, never the string "true" written beside a variable name.
//
// The shape of what is written is also checked against the schema GitHub publishes
// (cue.dev/x/githubactions), in #Rendered.
package ci

import (
	"strings"

	"cue.dev/x/githubactions"
)

// The name of a secret, a variable or an input: the characters GitHub allows.
#SecretName: =~"^[A-Z][A-Z0-9_]*$"

#Permissions: [string]: "read" | "write" | "none"

// A runner image named by its version, never a moving label such as ubuntu-latest or an expression
// (requirement everyRunnerImageIsNamedByVersion).
#Runner: =~"^[a-z]+-[0-9]+(\\.[0-9]+)*(-[a-z0-9]+)*$"

// The days an uploaded artifact is kept at most: the threshold maxRetentionDays of the requirement
// everyUploadedArtifactIsKeptBriefly (a test compares the two).
#MaxRetentionDays: 7

// The inputs of the upload of an artifact: its retention is required, so the default of ninety days
// cannot be generated.
#UploadArtifact: {
	"retention-days"!: int & >0 & <=#MaxRetentionDays
	...
}

// A boolean switch kept in a repository variable. The workflow compares the variable with the
// string "true" in one place, here, and nowhere else.
#Switch: {
	variable: #SecretName
	expr:     "vars.\(variable) == 'true'"
}

// A call of a pinned action.
#Use: {
	name?: string
	uses:  =~"^[A-Za-z0-9_./-]+@[0-9a-f]{40}$"
	with?: {...}
	if uses == actions.uploadArtifact.uses {with: #UploadArtifact}
	when?: string
	out: {
		if name != _|_ {"name": name}
		"uses": uses
		if with != _|_ {"with": with}
		if when != _|_ {"if": when}
	}
}

// One call of a mise task: the same command a person runs locally. `secrets` are the names the
// task reads from its environment; the step passes each from the secrets of the run.
#Task: {
	name?:   string
	task:    =~"^[a-z][a-z0-9:_-]*$"
	args:    [...string] | *[]
	secrets: [...#SecretName] | *[]
	env: [string]: string
	when?:             string
	workingDirectory?: string
	_tail:             [if len(args) > 0 {" -- " + strings.Join(args, " ")}, ""][0]
	_environment: {
		for k, v in env {(k): v}
		for s in secrets {(s): "${{ secrets.\(s) }}"}
	}
	out: {
		if name != _|_ {"name": name}
		if when != _|_ {"if": when}
		if workingDirectory != _|_ {"working-directory": workingDirectory}
		if len(_environment) > 0 {"env": _environment}
		run: "mise run \(task)\(_tail)"
	}
}

#Step: #Use | #Task

#Concurrency: {
	group:            string
	cancelInProgress: bool | string
	out:              {"group": group, "cancel-in-progress": cancelInProgress}
}

#Job: {
	name?:          string
	runsOn:         #Runner | *"ubuntu-24.04"
	timeoutMinutes: int & >0 & <=60
	permissions:    #Permissions
	environment?:   string
	concurrency?:   #Concurrency
	when?:          string
	needs?:         [...string]
	env: [string]: string
	steps: [#Step, ...#Step]
	out: {
		if name != _|_ {"name": name}
		"runs-on":         runsOn
		"timeout-minutes": timeoutMinutes
		"permissions":     permissions
		if environment != _|_ {"environment": environment}
		if concurrency != _|_ {"concurrency": concurrency.out}
		if when != _|_ {"if": when}
		if needs != _|_ {"needs": needs}
		if len(env) > 0 {"env": env}
		"steps": [for s in steps {s.out}]
	}
}

// What a reusable workflow declares: its inputs, and where its secrets come from. The callee's
// `on.workflow_call` and every caller's `with:` and `secrets:` are derived from this one value.
#Reusable: {
	file: =~"^\\.github/workflows/[a-z][a-z0-9-]*\\.yml$"
	// Set when the workflow is of another repository, pinned to a commit; absent for one of this repository.
	source?: {
		repository: =~"^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$"
		ref:        =~"^[0-9a-f]{40}$"
	}
	inputs: [string]: {
		type:        "string" | "boolean" | "number"
		description: string
		required:    bool | *false
		default?:    _
	}
	// A reusable workflow sees no secret its caller does not pass, and the secrets of an
	// Environment reach it only through `inherit` (skills/using-github-actions, rule 11):
	//   none        the callee reads no secret (a build);
	//   environment the callee's job names an Environment and reads its secrets;
	//   repository  the callee reads secrets of the repository, passed one by one.
	secrets: {from: "none", names: []} | {from: "environment", names: [#SecretName, ...#SecretName]} | {from: "repository", names: [#SecretName, ...#SecretName]}
}

#Expression: =~"^\\$\\{\\{ .* \\}\\}$"

// A job that calls a reusable workflow of the same commit.
#CallJob: {
	reusable: #Reusable
	// An input is a value of its declared type or an expression of the run.
	with: {
		for k, v in reusable.inputs {
			let _value = [
				if v.type == "string" {string},
				if v.type == "boolean" {bool},
				number,
			][0]
			if v.required {(k): _value | #Expression}
			if !v.required {(k)?: _value | #Expression}
		}
	}
	permissions:  #Permissions
	concurrency?: #Concurrency
	when?:        string
	needs?:       [...string]
	out: {
		"uses": [
			if reusable.source == _|_ {"./\(reusable.file)"},
			"\(reusable.source.repository)/\(reusable.file)@\(reusable.source.ref)",
		][0]
		if len(with) > 0 {"with": with}
		if needs != _|_ {"needs": needs}
		if when != _|_ {"if": when}
		"permissions": permissions
		if concurrency != _|_ {"concurrency": concurrency.out}
		if reusable.secrets.from == "environment" {"secrets": "inherit"}
		if reusable.secrets.from == "repository" {"secrets": {for s in reusable.secrets.names {(s): "${{ secrets.\(s) }}"}}}
	}
}

#On: {
	pull_request?:      _
	push?:              _
	merge_group?:       _
	workflow_run?:      _
	workflow_dispatch?: _
	schedule?:          _
	workflow_call?:     _
}

#Workflow: {
	name: string
	// The comment at the top of the generated file: why the workflow exists, never what the
	// steps do (the steps are the documentation).
	about: string
	// Set for a reusable workflow: its `on.workflow_call` is written from it, and the secrets its
	// steps read must be among the ones it declares.
	reusable?:   #Reusable
	on:          #On
	permissions: #Permissions
	jobs: [string]: #Job | #CallJob
	if reusable != _|_ {
		on: workflow_call: {
			inputs: {for k, v in reusable.inputs {(k): {description: v.description, type: v.type, required: v.required, if v.default != _|_ {default: v.default}}}}
			if reusable.secrets.from == "repository" {
				secrets: {for s in reusable.secrets.names {(s): required: true}}
			}
		}
		jobs: [string]: {steps: [...{secrets?: [...or(reusable.secrets.names)]}]}
	}
	out: {
		"name":        name
		"on":          on
		"permissions": permissions
		// A step with no shell runs as `bash -e {0}`, without pipefail; only `bash` runs as `bash -eo pipefail {0}`
		// (requirement everyWorkflowStepRunsBashWithPipefail).
		"defaults": run: shell: "bash"
		"jobs": {for k, j in jobs {(k): j.out}}
	}
	// What GitHub's own schema says of the result.
	rendered: githubactions.#Workflow & out
}

#ReusableWorkflow: #Workflow & {reusable: #Reusable}
