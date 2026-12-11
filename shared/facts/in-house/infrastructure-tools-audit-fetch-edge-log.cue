package inhouse

inHouse: "infrastructure/tools/src/bin/audit-fetch-edge-log.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Reads the audit log of the edge platform account once a day with the reading token and keeps it only encrypted"
	keeps:       "Shrink pending: Cloudflare Logpush of audit logs to R2 would replace the fetch, but it was not verified in the census (plan, destination and encryption of the entries that name people); the encrypted archive stays until it is"
	replaced_by: "Cloudflare Logpush"
	remaining:   "the shrink the census names, as the keeps field says"
	alternatives: [
		{name: "Cloudflare Logpush", url: "https://developers.cloudflare.com/logs/", read: "2026-12-10"},
	]
}
