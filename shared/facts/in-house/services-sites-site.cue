package inhouse

inHouse: "services/sites/bin/site.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "The command that publishes, rolls back and checks a site served from R2 by the sites Worker, archives the published folder reproducibly for its attestation and sends the configuration of its status page"
	reason:     "Thin wrapper over the versioned pointer in R2 that is the product; Workers Static Assets keep versions and rollback and are a candidate to evaluate (effort L, not done). The archive and the status page are thin adapters: the archive is written by node-tar (pinned), from entries with a fixed time, owner and mode in sorted order; status.toml is read by smol-toml; the token of the run and the request are the runtime's fetch. GNU tar, python and curl in the composite actions were the shell this replaces"
	alternatives: [
		{name: "Workers Static Assets", url: "https://developers.cloudflare.com/workers/static-assets/", read: "2026-12-10"},
		{name: "node-tar (adopted for the archive: tar/core, entries from memory, so the Worker runtime tests it)", url: "https://github.com/isaacs/node-tar", read: "2026-12-10"},
		{name: "smol-toml (adopted for status.toml; already pinned by shared/core)", url: "https://github.com/squirrelchat/smol-toml", read: "2026-12-10"},
	]
}
