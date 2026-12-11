package pipeline

regulatoryWatchWorkflow: #Workflow & {
	name: "Regulatory watch"
	about: """
		Finding the compliance that applies is the organization's job: once a week the watch reads the
		regulations each layer and trait of the compliance model feeds (shared/obligations/watch.cue) and writes a work
		record for a review that falls due, a key date that comes near, or a source whose text changed,
		and opens ONE pull request with them, through a maintained action that signs the commit with the
		App that proposes updates; nothing found leaves nothing (mise run obligations:scan).
		"""
	on:          {schedule: [{cron: "23 6 * * 1"}], workflow_dispatch: {}}
	permissions: {}
	concurrency: {group: "regulatory-watch", cancelInProgress: false}
	accepts:     ["self-repository"]
	jobs: watch: #Job & {
		name:           "Write the records of the regulatory watch"
		timeoutMinutes: 15
		environment:    environmentOf.updates
		permissions:    {contents: "read", "pull-requests": "read"}
		steps: [
			harden,
			_fullCheckout,
			installTools.root,
			#Run & {name: "Watch", run: "mise run //:obligations:scan"},
			_botToken,
			#Propose & {name: "Commit, signed, and open or update the pull request", with: {
				"add-paths":      "work\nshared/obligations/watch-digests.json\n"
				branch:           "regulatory-watch"
				"commit-message": "chore(work): records of the regulatory watch"
				title:            "chore(work): records of the regulatory watch"
				body: """
					Work records written by the regulatory watch: a tracked regulation whose review is due, a key date within its lead time, or a source whose text changed since the watch read it last.

					Each record names its source in the field source; a record that exists for a source is never written again. Read the source, update shared/obligations/watch.cue (dates, digests, next review), and close the record.

					"""
			}},
		]
	}
}

workflows: "regulatory-watch": regulatoryWatchWorkflow
