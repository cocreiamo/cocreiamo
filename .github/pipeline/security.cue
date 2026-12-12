// The workflows of the scans and the checks that run on a trigger: they hold no logic of their own.
package pipeline

import (
	"list"

	"cocreiamo.dev/monorepo/shared/ci"
)

_concurrencyByRequest: ci.#Concurrency & {cancelInProgress: "${{ github.event_name == 'pull_request' }}"}

workflows: "pull-request": pullRequestWorkflow

pullRequestWorkflow: #Workflow & {
	name: "pull-request"
	about: """
		Both jobs are required checks of the main branch: the title of the pull request and the review of its
		dependencies. They hold no secret and no cloud credential, so they are safe for pull requests from forks.
		In the merge queue there is no pull request to look at: they succeed without work, so that the required
		checks report there too.
		"""
	on:          {pull_request: intoDefaultBranch & {types: ["opened", "edited", "reopened", "synchronize"]}, merge_group: {}}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "pull-request-${{ github.event.pull_request.number || github.sha }}"}
	jobs: {
		title: #Job & {
			name:           "Conventional Commits title"
			timeoutMinutes: 5
			permissions: "pull-requests": "read"
			steps: [harden, #Use & {"if": "github.event_name == 'pull_request'", uses: actions.semanticPullRequest.uses, env: GITHUB_TOKEN: "${{ secrets.GITHUB_TOKEN }}"}]
		}
		dependencies: #Job & {
			name:           "Dependency review"
			timeoutMinutes: 5
			permissions: contents: "read"
			steps: [
				harden,
				#Use & {"if": "github.event_name == 'pull_request'", uses: actions.checkout.uses, with: "persist-credentials": false},
				#Use & {"if": "github.event_name == 'pull_request'", uses: actions.dependencyReview.uses},
			]
		}
	}
}

workflows: "labeler": labelerWorkflow

labelerWorkflow: #Workflow & {
	name: "Labeler"
	about: """
		Labels a pull request by the top-level folders it changes (.github/labeler.yml). It runs on the pull
		request event, so a pull request from a fork, whose token cannot write, is not labelled.
		"""
	on: pull_request: intoDefaultBranch
	permissions: {}
	concurrency: {group: "labeler-${{ github.event.pull_request.number }}", cancelInProgress: true}
	jobs: label: #Job & {
		"when":         "github.event.pull_request.head.repo.full_name == github.repository"
		timeoutMinutes: 5
		permissions:    {contents: "read", "pull-requests": "write"}
		steps:          [harden, #Use & {uses: actions.labeler.uses, with: "sync-labels": true}]
	}
}

workflows: "auto-merge": autoMergeWorkflow

autoMergeWorkflow: #Workflow & {
	name: "Auto-merge"
	about: """
		Puts a pull request in the merge queue as soon as it is ready, so that nobody switches auto-merge on by
		hand (requirement everyPullRequestIsQueuedByDefaultUnlessHeld). Not a draft, not from a fork (its token
		cannot write), not the update bot (which decides its own automerge: its one-way-door group never
		merges by itself), and not one labelled hold. The queue still waits for every required check.
		"""
	on: pull_request: intoDefaultBranch & {types: ["opened", "reopened", "ready_for_review"]}
	permissions: {}
	concurrency: {group: "auto-merge-${{ github.event.pull_request.number }}", cancelInProgress: true}
	jobs: enable: #Job & {
		"when": "github.event.pull_request.draft == false && github.event.pull_request.head.repo.full_name == github.repository && github.event.pull_request.user.login != 'renovate[bot]' && !startsWith(github.event.pull_request.head.ref, 'renovate/') && !contains(github.event.pull_request.labels.*.name, 'hold')"
		timeoutMinutes: 5
		permissions:    {contents: "write", "pull-requests": "write"}
		steps: [harden, #Use & {uses: actions.enableAutoMerge.uses, with: {"pull-request-number": "${{ github.event.pull_request.number }}"}}]
	}
}

workflows: "scorecard": scorecardWorkflow

scorecardWorkflow: #Workflow & {
	name:        "Scorecard"
	about:       "OpenSSF Scorecard of the monorepo, on a push to main and weekly."
	on:          {push: branches: ["main"], schedule: [{cron: "17 5 * * 1"}]}
	permissions: {}
	jobs: analysis: #Job & {
		timeoutMinutes: 5
		permissions:    {contents: "read", "id-token": "write"}
		steps:          [harden, checkout, #Use & {uses: actions.scorecard.uses, with: {results_file: "results.sarif", results_format: "sarif", publish_results: true}}]
	}
}

