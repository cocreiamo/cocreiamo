package inhouse

inHouse: "shared/tools/src/bin/components-update-mirror.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Copies a folder to its public repository"
	keeps:       "a thin adapter for the token and the labels"
	replaced_by: "Copybara does the copy"
	remaining:   "the copy logic of lib/mirror.ts is still here"
	alternatives: [
		{name: "Copybara", url: "https://github.com/google/copybara", read: "2026-12-10"},
	]
}
