package inhouse

inHouse: "infrastructure/tools/src/bin/bootstrap.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Plans or applies the bootstrap by hand with the maintainer's own sign-in"
	keeps:       "Shrink pending: the wrapper stays as the census says (the sign-in and the arguments are ours); terragrunt run --all covers the rest"
	replaced_by: "terragrunt run --all"
	remaining:   "the shrink the census names, as the keeps field says"
	alternatives: [
		{name: "terragrunt run --all", url: "https://terragrunt.gruntwork.io/docs/features/units/", read: "2026-12-10"},
	]
}