workflows: "codeql": codeqlWorkflow

codeqlWorkflow: #Workflow & {
	name:        "CodeQL"
	about:       "CodeQL over the languages of the monorepo, on a change, on main and weekly."
	on:          {pull_request: intoDefaultBranch, merge_group: {}, push: branches: ["main"], schedule: [{cron: "17 4 * * 1"}]}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "codeql-${{ github.event.pull_request.number || github.sha }}"}
	jobs: analyze: #Job & {
		timeoutMinutes: 60
		permissions:    {contents: "read", "security-events": "write"}
		strategy:       {matrix: language: ["actions", "javascript-typescript"]}
		steps: [
			harden,
			checkout,
			#Use & {uses: actions.codeqlInit.uses, with: {languages: "${{ matrix.language }}", "build-mode": "none", config: "paths-ignore:\n  - third_party\n"}},
			#Use & {uses: actions.codeqlAnalyze.uses, with: category: "/language:${{ matrix.language }}"},
		]
	}
}

workflows: "osv-scanner": osvScannerWorkflow

osvScannerWorkflow: #Workflow & {
	name: "OSV scanner"
	about: """
		The lock files of the monorepo against the OSV database of known vulnerabilities, once a week on the
		default branch and when asked. The findings go to code scanning (requirement
		artefactsAndDependenciesAreScannedForKnownVulnerabilities); a finding fails the run, which is how the
		schedule says it found something. Third-party code is not scanned: only the lock files named here.
		"""
	on:          {schedule: [{cron: "41 5 * * 2"}], workflow_dispatch: {}}
	permissions: {}
	jobs: scan: #Job & {
		timeoutMinutes: 15
		permissions:    {contents: "read", "security-events": "write"}
		steps: [
			harden,
			checkout,
			#Use & {uses: actions.osvScanner.uses, with: "scan-args": "--format=sarif\n--output=results.sarif\n--lockfile=package-lock.json\n--lockfile=pnpm-lock.yaml"},
			#Use & {"if": "${{ !cancelled() }}", uses: actions.uploadSarif.uses, with: {sarif_file: "results.sarif", category: "osv-scanner"}},
		]
	}
}

workflows: "fuzzing": fuzzingWorkflow

fuzzingWorkflow: #Workflow & {
	name: "Fuzzing"
	about: """
		ClusterFuzzLite (Jazzer.js): the reader of workflows (shared/tools/src/lib/workflow-guards.ts) takes any text and must either
		read it or say it cannot. On a change to it, for five minutes on the changed code; weekly, for half an
		hour over all of it. The target and how to add one are in .clusterfuzzlite/.
		"""
	on: {
		pull_request:      intoDefaultBranch & {paths: ["shared/tools/src/lib/workflow-guards.ts", "shared/tools/fuzz/**", "shared/core/src/**", ".clusterfuzzlite/**", ".github/workflows/fuzzing.yml"]}
		schedule:          [{cron: "11 3 * * 4"}]
		workflow_dispatch: {}
	}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "fuzzing-${{ github.event.pull_request.number || github.sha }}"}
	jobs: fuzz: #Job & {
		timeoutMinutes: 45
		permissions:    {contents: "read", "security-events": "write"}
		steps: [
			harden,
			checkout,
			// The action accepts address, memory, undefined or coverage; the OSS-Fuzz compile script refuses every JavaScript
			// build except coverage or none. Only "coverage" passes both, and it changes nothing in a Jazzer.js bundle; the run
			// step, which fuzzes, takes "address" (the base runner ignores the sanitizer for JavaScript).
			#Use & {uses: actions.fuzzersBuild.uses, with: {language: "javascript", sanitizer: "coverage"}},
			#Use & {uses: actions.fuzzersRun.uses, with: {
				"github-token": "${{ github.token }}"
				sanitizer:      "address"
				mode:           "${{ github.event_name == 'pull_request' && 'code-change' || 'batch' }}"
				"fuzz-seconds": "${{ github.event_name == 'pull_request' && 300 || 1800 }}"
				"output-sarif": true
			}},
		]
	}
}

_trivyDownloads: #Downloads & {scope: "trivy", names: ["npm", "trivy"]}

workflows: "trivy": trivyWorkflow

