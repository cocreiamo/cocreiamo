package inhouse

inHouse: "infrastructure/tools/src/bin/inventory-show.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Prints the inventory of production (components, artefacts, kinds of account) from architecture.toml"
	keeps:       "Shrink pending: a rendering of one TOML file; the generator of the map above will carry it"
	replaced_by: "D2"
	remaining:   "the shrink the census names, as the keeps field says"
	alternatives: [
		{name: "D2", url: "https://d2lang.com/", read: "2026-12-10"},
	]
}
