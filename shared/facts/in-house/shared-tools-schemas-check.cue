package inhouse

inHouse: "shared/tools/src/bin/schemas-check.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Checks that every configuration file has a JSON Schema and matches it"
	keeps:       "the discovery of the files that must have a schema, and of the schemas the map names that do not exist"
	replaced_by: "cue vet matches the files (core/src/vet.ts); its own validation (check-jsonschema, then Ajv), which duplicated it, is removed"
	remaining:   ""
	alternatives: [
		{name: "cue vet with the jsonschema: file qualifier", url: "https://cuelang.org/docs/reference/command/cue-help-filetypes/", read: "2026-12-10"},
		{name: "check-jsonschema (needs Python, which the monorepo no longer installs)", url: "https://check-jsonschema.readthedocs.io/en/stable/usage.html", read: "2026-12-10"},
		{name: "Ajv (library; a second validator of the files cue vet already matches)", url: "https://ajv.js.org/api.html", read: "2026-12-10"},
		{name: "the REUSE tool, run from its official image, for licenses:check (no in-house component)", url: "https://reuse.software/dev/", read: "2026-12-10"},
	]
}
