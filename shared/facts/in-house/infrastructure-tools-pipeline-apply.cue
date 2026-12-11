package inhouse

inHouse: "infrastructure/tools/src/bin/pipeline-apply.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Applies the plan that was approved, from the encrypted saved plans of the same run"
	reason:     "No tool applies an approved plan while keeping the plan encrypted and every value out of the public log (ADR-0008)"
	alternatives: [
		{name: "OpenTofu plan and apply", url: "https://opentofu.org/docs/cli/commands/plan/", read: "2026-12-10"},
	]
}
