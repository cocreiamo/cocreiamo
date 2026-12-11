package inhouse

inHouse: "infrastructure/tools/src/bin/pipeline-heartbeat.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Tells the heartbeat service that the drift check ran to the end, trying again four times"
	reason:     "Healthchecks is a plain ping and its Terraform provider only creates checks; curl --retry would do and then this command is deleted (effort S, not done here)"
	alternatives: [
		{name: "Healthchecks HTTP API", url: "https://healthchecks.io/docs/http_api/", read: "2026-12-10"},
		{name: "curl --retry", url: "https://curl.se/docs/manpage.html", read: "2026-12-10"},
	]
}
