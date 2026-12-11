package inhouse

inHouse: "shared/tools/src/bin/comments-check.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Fails on commented-out code and on a to-do without an id"
	keeps:       "the reading of the files Oxlint does not parse (Python, shell, TOML, YAML, SysML, OpenTofu, JavaScript), and the judgement of one comment, which the Oxlint rule calls"
	replaced_by: "Oxlint parses every TypeScript file and runs the judgement as the JS plugin rule comments/no-dead-code-or-unowned-todo (src/oxlint/comments.ts); no built-in rule fits: no-warning-comments refuses every to-do, even one with an id, and there is no rule for commented-out code"
	remaining:   ""
	alternatives: [
		{name: "Oxlint built-in rules (eslint/no-warning-comments)", url: "https://oxc.rs/docs/guide/usage/linter/rules/eslint/no-warning-comments.html", read: "2026-12-10"},
		{name: "Oxlint JS plugins (alpha; loaded only by the npm distribution, observed with 1.97.0)", url: "https://oxc.rs/docs/guide/usage/linter/js-plugins.html", read: "2026-12-10"},
	]
}
