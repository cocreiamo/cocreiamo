package inhouse

inHouse: ".github/tools/src/bin/worker-smoke.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "After a deploy, asks the Worker what it should answer (the table of expected answers of each Worker) and fails when it does not, trying again for about a minute because a new version takes a moment to reach every place"
	keeps:       "curl --retry --fail treats the answers this check expects (404 and 401 of the build-cache Worker) as errors and cannot read a body, so the table of answers stays typed; the deploy, the migrations and the rollback around it are wrangler commands in mise.toml (verdict of the census of 2026-12-10, shrunk)"
	replaced_by: "curl --retry --retry-all-errors --fail per URL"
	remaining:   ""
	alternatives: [
		{name: "curl --retry --retry-all-errors --fail per URL", url: "https://curl.se/docs/manpage.html", read: "2026-12-10"},
		{name: "wrangler rollback and wrangler deploy from mise tasks", url: "https://developers.cloudflare.com/workers/wrangler/commands/workers/", read: "2026-12-10"},
	]
}
