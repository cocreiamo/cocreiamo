package inhouse

inHouse: "shared/tools/src/bin/dora-report.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Computes the four DORA measures per week from the deploy runs on main and the merged pull requests of GitHub"
	reason:     "The maintained tools read the measures from a hosted service or a database with its own agent; the monorepo has two sources, both on GitHub, and a definition of its own (what a deployment is), so the command is a pure computation over what `gh api` returns"
	alternatives: [
		{name: "Four Keys of Google", url: "https://github.com/dora-team/fourkeys", read: "2026-12-10"},
		{name: "the DORA metrics of GitHub's own insights", url: "https://docs.github.com/en/actions/administering-github-actions/viewing-github-actions-metrics", read: "2026-12-10"},
	]
}
