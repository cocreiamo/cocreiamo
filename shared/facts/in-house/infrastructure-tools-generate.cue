package inhouse

inHouse: "infrastructure/tools/src/bin/generate.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Writes the map of the platform, the list of tests not yet written and the index of the ADRs"
	keeps:       "Shrink pending: the index of the ADRs is the adrs tool (already pinned); the map is drawn by hand-written code from architecture.toml, and D2 or Structurizr would replace it with a dependency for one diagram"
	replaced_by: "adrs"
	remaining:   "the shrink the census names, as the keeps field says"
	alternatives: [
		{name: "adrs", url: "https://github.com/joshrotenberg/adrs", read: "2026-12-10"},
		{name: "D2", url: "https://d2lang.com/", read: "2026-12-10"},
	]
}
