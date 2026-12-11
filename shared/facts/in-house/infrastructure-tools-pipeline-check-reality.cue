package inhouse

inHouse: "infrastructure/tools/src/bin/pipeline-check-reality.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "The reverse drift check: lists what exists on Google Cloud (Cloud Asset Inventory over the organization), Cloudflare and GitHub, and fails on any resource no state holds, the register of things configured by hand does not declare and the platform did not make by itself (everyResourceThatExistsIsHeldOrDeclared)"
	reason:     "the inventory is adopted, not built: Cloud Asset Inventory and the list interfaces of Cloudflare and GitHub; what is ours is the thin comparison with the states, which no maintained tool can do here, because the states are encrypted by OpenTofu (state encryption with a key of Cloud KMS) and every tool read reads state files itself: driftctl is in maintenance mode, covers no Cloudflare and reads state files; Steampipe with its Terraform plugin parses state files and needs a database service; Cloud Custodian judges resources by their attributes and knows no state; Terraformer is archived and only drafts code"
	alternatives: [
		{name: "driftctl (maintenance mode, Apache-2.0)", url: "https://github.com/snyk/driftctl", read: "2026-12-10"},
		{name: "Steampipe with the GCP and Terraform plugins", url: "https://hub.steampipe.io/plugins/turbot/terraform", read: "2026-12-10"},
		{name: "Cloud Custodian", url: "https://github.com/cloud-custodian/cloud-custodian", read: "2026-12-10"},
		{name: "Terraformer (archived)", url: "https://github.com/GoogleCloudPlatform/terraformer", read: "2026-12-10"},
		{name: "Cloud Asset Inventory, search-all-resources (adopted as the inventory)", url: "https://docs.cloud.google.com/sdk/gcloud/reference/asset/search-all-resources", read: "2026-12-10"},
		{name: "the drift tools judged in ADR 0023 (Terramate, OpenTaco, Driftive, tfaction, Spacelift): each compares only what the code knows", url: "https://terramate.io/docs/cli/automation/github-actions/drift-check-workflow", read: "2026-12-09"},
	]
}
