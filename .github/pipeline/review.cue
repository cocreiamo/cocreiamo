package pipeline

workflows: "review": reviewWorkflow

reviewWorkflow: #Workflow & {
	name: "Review"
	about: """
		Prepares the monthly review of the processes and of the risks (requirement
		theMonthlyReviewIsPreparedByAScheduledJob): one work record that holds the measures, the open
		risks, the gaps and the changes of the month, and opens ONE pull request with it, through a
		maintained action that signs the commit with the App that proposes updates. The copilot brings
		the record to the founder in chat; a month that has its record gets no second one
		(skills/verifying-hosted-first). DISABLED in the import: no schedule, only `workflow_dispatch`, until the
		Environment `updates` is entered from this repository; with it, the schedule is
		`cron: "17 6 1 * *"` (the first of each month).
		"""
	on:          {workflow_dispatch: {}}
	permissions: {}
	accepts:     ["self-repository"]
	jobs: review: #Job & {
		name:           "Write the review of the month"
		timeoutMinutes: 15
		environment:    environmentOf.updates
		permissions:    {contents: "read", "pull-requests": "read"}
		steps: [
			harden,
			_fullCheckout,
			installTools.root,
			#Run & {name: "Write the review of the month", run: "mise run //:review:records"},
			_botToken,
			// The month has its record already: no change in work/, so no commit and no pull request.
			#Propose & {name: "Commit, signed, and open the pull request", with: {
				"add-paths":      "work"
				branch:           "review/monthly"
				"commit-message": "chore(work): the monthly review of the processes and of the risks"
				title:            "chore(work): the monthly review of the processes and of the risks"
				body:             "The review of the month, prepared from the series of measures, the risks, the open work and the decisions. The copilot brings it to the founder in chat."
			}},
		]
	}
}