trivyWorkflow: #Workflow & {
	name: "Trivy"
	about: """
		The OpenTofu and Terragrunt code of infrastructure/ against misconfiguration (`trivy config`), on a
		change to it, on main and weekly, reported to code scanning. The folder check runs the same scan
		through mise (`code:check`); this run adds the report to the Security tab. A finding is accepted only
		in infrastructure/.trivyignore, beside its reason and its expiry.
		"""
	on: {
		pull_request: intoDefaultBranch & {paths: ["infrastructure/**", ".github/workflows/trivy.yml"]}
		merge_group:  {}
		push: branches: ["main"]
		schedule:          [{cron: "29 4 * * 3"}]
		workflow_dispatch: {}
	}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "trivy-${{ github.event.pull_request.number || github.sha }}"}
	jobs: config: #Job & {
		timeoutMinutes: 15
		permissions:    {contents: "read", "security-events": "write"}
		steps: list.Concat([[
			harden,
			checkout,
			#Use & {uses: actions.miseAction.uses, with: {version: miseVersion, cache: false, install_args: "node java trivy"}},
		], _trivyDownloads.restore, [
			// The Trivy pinned in mise.toml: the action that wraps it installs it through a second action the organization does not allow.
			#Run & {run: "mise run //:trivy:scan"},
			#Use & {"if": "${{ !cancelled() }}", uses: actions.uploadSarif.uses, with: {sarif_file: "trivy.sarif", category: "trivy-config"}},
		], _trivyDownloads.save])
	}
}

workflows: "zap": zapWorkflow

zapWorkflow: #Workflow & {
	name: "ZAP baseline"
	about: """
		A passive scan (OWASP ZAP baseline) of the public hostnames of the Workers and the sites, weekly and
		when asked. It reports and never fails the run and never blocks a deploy; the accepted findings, each
		with its reason, are in .github/zap/rules.tsv. The Workers' hostnames are the audiences of
		services/workers.cue; the sites' are the repository variable ZAP_SITE_URLS, set by the platform, so
		that no tenant is named here.
		"""
	on:          {schedule: [{cron: "37 3 * * 5"}], workflow_dispatch: {}}
	permissions: {}
	jobs: {
		targets: #Job & {
			timeoutMinutes: 5
			permissions: contents: "read"
			outputs: targets:      "${{ steps.list.outputs.targets }}"
			steps: [
				harden,
				checkout,
				#Use & {uses: actions.miseAction.uses, with: {version: miseVersion, cache: false, install_args: "node java"}},
				#Run & {id: "list", env: ZAP_SITE_URLS: "${{ vars.ZAP_SITE_URLS }}", run: "mise run //:zap:list-targets"},
			]
		}
		scan: #Job & {
			needs:          ["targets"]
			"when":         "needs.targets.outputs.targets != '[]'"
			timeoutMinutes: 20
			permissions: contents: "read"
			strategy: {matrix: target: "${{ fromJSON(needs.targets.outputs.targets) }}"}
			steps: [
				harden,
				checkout,
				#Use & {uses: actions.zapBaseline.uses, with: {
					target:              "${{ matrix.target }}"
					rules_file_name:     ".github/zap/rules.tsv"
					fail_action:         false
					allow_issue_writing: false
					artifact_name:       "zap-report-${{ strategy.job-index }}"
				}},
			]
		}
	}
}

workflows: "interfaces": interfacesWorkflow

interfacesWorkflow: #Workflow & {
	name: "Interfaces"
	about: """
		Every provider's contract tests against the consumers the map of interfaces declares, across the folders,
		once a day on the default branch and when asked (requirement
		theContractTestsOfEveryProviderRunAgainstItsConsumers). A pull request runs the tests of the folders it
		touches; this run catches a boundary broken by a change on the other side. A failure fails the run, which
		is how the schedule says it found something. The golden path is
		architecture/runbooks/declaring-and-testing-boundaries.md.
		"""
	on:          {schedule: [{cron: "17 4 * * *"}], workflow_dispatch: {}}
	permissions: {}
	accepts:     ["self-repository"]
	jobs: contracts: #Job & {
		timeoutMinutes: 20
		permissions: contents: "read"
		steps: [
			harden,
			checkout,
			installTools.root,
			// The infrastructure's own tools: its contract tests are the tests of its units.
			installTools.infrastructure,
			#Run & {run: "mise run //:typed:install"},
			#Run & {run: "mise run interfaces:test"},
		]
	}
}
