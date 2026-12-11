package inhouse

inHouse: "services/build-cache/src/index.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "The Worker that serves the Bazel HTTP cache protocol, storing what a GitHub OIDC writer of the default branch sends through its R2 binding, and mints short-lived R2 credentials"
	reason:     "No off-the-shelf broker from a GitHub OIDC token to R2 writes: bazel-remote and nginx WebDAV need a server and a stored password (infrastructure ADR 0015); it uses the R2 binding, the R2 temporary credentials API and jose"
	alternatives: [
		{name: "R2 temporary access credentials", url: "https://developers.cloudflare.com/r2/api/s3/tokens/", read: "2026-12-10"},
	]
}
