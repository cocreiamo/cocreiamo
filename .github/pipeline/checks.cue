// The workflows that run the checks of the folders: the reusable one every folder is checked by, the one CI of
// the monorepo that calls it, the slow measurements and the weekly checks.
package pipeline

import (
	"list"
	"strings"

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
	}
	secrets: {from: "repository", names: facts.secretSets.flakyTestsUpload}
}

// A run on the default branch (a push, or a start by hand from it) is the only one that saves a cache.
_onDefaultBranch: "(github.event_name == 'push' || github.event_name == 'workflow_dispatch') && github.ref == format('refs/heads/{0}', github.event.repository.default_branch)"

_cacheKey: "${{ runner.os }}-${{ runner.arch }}"

_checkDownloads: #Downloads & {scope: "${{ inputs.folder }}-${{ inputs.task }}"}

// Where a task that only runs tests writes its results (TEST_RESULTS_DIR, read by the Vitest configuration and by affected:test).
_testResults: "${{ inputs.test-results != '' && format('{0}/.cache/test-results', github.workspace) || '' }}"
_trunk:       facts.flow.flakyTests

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
			token:                   "${{ secrets.TRUNK_API_KEY }}"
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
		run:  "mise run //:ci:fail -- the tests failed and Trunk Flaky Tests did not hold every failure in quarantine"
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
				// A task that only runs tests may fail and still pass the job: the steps of _flakyTests decide.
				"continue-on-error": "${{ inputs.test-results != '' }}"
				env: {
					TEST_RESULTS_DIR: _testResults
					WRITE_OUTPUT:     "${{ inputs.write-output }}"
					TASK:             "${{ inputs.task }}"
					ARGUMENTS:        "${{ inputs.arguments }}"
					// Tools that download from GitHub (the rulesets of tflint) are limited per address without a token, and the shared runners share addresses. This token only reads the repository (the job's permissions).
					GITHUB_TOKEN: "${{ github.token }}"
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

// A call of check.yml for a folder and a task, with the version of the tool runner of the whole repository.
#Check: #Call & {
	reusable: checkReusable
	permissions: contents: "read"
	with: "mise-version":  miseVersion
}

// The jobs of ci.yml that a change may skip, and those only the full CI runs (downloads.cue).
_skippable: "folders, whole-tree, www-site, plan"
_fullOnly:  [for name, _ in ciWorkflow.jobs if !list.Contains(stacked.ci, name) {name}]
// The speed rule of a job of the folders (the threshold maxCommitMomentSeconds of the model); a job never gets a larger budget: a suite longer than it is split into parallel jobs.
_folderMinutes: 5
// The parallel jobs the tests of the typed code are split into, so that each fits _folderMinutes (decision 2026-12-11-flow-without-hotspots).
_typedTestShards: 8

_ciConcurrency: ci.#Concurrency & {group: "ci-${{ github.event.pull_request.number || github.sha }}", cancelInProgress: "${{ github.event_name == 'pull_request' }}"}

workflows: "ci": ciWorkflow

