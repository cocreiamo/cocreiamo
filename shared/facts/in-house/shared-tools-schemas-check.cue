package inhouse

inHouse: "shared/tools/src/bin/schemas-check.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Discovers the configuration files that must have a schema, checks that shared/schemas/map.toml governs each and that each of its patterns matches, and validates every governed file against its schema"
	reason:     "the validation is adopted: Ajv, the library shared/core already validates records with, and jsonc-parser for the files with comments; what is built is only the discovery of the files that must be governed and the reading of the map, which no validator knows. check-jsonschema did the same validation but needs Python, which the monorepo no longer installs, and ajv-cli takes one schema per call with no map"
	alternatives: [
		{name: "check-jsonschema", url: "https://check-jsonschema.readthedocs.io/en/stable/usage.html", read: "2026-12-10"},
		{name: "Ajv (library)", url: "https://ajv.js.org/api.html", read: "2026-12-10"},
		{name: "ajv-cli", url: "https://github.com/ajv-validator/ajv-cli#readme", read: "2026-12-10"},
		{name: "the REUSE tool, run from its official image, for licenses:check (no in-house component)", url: "https://reuse.software/dev/", read: "2026-12-10"},
	]
}
