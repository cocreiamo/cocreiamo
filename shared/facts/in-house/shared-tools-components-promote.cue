package inhouse

inHouse: "shared/tools/src/bin/components-promote.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Moves the green/ reference of a component forward after its tests pass"
	keeps:       "the order of the gate: the tests and checks of the component and of its dependencies, then the push"
	replaced_by: "one git push of HEAD to green/<folder>, which git refuses when it is not a fast-forward and which creates the ref when it is missing (the three calls to the refs API are gone); Bazel queries name the packages and tests"
	remaining:   ""
	alternatives: [
		{name: "git push (fast-forward only without --force)", url: "https://git-scm.com/docs/git-push", read: "2026-12-10"},
		{name: "GitHub REST API, git references", url: "https://docs.github.com/en/rest/git/refs", read: "2026-12-10"},
	]
}
