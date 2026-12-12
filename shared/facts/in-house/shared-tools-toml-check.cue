package inhouse

inHouse: "shared/tools/src/bin/toml-check.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Runs `taplo fmt --check` and names the refused files from exit statuses"
	reason:     "taplo 0.10.0, the latest release, loses the error line that names the file when it exits, and has no option that writes it reliably"
	alternatives: [
		{name: "taplo fmt --check alone", url: "https://taplo.tamasfe.dev/cli/usage/formatting.html", read: "2026-12-12"},
		{name: "prettier-plugin-toml in the prettier check: another formatter (tombit) to move every file to", url: "https://github.com/un-ts/prettier/tree/master/packages/toml", read: "2026-12-12"},
	]
}
