package inhouse

inHouse: "shared/tools/src/bin/branches-check.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Reports work branches of the remote whose last commit is older than two days"
	keeps:       "the age limit and the list of work branch names"
	replaced_by: "GitHub's automatic deletion of merged head branches and the lefthook post-merge job that removes local branches whose remote is gone"
	remaining:   "the report could become a gh api listing; not done"
	alternatives: [
		{name: "Managing the automatic deletion of branches", url: "https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-the-automatic-deletion-of-branches", read: "2026-12-10"},
	]
}
