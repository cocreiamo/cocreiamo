package inhouse

inHouse: ".github/tools/src/bin/heartbeat-ping.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Tells the heartbeat service that a scheduled workflow ended well, with the address of that workflow only"
	reason:     "A ping is one request to an address kept as a secret; the check of the address and the retries are the whole command, and curl in a workflow step would be logic in YAML or shell"
	alternatives: [
		{name: "a curl step as the Healthchecks documentation shows", url: "https://healthchecks.io/docs/http_api/", read: "2026-12-09"},
		{name: "the Healthchecks slug addresses with one ping key", url: "https://healthchecks.io/docs/slug_urls/", read: "2026-12-09"},
	]
}
