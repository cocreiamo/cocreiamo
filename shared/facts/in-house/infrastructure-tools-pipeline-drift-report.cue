package inhouse

inHouse: "infrastructure/tools/src/bin/pipeline-drift-report.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Writes the plan summary of a drift as a problem report of work/ for the pull request the workflow opens"
	keeps:       "Shrunk: the pull request is peter-evans/create-pull-request on the fixed branch drift/open; only the text of the record is ours"
	replaced_by: "peter-evans/create-pull-request"
	remaining:   ""
	alternatives: [
		{name: "peter-evans/create-pull-request", url: "https://github.com/peter-evans/create-pull-request", read: "2026-12-10"},
		{name: "gh issue create and edit", url: "https://cli.github.com/manual/gh_issue", read: "2026-12-10"},
	]
}
