package inhouse

inHouse: "shared/tools/src/bin/service-generate.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Writes the ADR index and the list of pending tests of a service"
	keeps:       "the list of pending tests"
	replaced_by: "adrs generate toc for the ADR index; tofu test is native"
	remaining:   "the ADR index is still written here because its generated files are in services/, owned by another lane"
	alternatives: [
		{name: "adrs", url: "https://github.com/joshrotenberg/adrs", read: "2026-12-10"},
	]
}
