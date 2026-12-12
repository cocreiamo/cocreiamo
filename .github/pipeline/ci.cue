package pipeline

import (
	"list"
	"strings"
	"cocreiamo.dev/monorepo/shared/ci"
)

// A call of check.yml for a folder and a task, with the version of the tool runner of the whole repository.
#Check: #Call & {
	reusable: checkReusable
	permissions: {contents: "read", "id-token": "write"}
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
				"read-token":      true
				"test-results":    "bazel"
				arguments:         "${{ github.event.pull_request.base.sha || github.event.merge_group.base_sha || github.event.before }} ${{ needs.changes.outputs.tests }}"
				"timeout-minutes": 30
			}
		}
		// What spans the folders: licences, secrets, workflows, the generated files, the root files.
		root:            #Check & {"when": fullRun, with: {folder: ".", "read-token": true, task: "root:check", "timeout-minutes": 10}}
		links:           #Check & {"when": fullRun, with: {folder: ".", "read-token": true, task: "links:check", "timeout-minutes": 10}}
		vulnerabilities: #Check & {"when": fullRun, with: {folder: ".", task: "vulnerabilities:scan", "timeout-minutes": 15}}
		// The checks of each affected component that are not yet Bazel targets: the model, the lint, the trace. A folder with the task `static:check` (shared/) runs only those here; its tests are `whole-tree`.
		folders: #Check & {
			needs:    ["changes"]
			"when":   "needs.changes.outputs.components != '[]'"
			strategy: {matrix: include: "${{ fromJSON(needs.changes.outputs.checks) }}"}
			with: {
				folder:               "${{ matrix.folder }}"
				task:                 "${{ matrix.task }}"
				"read-token":         true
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
