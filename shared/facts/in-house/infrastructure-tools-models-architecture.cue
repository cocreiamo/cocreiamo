package inhouse

inHouse: "infrastructure/tools/src/models/architecture.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Reads architecture.toml and finds a node of a kind with no group or an edge to nowhere"
	reason:     "A guard, kept by the decision of 2026-12-10: no vendor tool checks our map file; it is not a reader of the requirements model"
	alternatives: [
		{name: "Structurizr or D2 from architecture.toml", url: "https://d2lang.com/", read: "2026-12-10"},
	]
}
