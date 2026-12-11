package pipeline

workflows: "updates": updatesWorkflow

updatesWorkflow: #Workflow & {
	name: "Updates"
	about: """
		Renovate, run by us (ADR-0016): once a day it proposes, as pull requests, the new versions of what the
		repositories listed below pin. It applies nothing: a pull request is merged by a person, after its checks.
		"""
	on:          {schedule: [{cron: "23 4 * * *"}], workflow_dispatch: {}}
	permissions: {}
	// One run at a time: two would open the same pull requests twice.
	concurrency: {group: "updates", cancelInProgress: false}
	jobs: propose: #Job & {
		name:           "Propose updates"
		runsOn:         "ubuntu-26.04"
		timeoutMinutes: 30
		// Entered only from main: the key of the App that opens the pull requests is a secret of this Environment, handed over by the pipeline.
		environment: environmentOf.updates
		permissions: contents: "read"
		steps: [
			harden,
			checkout,
			#Use & {id: "token", uses: actions.createAppToken.uses, with: {
				"client-id":   "${{ vars.BOT_APP_CLIENT_ID }}"
				"private-key": "${{ secrets.BOT_APP_PRIVATE_KEY }}"
				owner:         "${{ github.repository_owner }}"
				// The repositories the tool covers: its token reaches these and no other, and only to read and propose. A repository is added here.
				repositories:               "cocreiamo,cocreiamo-private"
				"permission-contents":      "write"
				"permission-pull-requests": "write"
				"permission-workflows":     "write"
				// To propose the fix of a known vulnerability first.
				"permission-vulnerability-alerts": "read"
				// Read by the tool's first query of a repository and by its checks of a branch (its documentation, "Running as a GitHub App"). A public repository answers without them; a private one fails the run with "platform-unknown-error" (the runs of 2026-12-06 to 2026-12-08).
				"permission-issues":         "read"
				"permission-statuses":       "read"
				"permission-checks":         "read"
				"permission-administration": "read"
			}},
			#Use & {uses: actions.renovate.uses, with: {configurationFile: ".github/renovate-global.json", token: "${{ steps.token.outputs.token }}", "renovate-version": "45.6.3"}},
		]
	}
}
