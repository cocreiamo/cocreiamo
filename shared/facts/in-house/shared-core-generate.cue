package inhouse

inHouse: "shared/core/src/bin/generate.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Writes the generated files from the CUE registry, the JSON Schemas and the SysML model, and fails when a generated file was edited by hand"
	keeps:       "what the generators lack: the notice and the pin comment beside each uses line (CUE writes no comments), the key order GitHub documents (CUE orders fields by unification), the TypeScript const of the facts (CUE has no TypeScript output), the union of requirement names, Prettier over each output, and the one comparison that a generated file was not edited by hand, which write and check share"
	replaced_by: "cue export reads the registry once per run; json-schema-to-typescript writes the schema types; Prettier formats"
	remaining:   ""
	alternatives: [
		{name: "cue export", url: "https://cuelang.org/docs/reference/command/cue-help-export/", read: "2026-12-10"},
		{name: "json-schema-to-typescript", url: "https://github.com/bcherny/json-schema-to-typescript", read: "2026-12-10"},
	]
}
