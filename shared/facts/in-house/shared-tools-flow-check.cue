package inhouse

inHouse: "shared/tools/src/bin/flow-check.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Fails a pull request whose base is not main, and one of an agent beyond the limit of work in progress of the repository (shared/facts/flow.cue)"
	reason:     "No setting of GitHub refuses a pull request by its base or counts the open ones of a kind; rulesets protect the target branch, not the base a pull request picks, and Trunk's merge queue has no limit of open pull requests. The command is two pure functions over the answer of gh pr list."
	alternatives: [
		{name: "GitHub rulesets", url: "https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets", read: "2026-12-11"},
		{name: "GitHub merge queue", url: "https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-a-merge-queue", read: "2026-12-11"},
		{name: "Trunk merge queue", url: "https://docs.trunk.io/merge-queue", read: "2026-12-11"},
	]
}
