package inhouse

inHouse: "infrastructure/tools/src/bin/audit-check-break-glass.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Looks in the rule suites, the audit log of the organization and the log of the access manager for uses of the break-glass of the owners and writes one work record for them"
	reason:     "The platforms alert on a use inside their own consoles and to people; none writes a record into the backlog of this repository, and the record must name what and when and never who or why, so the command reads three sources and keeps only that"
	alternatives: [
		{name: "audit log streaming of GitHub to a SIEM", url: "https://docs.github.com/en/enterprise-cloud@latest/admin/monitoring-activity-in-your-enterprise/reviewing-audit-logs-for-your-enterprise/streaming-the-audit-log-for-your-enterprise", read: "2026-12-10"},
		{name: "alerting on Privileged Access Manager audit logs", url: "https://cloud.google.com/iam/docs/pam-audit-logging", read: "2026-12-10"},
	]
}
