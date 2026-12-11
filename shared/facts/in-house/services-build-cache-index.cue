package inhouse

inHouse: "services/build-cache/src/index.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "The Worker that mints short-lived R2 credentials for GitHub OIDC writers"
	reason:     "No off-the-shelf broker from a GitHub OIDC token to R2 temporary credentials; it uses the R2 temporary credentials API and jose (already used)"
	alternatives: [
		{name: "R2 temporary access credentials", url: "https://developers.cloudflare.com/r2/api/s3/tokens/", read: "2026-12-10"},
	]
}
