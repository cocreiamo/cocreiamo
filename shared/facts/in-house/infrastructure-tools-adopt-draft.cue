package inhouse

inHouse: "infrastructure/tools/src/bin/adopt-draft.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Writes a draft of the code of what exists on a platform with read-only credentials, into .cache/, for a person to clean"
	keeps:       "Shrink pending: the Cloudflare part is already cf-terraforming; what remains is the choice of the tool and the read-only sign-in per platform, which no tool does"
	replaced_by: "cf-terraforming (Cloudflare's own tool)"
	remaining:   "the shrink the census names, as the keeps field says"
	alternatives: [
		{name: "cf-terraforming (Cloudflare's own tool)", url: "https://github.com/cloudflare/cf-terraforming", read: "2026-12-10"},
		{name: "tofu plan -generate-config-out", url: "https://opentofu.org/docs/language/import/", read: "2026-12-10"},
	]
}