ciWorkflow: #Workflow & {
	name: "ci"
	about: """
		The one CI of the monorepo. GitHub reads workflows only from this directory, so every folder is
		checked from here. Bazel says what a change affects, and the comparison with the merge base
		(target-determinator) is made once, in the `changes` job: it names the components with an
		affected target, whose own checks the `folders` jobs run, and the test targets, which the
		`affected` job tests in the sandbox of Bazel. The `root` job runs the checks that span the
		folders, and `required` is the one job the ruleset requires: it passes when every job that ran
		passed, so a folder is added or renamed without touching the ruleset. It holds no secret and no
		cloud credential, so it is safe for pull requests from forks; the one secret it passes is the key
		that only uploads test results to Trunk Flaky Tests, which a fork never receives.
		"""
	on: {
		pull_request: {}
		// The merge queue tests a change on top of the ones before it: the checks are required there too.
		merge_group: {}
		push: branches: ["main"]
	}
	permissions: contents: "read"
	concurrency: _ciConcurrency
	accepts:     ["self-repository", "secrets-inherit"]
	jobs: {
		required: #Job & {
			"when":         "always()"
			timeoutMinutes: 5
			permissions:    {}
			needs:          ["changes", "root", "affected", "links", "vulnerabilities", "plan", "folders", "whole-tree", "www-site"]
			steps: [
				harden,
				// A skipped job is a component the change did not reach.
				#Use & {uses: actions.gateOfJobs.uses, with: {jobs: "${{ toJSON(needs) }}", "allowed-skips": "${{ (\(fullRun)) && '\(_skippable)' || '\(_skippable), \(strings.Join(_fullOnly, ", "))' }}"}},
			]
		}
		// The plan of the units a change touches (plan.yml): it succeeds saying so when there is nothing to plan, so a red plan is the only reason it blocks. It runs in the merge queue too; a pull request from a fork and a push skip it.
		plan: #Call & {
			reusable:    planReusable
			permissions: {contents: "read", "id-token": "write", "pull-requests": "write"}
		}
		// The components and the test targets the change affects, from one comparison; a change that cannot be compared (the first push) affects every component and every test.
		changes: #Check & {
			with: {
				folder:            "."
				task:              "//shared:components:show"
				arguments:         "${{ github.event.pull_request.base.sha || github.event.merge_group.base_sha || github.event.before }} --tests"
				"write-output":    true
				"timeout-minutes": 15
			}
		}
		// The test targets the change affects, as `changes` found them, run in the sandbox of Bazel.
		affected: #Check & {
			needs: ["changes"]
			with: {
				folder:            "."
				task:              "affected:test"
				arguments:         "${{ github.event.pull_request.base.sha || github.event.merge_group.base_sha || github.event.before }} ${{ needs.changes.outputs.tests }}"
				"timeout-minutes": 30
				"test-results":    "bazel"
			}
		}
		// What spans the folders: licences, secrets, workflows, the generated files, the root files.
		root:            #Check & {"when": fullRun, with: {folder: ".", task: "root:check", "timeout-minutes": 10}}
		links:           #Check & {"when": fullRun, with: {folder: ".", task: "links:check", "timeout-minutes": 10}}
		vulnerabilities: #Check & {"when": fullRun, with: {folder: ".", task: "vulnerabilities:scan", "timeout-minutes": 15}}
		// The checks of each affected component that are not yet Bazel targets: the model, the lint, the trace. A folder with the task `static:check` (shared/) runs only those here; its tests are `whole-tree`.
		folders: #Check & {
			needs:    ["changes"]
			"when":   "needs.changes.outputs.components != '[]'"
			strategy: {matrix: include: "${{ fromJSON(needs.changes.outputs.checks) }}"}
			with: {
				folder:               "${{ matrix.folder }}"
				task:                 "${{ matrix.task }}"
				"cache-path":         "shared/.cache/sysml-pilot"
				"cache-key-variable": "SYSML_PILOT_VERSION"
				"timeout-minutes":    _folderMinutes
			}
		}
		// The tests of the typed code of every workspace (`typed:test`) read the model and files of the whole tree, which no change of another folder names, so every change runs them, without waiting for `changes`, and `root` does not run them again. One run is longer than the budget of a folder job, so vitest splits the test files of each workspace across parallel jobs (`--shard`).
		"whole-tree": #Check & {
			strategy: {matrix: shard: list.Range(1, _typedTestShards+1, 1)}
			with: {
				folder:               "."
				task:                 "typed:test"
				arguments:            "--shard=${{ matrix.shard }}/\(_typedTestShards)"
				"test-results":       "junit"
				"cache-path":         "shared/.cache/sysml-pilot"
				"cache-key-variable": "SYSML_PILOT_VERSION"
				"timeout-minutes":    _folderMinutes
			}
		}
		// The site of www: built, tested and checked by the workflow of a site, which publishes it on a push to main from the Environment only main enters (its token is handed over by the sites unit).
		"www-site": #Call & {
			reusable: siteReusable
			needs:    ["changes"]
			"when":   "contains(fromJSON(needs.changes.outputs.components), 'www')"
			// The status page asks a token of the run (id-token), which names this repository to the monitor; the attestation of the site's build provenance needs id-token and attestations.
			permissions: {contents: "read", "id-token": "write", attestations: "write"}
			with:        {"working-directory": "www", status: true, attest: true}
		}
	}
}

workflows: "coverage": coverageWorkflow

coverageWorkflow: #Workflow & {
	name: "Coverage"
	about: """
		The slow measurements of statement coverage, each in a job of its own so that no folder check carries
		them (requirements statementCoverageHasAFloor and coverageFloorsFollowTheMeasure). Each task fails below
		the floor of its folder and when the measure is more than a point above it. The Workers measure inside
		their own check; www and releases hold no code that a coverage tool can measure.
		"""
	on:          {push: branches: ["main"], workflow_dispatch: {}}
	permissions: {}
	concurrency: {group: "coverage-${{ github.sha }}", cancelInProgress: false}
	accepts:     ["self-repository"]
	jobs: {
		shared:         #Check & {with: {folder: "shared", task: "test-coverage", "timeout-minutes": 30}}
		infrastructure: #Check & {with: {folder: "infrastructure", task: "test-coverage", "timeout-minutes": 20}}
		architecture:   #Check & {with: {folder: "architecture", task: "test-coverage", "timeout-minutes": 10}}
	}
}

