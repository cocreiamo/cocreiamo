package inhouse

inHouse: "shared/tools/src/bin/components-show.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Says which components a change touches, the jobs that check them and the test targets it affects, from one comparison"
	reason:     "target-determinator already computes the affected targets; what stays is the folder of each affected target among the declared components, the static:check split of a folder and the test query. Reading the affected :component targets instead was rejected: a component target holds its dependencies, so a change of shared/ would touch every folder, against the requirement that a change touches only the folders it lies in"
	alternatives: [
		{name: "target-determinator", url: "https://github.com/bazel-contrib/target-determinator", read: "2026-12-10"},
	]
}
