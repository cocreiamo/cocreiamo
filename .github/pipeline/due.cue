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
		is open; a register that cannot be read fails the run (mise run due:records).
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
			#Run & {name: "Take the records of the open pull request", env: {BRANCH: "due/scan", TAKE: "work"}, run: "mise run //:pull-request:fetch"},
			#Run & {name: "Scan", run: "mise run //:due:records"},
			_botToken,
			// Nothing new is due: no change in work/, so no commit and no pull request.
			#Propose & {name: "Commit, signed, and open or update the pull request", with: {
				"add-paths":      "work"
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