workflows: "weekly": weeklyWorkflow

weeklyWorkflow: #Workflow & {
	name: "Weekly"
	about: """
		The checks whose answer changes without a commit: links to the outside and newly disclosed
		vulnerabilities, work branches older than their limit and the time the commit moment takes
		(requirements linksInDocumentsResolve, artefactsAndDependenciesAreScannedForKnownVulnerabilities,
		workBranchesAreShortLived and criticalPathOfTheCommitMomentWithinBudget).
		"""
	on:          {schedule: [{cron: "23 5 * * 1"}], workflow_dispatch: {}}
	permissions: {}
	accepts:     ["self-repository"]
	jobs: {
		links:           #Check & {with: {folder: ".", task: "links:check-external", "timeout-minutes": 20}}
		vulnerabilities: #Check & {with: {folder: ".", task: "vulnerabilities:scan", "timeout-minutes": 15}}
		"critical-path": #Check & {with: {folder: ".", task: "ci:check-critical-path", "timeout-minutes": 10}}
		branches:        #Check & {with: {folder: ".", task: "branches:check-age", "timeout-minutes": 10}}
	}
}

// site.yml is called by ci.yml and www-site.yml and, pinned to a commit, by the sites of the private monorepo: its
// inputs and the secrets of its Environment are declared here, once, and every caller of this repository derives
// from them. The workflow itself is not generated yet (it holds the steps that run in a repository that has no
// task runner); a contract test compares this declaration with the file.
siteReusable: ci.#Reusable & {
	file: ".github/workflows/site.yml"
	inputs: {
		environment:         {type: "string", description: "The Environment of the calling repository that holds the bucket's name and its token", default: "publish"}
		"working-directory": {type: "string", description: "The folder of the monorepo that holds the site (its package.json and status.toml)", default: "."}
		folder:              {type: "string", description: "The folder, inside the working directory, the build writes the site to", default: "_site"}
		headers:             {type: "string", description: "JSON file of the headers the site adds to the common ones; empty for none", default: "headers.json"}
		hosts:               {type: "string", description: "JSON file declaring each host the site may name, with its reason; empty or absent for none", default: "hosts.json"}
		rollback:            {type: "boolean", description: "Roll the live site back instead of building it; for a run a person starts", default: false}
		version:             {type: "string", description: "With rollback, the version to go back to; empty for the one before the live one", default: ""}
		status:              {type: "boolean", description: "The site has a status page; the caller then grants the job id-token write", default: false}
		"tools-ref":         {type: "string", description: "The commit of cocreiamo/cocreiamo the actions of services/sites are taken from; empty for the commit of the run, which a caller of another repository replaces with the commit it pins this workflow to", default: ""}
		attest:              {type: "boolean", description: "Attest the build provenance of the published site; the caller then grants the job id-token write and attestations write", default: false}
		"timeout-minutes":   {type: "number", description: "The budget of one job, in minutes; the job fails beyond it", default: 15}
	}
	secrets: {from: "environment", names: ["R2_ACCOUNT_ID", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY"]}
}

workflows: "www-site": wwwSiteWorkflow

wwwSiteWorkflow: #Workflow & {
	name: "Company site by hand"
	about: """
		Publishes the company site from main when a person asks, without a change to its files: the first
		publish after the pipeline moved here, a publish again, or a rollback to an earlier version. A push
		that changes www/ publishes through ci.yml; this calls the same reusable workflow, whose publishing
		job enters the Environment only from the default branch.
		"""
	on: workflow_dispatch: inputs: {
		rollback: {description: "Roll the live site back instead of building and publishing it", type: "boolean", default: false}
		version:  {description: "With rollback, the version to go back to; empty for the one before the live one", type: "string", default: ""}
	}
	permissions: contents: "read"
	accepts: ["self-repository", "secrets-inherit"]
	jobs: "publish-www": #Call & {
		reusable: siteReusable
		// The status page asks a token of the run (id-token), which names this repository to the monitor; the attestation of the site's build provenance needs id-token and attestations.
		permissions: {contents: "read", "id-token": "write", attestations: "write"}
		with:        {"working-directory": "www", status: true, attest: true, rollback: "${{ inputs.rollback }}", version: "${{ inputs.version }}"}
	}
}
