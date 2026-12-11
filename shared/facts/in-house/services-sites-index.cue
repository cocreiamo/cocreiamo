package inhouse

inHouse: "services/sites/src/index.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "The Worker that serves versioned sites from R2"
	reason:     "The versioned pointer in R2 is the product; Workers Static Assets are a candidate to evaluate (effort L, not done)"
	alternatives: [
		{name: "Workers Static Assets", url: "https://developers.cloudflare.com/workers/static-assets/", read: "2026-12-10"},
	]
}
