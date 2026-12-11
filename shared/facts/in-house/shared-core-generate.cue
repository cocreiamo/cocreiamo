package inhouse

inHouse: "shared/core/src/bin/generate.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Writes the generated files from the CUE registry, the JSON Schemas and the SysML model, and fails when a generated file was edited by hand"
	keeps:       "the check that no generated file was edited by hand"
	replaced_by: "cue export for the CUE files and json-schema-to-typescript for the schema types"
	remaining:   "the writers are still here"
	alternatives: [
		{name: "cue export", url: "https://cuelang.org/docs/reference/command/cue-help-export/", read: "2026-12-10"},
	]
}
