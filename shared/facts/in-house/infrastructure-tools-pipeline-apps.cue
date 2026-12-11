package inhouse

inHouse: "infrastructure/tools/src/bin/pipeline-apps.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Compares the GitHub Apps of the organization with apps/*.json"
	reason:     "The Terraform GitHub provider cannot manage Apps, and Scorecard and Allstar do not read them"
	alternatives: [
		{name: "Terraform GitHub provider", url: "https://registry.terraform.io/providers/integrations/github/latest/docs", read: "2026-12-10"},
	]
}
