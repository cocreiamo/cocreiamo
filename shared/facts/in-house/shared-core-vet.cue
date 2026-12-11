package inhouse

inHouse: "shared/core/src/bin/vet.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Vets the configuration files that are not code against the JSON Schemas the map names"
	keeps:       "the expansion of the globs of the map into one cue vet call per schema, and the JSON copy of a file with comments, which CUE does not read"
	replaced_by: "cue vet reads each JSON Schema natively with the jsonschema: qualifier (the cue def step and its temporary definition are gone); check-jsonschema, a second validator of the same files, is removed with its pin"
	remaining:   ""
	alternatives: [
		{name: "cue vet with the jsonschema: file qualifier", url: "https://cuelang.org/docs/reference/command/cue-help-filetypes/", read: "2026-12-10"},
		{name: "check-jsonschema", url: "https://check-jsonschema.readthedocs.io/", read: "2026-12-10"},
	]
}
