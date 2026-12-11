package inhouse

inHouse: "services/sites/bin/site.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "The command that publishes, rolls back and checks a site served from R2 by the sites Worker"
	reason:     "Thin wrapper over the versioned pointer in R2 that is the product; Workers Static Assets keep versions and rollback and are a candidate to evaluate (effort L, not done)"
	alternatives: [
		{name: "Workers Static Assets", url: "https://developers.cloudflare.com/workers/static-assets/", read: "2026-12-10"},
	]
}
