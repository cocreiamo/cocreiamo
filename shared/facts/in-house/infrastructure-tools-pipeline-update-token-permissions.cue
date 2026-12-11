package inhouse

inHouse: "infrastructure/tools/src/bin/pipeline-update-token-permissions.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Sets the permissions of the platform's tokens from the lines of secrets/token-permissions"
	keeps:       "Shrink pending: Cloudflare token resources would replace it where the token value may enter the state; the token that changes tokens cannot (ADR-0008, requirement R42)"
	replaced_by: "Cloudflare provider account tokens"
	remaining:   "the shrink the census names, as the keeps field says"
	alternatives: [
		{name: "Cloudflare provider account tokens", url: "https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs", read: "2026-12-10"},
	]
}
