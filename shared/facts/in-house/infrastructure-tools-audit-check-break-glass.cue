package inhouse

inHouse: "infrastructure/tools/src/bin/audit-check-break-glass.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Turns the uses of the break-glass of the last day (rule bypasses, rulesets changed by hand, grants of the access manager) into one work record that names what and when"
	keeps:       "an alert on every use of the way out, which neither platform sends to a record by itself"
	replaced_by: "a log-based alert of Cloud Monitoring on the entries of the access manager, and GitHub audit log streaming, when a destination that opens a record exists"
	remaining:   "the reading of three public interfaces and the text of the record"
	alternatives: [
		{name: "Cloud Logging log-based alerts", url: "https://cloud.google.com/logging/docs/alerting/log-based-alerts", read: "2026-12-11"},
		{name: "GitHub audit log streaming", url: "https://docs.github.com/en/enterprise-cloud@latest/admin/monitoring-activity-in-your-enterprise/reviewing-audit-logs-for-your-enterprise/streaming-the-audit-log-for-your-enterprise", read: "2026-12-11"},
	]
}
