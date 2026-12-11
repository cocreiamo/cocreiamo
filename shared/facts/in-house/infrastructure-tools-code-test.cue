package inhouse

inHouse: "infrastructure/tools/src/bin/code-test.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Runs the OpenTofu tests of every unit that has them, in parallel, each with its own plugin directory"
	keeps:       "Shrink pending: tofu test is native and the Bazel macro tofu_suite already runs it per unit; this runner stays for the shared plugin cache and the parallel run on a maintainer's machine until the macro replaces it"
	replaced_by: "tofu test"
	remaining:   "the shrink the census names, as the keeps field says"
	alternatives: [
		{name: "tofu test", url: "https://opentofu.org/docs/cli/commands/test/", read: "2026-12-10"},
	]
}
