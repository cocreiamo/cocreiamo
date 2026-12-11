package inhouse

inHouse: "shared/tools/src/bin/components-promote.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Moves the green/ reference of a component forward after its tests pass"
	keeps:       "about twenty lines of git logic"
	replaced_by: "target-determinator for the affected components"
	remaining:   "the shrink to the git logic is not done"
	alternatives: [
		{name: "target-determinator", url: "https://github.com/bazel-contrib/target-determinator", read: "2026-12-10"},
	]
}
