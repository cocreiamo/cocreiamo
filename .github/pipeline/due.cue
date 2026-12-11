package pipeline

workflows: "due": dueWorkflow

dueWorkflow: #Workflow & {
	name: "Due"
	about: """
		The dates written in files become work records: once a day the shared scan writes a record for
		each thing that falls due and opens ONE pull request with them, through a maintained action
		that signs the commit with the App that proposes updates; nothing found leaves nothing
		(skills/verifying-hosted-first). The Environment `updates` holds the App credentials (as in drift.yml),
		so it runs every day. A deadline is filed 30 days before and again 7 days before while its record
		is open; a register that cannot be read fails the run (mise run due:records). The same run measures
		the flow of both monorepos, appends the day to architecture/metrics/flow.csv and opens a work item
		for a target missed two days running (mise run flow:report).
		"""
	on:          {schedule: [{cron: "41 5 * * *"}], workflow_dispatch: {}}
	permissions: {}
	concurrency: {group: "due", cancelInProgress: false}
	accepts:     ["self-repository"]
	jobs: scan: #Job & {
		name:           "Write the records of what is due"
		timeoutMinutes: 15
		environment:    environmentOf.updates
		permissions:    {contents: "read", "pull-requests": "read"}
		steps: [
			harden,
			_fullCheckout,
			installTools.root,
			// The records the open pull request holds count as filed: they are copied in, so the scan does not write them again under another day.
			#Run & {name: "Take the records of the open pull request", env: {BRANCH: "due/scan", TAKE: "work architecture/metrics/flow.csv"}, run: "mise run //:pull-request:fetch"},
			#Run & {name: "Scan", run: "mise run //:due:records"},
			// The flow of both monorepos is read with a token of the App that only reads them; the day goes to the series and a target missed two days running to a work item, both in the same pull request.
			#Use & {id: "flow-token", uses: actions.createAppToken.uses, with: {
				"client-id":                "${{ vars.BOT_APP_CLIENT_ID }}"
				"private-key":              "${{ secrets.BOT_APP_PRIVATE_KEY }}"
				owner:                      "${{ github.repository_owner }}"
				repositories:               "cocreiamo,cocreiamo-private"
				"permission-contents":      "read"
				"permission-pull-requests": "read"
				"permission-actions":       "read"
				"permission-checks":        "read"
			}},
			#Run & {name: "Measure the flow", env: GH_TOKEN: "${{ steps.flow-token.outputs.token }}", run: "mise run //:flow:report"},
			_botToken,
			// Nothing new is due: no change in work/, so no commit and no pull request.
			#Propose & {name: "Commit, signed, and open or update the pull request", with: {
				"add-paths":      "work\narchitecture/metrics/flow.csv\n"
				branch:           "due/scan"
				"commit-message": "chore(work): records of what is due"
				title:            "chore(work): records of what is due"
				body: """
					Work records written by the due scan: things that fall due within their lead time, and the next occurrences of closed recurring records.

					Each record names its source in the field source; a record that exists for a source is never written again. Close or drop the records you deal with.

					"""
			}},
		]
	}
}
