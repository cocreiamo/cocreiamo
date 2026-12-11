package inhouse

inHouse: "shared/tools/src/bin/comments-check.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Fails on commented-out code and on a to-do without an id"
	keeps:       "the check for TOML, YAML and CUE files"
	replaced_by: "Oxlint rules for TypeScript files"
	remaining:   "the TypeScript part is still here until an Oxlint rule for commented-out code is enabled"
	alternatives: [
		{name: "Oxlint rules", url: "https://oxc.rs/docs/guide/usage/linter/rules.html", read: "2026-12-10"},
	]
}
