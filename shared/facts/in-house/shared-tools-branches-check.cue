package inhouse

inHouse: "shared/tools/src/bin/branches-check.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Reports work branches of the remote whose last commit is older than two days"
	keeps:       "the age limit of a work branch, which no tool states, and the prefixes of a work branch"
	replaced_by: "git for-each-ref selects the work branches by their prefixes and strips the remote name; GitHub's automatic deletion of merged head branches and the lefthook post-merge job remove the merged ones"
	remaining:   ""
	alternatives: [
		{name: "Managing the automatic deletion of branches", url: "https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-the-automatic-deletion-of-branches", read: "2026-12-10"},
		{name: "git for-each-ref (patterns, refname:lstrip)", url: "https://git-scm.com/docs/git-for-each-ref", read: "2026-12-10"},
	]
}
