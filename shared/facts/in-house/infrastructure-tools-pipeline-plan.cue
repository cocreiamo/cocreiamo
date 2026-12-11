package inhouse

inHouse: "infrastructure/tools/src/bin/pipeline-plan.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Plans every unit that changed, saves the plans encrypted and writes the public summary without values"
	reason:     "Atlantis, Terragrunt run --all and OpenTofu cover plan and apply but not a public log without values with encrypted plans (ADR-0008)"
	alternatives: [
		{name: "OpenTofu plan", url: "https://opentofu.org/docs/cli/commands/plan/", read: "2026-12-10"},
		{name: "Atlantis", url: "https://www.runatlantis.io/", read: "2026-12-10"},
	]
}
