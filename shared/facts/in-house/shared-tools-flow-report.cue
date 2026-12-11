package inhouse

inHouse: "shared/tools/src/bin/flow-report.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Measures once a day the flow of each monorepo from one bounded read of GitHub cached by gh: lead time, work in progress, first-pass yield, queue ejections and CI failures by cause, the queue run, the records waiting on the founder; appends the day to the flow series and opens a work item for a target missed two days running"
	reason:     "the reads are gh api with its own --cache and GitHub's GraphQL; what no tool computes is the join of the three (a failed required run on a merged pull request, a queue entry that passed later with no push, Trunk's branches beside GitHub's queue) against targets kept as facts; github/issue-metrics gives only the time to close as a Markdown report, not a series or the queue, so adopting it would split the one read in two"
	alternatives: [
		{name: "github/issue-metrics", url: "https://github.com/github/issue-metrics", read: "2026-12-11"},
		{name: "gh api --cache", url: "https://cli.github.com/manual/gh_api", read: "2026-12-11"},
	]
}
