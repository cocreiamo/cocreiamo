package inhouse

inHouse: "shared/tools/src/bin/components-show.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Says which components a change touches"
	keeps:       "the mapping from affected Bazel targets to components"
	replaced_by: "target-determinator, already used for the affected tests"
	remaining:   "the component walk of lib/components.ts is still here"
	alternatives: [
		{name: "target-determinator", url: "https://github.com/bazel-contrib/target-determinator", read: "2026-12-10"},
	]
}
