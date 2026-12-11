package pipeline

import (
	"list"
	"cocreiamo.dev/monorepo/shared/ci"
)

// check.yml: sets up the tool runner, installs the tools of one folder from its lock file and runs one task.
checkReusable: ci.#Reusable & {
	file: ".github/workflows/check.yml"
	inputs: {
		folder:               {type: "string", description: "The folder of the monorepo to check, for example `services/status`", required: true}
		task:                 {type: "string", description: "The task to run in the folder", default: "check"}
		arguments:            {type: "string", description: "Arguments of the task, separated by spaces", default: ""}
		"write-output":       {type: "boolean", description: "Whether the lines the task prints, as name=value, are the outputs of this workflow", default: false}
		"mise-version":       {type: "string", description: "Exact version of mise to set up", required: true}
		"cache-path":         {type: "string", description: "Directory to cache between runs; empty for no cache", default: ""}
		"cache-key-file":     {type: "string", description: "File whose hash is the end of the cache key (the pin of the tool is in it)", default: "mise.toml"}
		"cache-key-variable": {type: "string", description: "Name of the cache: the start of its key, as the pinned variable it holds the tool of", default: ""}
		"timeout-minutes":    {type: "number", description: "The budget of the commit moment on this machine class, in minutes; the job fails beyond it", default: 360}
	}
	secrets: {from: "none", names: []}
}

// A run on the default branch (a push, or a start by hand from it) is the only one that saves a cache.
_onDefaultBranch: "(github.event_name == 'push' || github.event_name == 'workflow_dispatch') && github.ref == format('refs/heads/{0}', github.event.repository.default_branch)"

_cacheKey: "${{ runner.os }}-${{ runner.arch }}"

_checkDownloads: #Downloads & {scope: "${{ inputs.folder }}-${{ inputs.task }}"}

workflows: "check": checkWorkflow

checkWorkflow: #Workflow & {
	reusable: checkReusable
	name:     "Check"
	about: """
		Reusable: sets up the tool runner at the given version and runs `mise run check` (or the `task`
		given) in one folder of the monorepo, with the tools of the folder's own `mise.lock`. The checks
		that span the folders (workflows, licences, secrets, the generated files) are those of the `root`
		job of ci.yml. The caller gives the triggers, including the merge queue.

		The tools are installed by the composite action of this repository, which retries a download that
		arrives wrong; the downloaded archives are kept under a key of the system, the task runner and
		the lock file, and only a push to the default branch, or a start by hand from it, saves them.
		"""
	outputs: {
		components: {description: "The components the task named, when it writes them", value: "${{ jobs.check.outputs.components }}"}
		checks:     {description: "The jobs that check the components the task named (a list of folder and task), when it writes them", value: "${{ jobs.check.outputs.checks }}"}
		tests:      {description: "The affected test targets the task named, when it writes them", value: "${{ jobs.check.outputs.tests }}"}
	}
	on: {}
	permissions: contents: "read"
	accepts: ["self-repository"]
	jobs: check: #Job & {
		timeoutMinutes: "${{ inputs.timeout-minutes }}"
		permissions: contents: "read"
		outputs: {
			components: "${{ steps.task.outputs.components }}"
			checks:     "${{ steps.task.outputs.checks }}"
			tests:      "${{ steps.task.outputs.tests }}"
		}
		steps: list.Concat([[
			harden,
			#Use & {uses: actions.checkout.uses, with: {"fetch-depth": 0, "persist-credentials": false}},
			#Use & {uses: "./.github/actions/install-tools", with: {folder: "${{ inputs.folder }}", "mise-version": "${{ inputs.mise-version }}"}},
			#Use & {"if": "inputs.cache-path != '' && inputs.cache-key-variable != ''", uses: actions.cache.uses, with: {path: "${{ inputs.cache-path }}", key: "cache-${{ inputs.cache-key-variable }}-${{ hashFiles(inputs.cache-key-file) }}"}},
			// The exports of the model fixtures of the tests (`.cache/model-exports`): each is a run of the pilot of tens of seconds on a loaded runner, and each file is named by the digest of every input of its export, so a stale entry is never read, only unused.
			#Use & {id: "exports-restore", uses: actions.cacheRestore.uses, with: {
				path:           ".cache/model-exports"
				key:            "model-exports-\(_cacheKey)-${{ hashFiles('mise.toml', 'shared/tools/src/lib/sysml-export.ts', 'shared/tools/src/lib/sysml-pilot.ts', 'shared/core/src/sysml.ts', 'shared/requirements/traceability.sysml') }}"
				"restore-keys": "model-exports-\(_cacheKey)-"
			}},
		], _checkDownloads.restore, [
			#Run & {
				id: "task"
				env: {
					WRITE_OUTPUT: "${{ inputs.write-output }}"
					TASK:         "${{ inputs.task }}"
					ARGUMENTS:    "${{ inputs.arguments }}"
					// Tools that download from GitHub (the rulesets of tflint) are limited per address without a token, and the shared runners share addresses. This token only reads the repository (the job's permissions).
					GITHUB_TOKEN: "${{ github.token }}"
				}
				"working-directory": "${{ inputs.folder }}"
				run:                 "mise run //:ci:run"
			},
			// The Bazel server outlives the task; left running, the runner's cleanup of orphan processes waited on it past the job's limit and the leg was cancelled after its check had passed. A folder without Bazel has no server to stop, which is not a failure.
			#Run & {"if": "always()", "working-directory": "${{ inputs.folder }}", run: "mise run //:ci:stop-bazel"},
			#Use & {id: "exports-save", "if": "success() && steps.exports-restore.outputs.cache-hit != 'true' && \(_onDefaultBranch)", uses: actions.cacheSave.uses, with: {path: ".cache/model-exports", key: "${{ steps.exports-restore.outputs.cache-primary-key }}"}},
		], _checkDownloads.save])
	}
}
