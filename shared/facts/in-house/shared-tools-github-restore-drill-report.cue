package inhouse

inHouse: "shared/tools/src/bin/github-restore-drill-report.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Writes the one work item of a failed restore drill, keeping the Log of the open one"
	keeps:       "a failed scheduled drill visible as a work item"
	replaced_by: "one generic record of a failed scheduled run, shared by drift, alarms and the drill"
	remaining:   "the text of the record; the pull request is opened by peter-evans/create-pull-request"
	alternatives: [
		{name: "peter-evans/create-pull-request", url: "https://github.com/peter-evans/create-pull-request", read: "2026-12-11"},
	]
}
