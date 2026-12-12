package pipeline

import (
	"list"

	"cocreiamo.dev/monorepo/shared/ci"
)

_recordDownloads: #Downloads & {scope: "scheduled-failure"}

scheduledFailureReusable: ci.#Reusable & {
	file:    ".github/workflows/scheduled-failure.yml"
	inputs:  {}
	secrets: {from: "environment", names: ["BOT_APP_PRIVATE_KEY"]}
}

workflows: "scheduled-failure": scheduledFailureWorkflow

scheduledFailureWorkflow: #Workflow & {
	reusable: scheduledFailureReusable
	name:     "Scheduled failure"
	about: """
		The one place where a failed scheduled run is told to someone: a work record in a pull request, one
		per workflow, updated while it is open (requirement aFailedScheduledRunOpensOrUpdatesOneWorkRecord).
		Every workflow with a schedule calls this one from a job that waits for its other jobs. The key of the
		App that proposes updates is a secret of the Environment `updates`, which only the default branch
		enters, where a schedule runs.
		"""
	on:          {}
	permissions: {}
	accepts:     ["self-repository"]
	jobs: record: #Job & {
		name:           "Record the failed run"
		when:           "github.ref_name == github.event.repository.default_branch"
		runsOn:         "ubuntu-26.04"
		timeoutMinutes: 10
		environment:    environmentOf.updates
		concurrency:    {group: "scheduled-failure-${{ github.workflow }}", cancelInProgress: false}
		permissions:    _readRun
		steps: list.Concat([[
			harden,
			checkout,
			installTools.root,
		], _recordDownloads.restore, [
			_botToken,
			#Run & {id: "record", env: {GH_TOKEN: "${{ github.token }}", DEFAULT_BRANCH: "${{ github.event.repository.default_branch }}"}, run: "mise run //:scheduled-failure:report"},
			#Propose & {
				with: {
					"add-paths":      "work"
					branch:           "${{ steps.record.outputs.branch }}"
					"commit-message": "${{ steps.record.outputs.title }}\n\nAuthored-By: platform / scheduled-run-report (none)\n"
					title:            "${{ steps.record.outputs.title }}"
					body: """
						A scheduled run of the workflow `${{ github.workflow }}` failed: ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}. The record `${{ steps.record.outputs.record }}` says which jobs and steps failed.
						While this pull request is open, a later failure of the workflow updates it and opens no other.

						"""
				}
			},
		], _recordDownloads.save])
	}
}
