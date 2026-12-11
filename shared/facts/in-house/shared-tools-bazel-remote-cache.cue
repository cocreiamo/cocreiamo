package inhouse

inHouse: "shared/tools/src/bin/bazel-remote-cache.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Chooses the configuration of the remote cache a hosted run takes, reading the event and the ref GitHub sets"
	reason:     "The choice is the rule of a requirement and belongs in typed code, not in a condition of a workflow; Bazel reads a user .bazelrc natively and the configurations are in the root .bazelrc"
	alternatives: [
		{name: "bazel-contrib/setup-bazel (bazelrc input)", url: "https://github.com/bazel-contrib/setup-bazel", read: "2026-12-11"},
	]
}
