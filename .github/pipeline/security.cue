// The workflows of the scans and the checks that run on a trigger: they hold no logic of their own.
package pipeline

import (
	"encoding/json"
	"list"

	"cocreiamo.dev/monorepo/shared/ci"
)

_concurrencyByRequest: ci.#Concurrency & {cancelInProgress: "${{ github.event_name == 'pull_request' }}"}

workflows: "pull-request": pullRequestWorkflow

pullRequestWorkflow: #Workflow & {
	name: "pull-request"
	about: """
		The title of the pull request, read from the event that started the run and checked as Conventional
		Commits by the committed the root mise.lock pins: no call to the GitHub API, so the check never fails on
		the hourly allowance of the repository (requirement aPullRequestRunStaysWithinItsApiBudget). It holds no
		secret and no cloud credential, so it is safe for pull requests from forks. In the merge queue there is
		no pull request to look at: it succeeds without work.
		"""
	on:          {pull_request: intoDefaultBranch & {types: ["opened", "edited", "reopened", "synchronize"]}, merge_group: {}}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "pull-request-${{ github.event.pull_request.number || github.sha }}"}
	jobs: title: #Job & {
		name:           "Conventional Commits title"
		timeoutMinutes: 5
		permissions: contents: "read"
		steps: [
			harden,
			#Use & {"if": _isPullRequest, uses: actions.checkout.uses, with: "persist-credentials": false},
			#Use & {"if": _isPullRequest, uses: actions.miseAction.uses, env: MISE_LOCKED: "1", with: {version: miseVersion, cache: false, install_args: "committed"}},
			#Run & {"if": _isPullRequest, env: PULL_REQUEST_TITLE: "${{ github.event.pull_request.title }}", run: "mise run //:pull-request:check-title"},
		]
	}
}

_isPullRequest: "github.event_name == 'pull_request'"

workflows: "dependency-review": dependencyReviewWorkflow

// The files the dependency graph of GitHub reads, here and as more ecosystems arrive: a change that touches
// none of them changes no dependency, so the review, which asks the API, does not run for it.
_dependencyManifests: [
	"**/package.json", "**/package-lock.json", "**/pnpm-lock.yaml",
	"**/pyproject.toml", "**/requirements*.txt", "**/uv.lock",
	"**/go.mod", "**/go.sum", "**/Cargo.toml", "**/Cargo.lock",
	".github/workflows/**", ".github/actions/**",
]

dependencyReviewWorkflow: #Workflow & {
	name: "Dependency review"
	about: """
		The dependencies a pull request adds or changes, against the advisories of GitHub. It asks the API, so it
		runs only when the pull request changes a file the dependency graph reads (requirement
		aPullRequestRunStaysWithinItsApiBudget). It holds no secret and no cloud credential, so it is safe for
		pull requests from forks.
		"""
	on: pull_request: intoDefaultBranch & {paths: _dependencyManifests}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "dependency-review-${{ github.event.pull_request.number }}"}
	jobs: dependencies: #Job & {
		name:           "Dependency review"
		timeoutMinutes: 5
		permissions: contents: "read"
		steps: [harden, checkout, #Use & {uses: actions.dependencyReview.uses}]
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

// The languages CodeQL analyses here: the matrix of the analysis and the list the job `languages` narrows.
_codeqlLanguages: ["actions", "javascript-typescript"]

codeqlWorkflow: #Workflow & {
	name: "CodeQL"
	about: """
		CodeQL over the languages of the monorepo, on a change, on main and weekly. A pull request and the merge
		queue analyse only the languages whose files the change touches, as git tells it on the runner (the job
		`languages`): CodeQL asks the API at every step, and a language with no changed file has nothing new to
		report (requirement aPullRequestRunStaysWithinItsApiBudget). A push to main and the weekly run analyse
		every language.
		"""
	on:          {pull_request: intoDefaultBranch, merge_group: {}, push: branches: ["main"], schedule: [{cron: "17 4 * * 1"}]}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "codeql-${{ github.event.pull_request.number || github.sha }}"}
	jobs: {
		languages: #Job & {
			timeoutMinutes: 10
			permissions: contents: "read"
			outputs: languages:    "${{ steps.languages.outputs.languages }}"
			steps: list.Concat([[
				harden,
				#Checkout & {with: {"fetch-depth": 0, filter: "blob:none"}},
				#Use & {uses: actions.miseAction.uses, env: MISE_LOCKED: "1", with: {version: miseVersion, cache: false, install_args: "node java"}},
			], _codeqlDownloads.restore, [
				#Run & {
					id: "languages"
					env: {
						BASE:      "${{ github.event.pull_request.base.sha || github.event.merge_group.base_sha }}"
						LANGUAGES: json.Marshal(_codeqlLanguages)
					}
					run: "mise run //:codeql:show-languages"
				},
			], _codeqlDownloads.save])
		}
		analyze: #Job & {
			needs:          ["languages"]
			timeoutMinutes: 60
			permissions:    {contents: "read", "security-events": "write"}
			strategy:       {matrix: language: _codeqlLanguages}
			let changed = "contains(fromJSON(needs.languages.outputs.languages), matrix.language)"
			steps: [
				harden,
				#Use & {"if": changed, uses: actions.checkout.uses, with: "persist-credentials": false},
				#Use & {"if": changed, uses: actions.codeqlInit.uses, with: {languages: "${{ matrix.language }}", "build-mode": "none", config: "paths-ignore:\n  - third_party\n"}},
				#Use & {"if": changed, uses: actions.codeqlAnalyze.uses, with: category: "/language:${{ matrix.language }}"},
			]
		}
	}
}

_codeqlDownloads: #Downloads & {scope: "codeql", names: ["npm"]}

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
			// The merge queue scans and fails on a finding; the report reaches the Security tab from the push to main that follows, so the queue does not spend the API on an upload.
			#Use & {"if": "${{ !cancelled() && github.event_name != 'merge_group' }}", uses: actions.uploadSarif.uses, with: {sarif_file: "trivy.sarif", category: "trivy-config"}},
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
