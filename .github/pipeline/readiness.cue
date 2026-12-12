package pipeline

workflows: "readiness": readinessWorkflow

readinessWorkflow: #Workflow & {
	name: "Readiness"
	about: """
		Once a week the readiness report counts every gap that may only fall, compares it with the report
		committed last and writes ONE work record in work/, through ONE pull request that a lasting report
		updates (skills/keeping-readiness, skills/verifying-hosted-first). Counts only: the repository is public.
		The job holds the App that proposes updates, in the Environment only the default branch enters, as
		drift.yml does.
		"""
	on:          {schedule: [{cron: "47 5 * * 1"}], workflow_dispatch: {}}
	permissions: {}
	concurrency: {group: "readiness", cancelInProgress: false}
	accepts:     ["self-repository"]
	jobs: report: #Job & {
		name:           "Weekly readiness report"
		runsOn:         "ubuntu-26.04"
		timeoutMinutes: 30
		environment:    environmentOf.updates
		permissions:    {actions: "read", contents: "read", "pull-requests": "read"}
		steps: [
			harden,
			_fullCheckout,
			installTools.root,
			// The open pull request's records are brought in, so the report compares with them and the run adds to them.
			#Run & {name: "Take what the open pull request holds", env: {BRANCH: "readiness/weekly", TAKE: "shared/readiness work"}, run: "mise run //:pull-request:fetch"},
			#Run & {name: "Report", env: GH_TOKEN: "${{ github.token }}", run: "mise run readiness:report -- --write"},
			#Run & {name: "Statement of applicability", env: GH_TOKEN: "${{ github.token }}", run: "mise run compliance:report"},
			_botToken,
			#Propose & {name: "Commit, signed, and open or update the pull request", with: {
				"add-paths":      "work\nshared/readiness\n"
				branch:           "readiness/weekly"
				"commit-message": "chore(work): the weekly readiness report\n\nAuthored-By: platform / readiness-report (none)\n"
				title:            "chore(work): the weekly readiness report"
				body: """
					The weekly readiness report: counts only, compared with the report committed last. The work record `source: readiness-report` holds the blockers and whether the freeze is on; the run is ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}.
					While this pull request is open, the next run updates it and opens no other.

					"""
			}},
		]
	}
}
