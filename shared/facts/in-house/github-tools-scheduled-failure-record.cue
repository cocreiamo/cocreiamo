package inhouse

inHouse: ".github/tools/src/bin/scheduled-failure-record.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Writes the failed scheduled run as one problem report per workflow, for the pull request the workflow opens or updates"
	reason:     "The platform's own failure mail tells nobody of this repository, and a repository without issues has no action that files a record in work/; the command is a thin adapter over `gh` and the record writer of shared/core"
	alternatives: [
		{name: "GitHub notifications of failed workflow runs", url: "https://docs.github.com/en/actions/monitoring-and-troubleshooting-workflows/notifications-for-workflow-runs", read: "2026-12-10"},
		{name: "an action that opens an issue on failure", url: "https://github.com/JasonEtco/create-an-issue", read: "2026-12-10"},
	]
}
