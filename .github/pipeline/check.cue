package pipeline

import (
	"list"

	"cocreiamo.dev/monorepo/shared/ci"
	"cocreiamo.dev/monorepo/shared/facts"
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
		"test-results":       {type: "string", description: "The test results the task writes, uploaded to Trunk Flaky Tests: `junit` (Vitest), `bazel` (the build event file of Bazel), or empty for a task that is not only tests", default: ""}
		"read-token":         {type: "boolean", description: "Whether the task is given the job token, to read GitHub: only a task that downloads from it or asks it; each such job costs the budget of the GitHub API", default: false}
	}
	// The key of Trunk is asked only once a collection is declared: a check of a pull request holds no secret before.
	secrets: [if _trunk.testCollection != "" {{from: "repository", names: facts.secretSets.flakyTestsUpload}}, {from: "none", names: []}][0]
}

// A run on the default branch (a push, or a start by hand from it) is the only one that saves a cache.
_onDefaultBranch: "(github.event_name == 'push' || github.event_name == 'workflow_dispatch') && github.ref == format('refs/heads/{0}', github.event.repository.default_branch)"

_cacheKey: "${{ runner.os }}-${{ runner.arch }}"

_checkDownloads: #Downloads & {scope: "${{ inputs.folder }}-${{ inputs.task }}"}

// Where a task that only runs tests writes its results (TEST_RESULTS_DIR, read by the Vitest configuration and by affected:test).
_testResults: "${{ inputs.test-results != '' && format('{0}/.cache/test-results', github.workspace) || '' }}"
_trunk:       facts.pullRequestFlow.flakyTests
_trunkToken:  [if _trunk.testCollection != "" {"${{ secrets.TRUNK_API_KEY }}"}, ""][0]

// The tests are run, their results go to Trunk Flaky Tests, and the job fails when a test failed that Trunk does not hold in quarantine, or the task failed with no test failed (the uploader then returns the status of the task). With no collection declared the upload never runs and a failed task fails the job as before; an upload that fails with the tests green (an outage of Trunk) never fails it.
_flakyTests: [
	#Use & {
		id:                  "flaky-tests"
		name:                "Upload the test results to Trunk Flaky Tests"
		"if":                "always() && inputs.test-results != '' && steps.task.outcome != 'skipped' && '\(_trunk.testCollection)' != ''"
		"continue-on-error": true
		uses:                actions.trunkUploader.uses
		with: {
			"org-slug":              _trunk.orgSlug
			"test-collection-id":    _trunk.testCollection
			token:                   _trunkToken
			"junit-paths":           "${{ inputs.test-results == 'junit' && format('{0}/.cache/test-results/*.xml', github.workspace) || '' }}"
			"bazel-bep-path":        "${{ inputs.test-results == 'bazel' && format('{0}/.cache/test-results/bazel.json', github.workspace) || '' }}"
			"previous-step-outcome": "${{ steps.task.outcome }}"
			"cli-version":           _trunk.cliVersion
			"trunk-cli-version":     _trunk.trunkCliVersion
		}
	},
	#Run & {
		name: "Fail on a failure Trunk does not hold in quarantine"
		"if": "inputs.test-results != '' && steps.task.outcome == 'failure' && steps.flaky-tests.outcome != 'success'"
		run:  "mise run //:ci:report-failure -- the tests failed and Trunk Flaky Tests did not hold every failure in quarantine"
	},
]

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
		// The token of the job is what the build cache verifies before it stores a write; only a push to the default branch writes (ci:setup-remote-cache).
		permissions: {contents: "read", "id-token": "write"}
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
			#Run & {run: "mise run //:ci:setup-remote-cache"},
			#Run & {
				id: "task"
				// A task that only runs tests may fail and still pass the job: the steps of _flakyTests decide.
				"continue-on-error": "${{ inputs.test-results != '' }}"
				env: {
					TEST_RESULTS_DIR: _testResults
					WRITE_OUTPUT: "${{ inputs.write-output }}"
					TASK:         "${{ inputs.task }}"
					ARGUMENTS:    "${{ inputs.arguments }}"
					// Tools that download from GitHub (the rulesets of tflint) are limited per address without a token, and the shared runners share addresses. This token only reads the repository (the job's permissions).
					GITHUB_TOKEN: "${{ inputs.read-token && github.token || '' }}"
				}
				"working-directory": "${{ inputs.folder }}"
				run:                 "mise run //:ci:run"
			},
			// The Bazel server outlives the task; left running, the runner's cleanup of orphan processes waited on it past the job's limit and the leg was cancelled after its check had passed. A folder without Bazel has no server to stop, which is not a failure.
			#Run & {"if": "always()", "working-directory": "${{ inputs.folder }}", run: "mise run //:ci:stop-bazel"},
		], _flakyTests, [
			#Use & {id: "exports-save", "if": "success() && steps.exports-restore.outputs.cache-hit != 'true' && \(_onDefaultBranch)", uses: actions.cacheSave.uses, with: {path: ".cache/model-exports", key: "${{ steps.exports-restore.outputs.cache-primary-key }}"}},
		], _checkDownloads.save])
	}
}
