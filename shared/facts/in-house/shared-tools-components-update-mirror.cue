package inhouse

inHouse: "shared/tools/src/bin/components-update-mirror.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Copies a folder to its public repository"
	keeps:       "the token in the environment of Copybara only, and its exit 4 (nothing to migrate) read as success"
	replaced_by: "Copybara does the whole copy (copy.bara.sky)"
	remaining:   ""
	alternatives: [
		{name: "Copybara", url: "https://github.com/google/copybara", read: "2026-12-10"},
	]
}
