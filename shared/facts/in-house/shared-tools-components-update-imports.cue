package inhouse

inHouse: "shared/tools/src/bin/components-update-imports.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Brings pull requests of a mirror back into the monorepo"
	keeps:       "the loop over the labelled pull requests of the mirror (Copybara's github_pr_origin imports one pull request per run), closing those merged in the monorepo, and the token in the environment of the children only"
	replaced_by: "Copybara imports each pull request (required_labels); gh pr comment --edit-last --create-if-none keeps one announcement (the marker and the reading of comments are gone); one gh pr list reads state and address"
	remaining:   ""
	alternatives: [
		{name: "Copybara", url: "https://github.com/google/copybara", read: "2026-12-10"},
	]
}
