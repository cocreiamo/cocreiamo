package inhouse

inHouse: "shared/tools/src/lib/user-content-logs.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Refuses a console or logger call whose argument is a request or response body, form data, a prompt, messages or a whole request or response (requirement noLogCallCarriesUserContent)"
	reason:     "no rule of the pinned Oxlint reads what a log call takes (no-console refuses every call); its JS plugins are alpha and the standalone binary that mise pins ran a plugin config without loading it, as tried on 2026-12-10; ast-grep would fit, as a YAML rule with valid and invalid cases, but it is one more tool in mise, CI and the lock for one rule; the reading here is a pure function on the tracked text with its companion, to be replaced by the Oxlint rule when JS plugins leave alpha in the pinned binary"
	alternatives: [
		{name: "Oxlint JS plugins (jsPlugins)", url: "https://oxc.rs/docs/guide/usage/linter/js-plugins.html", read: "2026-12-10"},
		{name: "ast-grep rules and rule tests", url: "https://ast-grep.github.io/guide/test-rule.html", read: "2026-12-10"},
	]
}
