package inhouse

inHouse: "shared/core/src/bin/vet.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Vets configuration files against schemas with CUE"
	keeps:       "nothing once check-jsonschema covers the files"
	replaced_by: "check-jsonschema"
	remaining:   "still called by the checks"
	alternatives: [
		{name: "check-jsonschema", url: "https://check-jsonschema.readthedocs.io/", read: "2026-12-10"},
	]
}
