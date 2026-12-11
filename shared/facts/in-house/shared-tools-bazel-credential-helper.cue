package inhouse

inHouse: "shared/tools/src/bin/bazel-credential-helper.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "The Bazel credential helper of a job of the default branch: presents the job's GitHub OIDC token to the build cache"
	reason:     "No maintained helper asks GitHub Actions for an OIDC token: tweag's credential-helper covers static tokens, cloud keys and registries, Aspect's covers its own clusters; the helper is the Bazel specification over one fetch"
	alternatives: [
		{name: "Credential helper specification", url: "https://github.com/EngFlow/credential-helper-spec", read: "2026-12-11"},
		{name: "tweag/credential-helper", url: "https://github.com/tweag/credential-helper", read: "2026-12-11"},
		{name: "Aspect Workflows credential helper", url: "https://docs.aspect.build/workflows/features/external-remote", read: "2026-12-11"},
	]
}
