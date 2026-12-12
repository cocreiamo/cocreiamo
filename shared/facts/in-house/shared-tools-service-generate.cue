package inhouse

inHouse: "shared/tools/src/bin/service-generate.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Writes the ADR index and the list of pending tests of a service"
	keeps:       "the list of pending tests and the trace between the model and the tests, which no tool reads; the notice and introduction above the ADR index"
	replaced_by: "adrs generate toc writes the ADR index (the README of docs/adr of each service, left out of Prettier as generated)"
	remaining:   ""
	alternatives: [
		{name: "adrs", url: "https://github.com/joshrotenberg/adrs", read: "2026-12-10"},
	]
}
