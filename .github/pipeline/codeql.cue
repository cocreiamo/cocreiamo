package pipeline

import (
	"encoding/json"
	"list"
)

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

