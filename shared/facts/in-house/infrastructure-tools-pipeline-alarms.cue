package inhouse

inHouse: "infrastructure/tools/src/bin/pipeline-alarms.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Reads the alarms that otherwise only send an e-mail, the heartbeats that are down and the budget thresholds crossed, into the evidence of the problem report the daily drift check already opens"
	reason:     "both services push only to their own channels (e-mail, a webhook, a Pub/Sub topic) and a work record is a file in a pull request: a webhook would need a public endpoint and a function, and an action that opens an issue does not fit, issues are off. What is built is two reads of the vendors' own interfaces and one list of lines; the record and the pull request are the drift check's, and the pull request is opened by peter-evans/create-pull-request"
	alternatives: [
		{name: "Healthchecks.io notification integrations (webhook, e-mail)", url: "https://healthchecks.io/docs/configuring_notifications/", read: "2026-12-10"},
		{name: "Cloud Billing programmatic budget notifications to a Cloud Run function", url: "https://cloud.google.com/billing/docs/how-to/budgets-programmatic-notifications", read: "2026-12-10"},
		{name: "create-issue-from-file action", url: "https://github.com/marketplace/actions/create-issue-from-file", read: "2026-12-10"},
	]
}
