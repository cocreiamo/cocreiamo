package inhouse

inHouse: "infrastructure/tools/src/bin/secrets-set.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Adds or replaces a secret in an encrypted file without echoing it"
	keeps:       "Shrink pending: sops set takes the value as an argument, which a process list shows, so the no-echo prompt stays until sops reads it from the standard input"
	replaced_by: "sops set"
	remaining:   "the shrink the census names, as the keeps field says"
	alternatives: [
		{name: "sops set", url: "https://github.com/getsops/sops", read: "2026-12-10"},
	]
}
