package inhouse

inHouse: "infrastructure/tools/src/bin/pipeline-show-diagnostics.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Prints the errors of the units that failed, without the detail that may hold a value"
	reason:     "The redaction rule is ours (ADR-0008); no tool knows which parts of a provider error are values"
	alternatives: [
		{name: "OpenTofu plan", url: "https://opentofu.org/docs/cli/commands/plan/", read: "2026-12-10"},
	]
}
