package inhouse

inHouse: "infrastructure/tools/src/bin/pipeline-handover.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Hands credentials listed in secrets/handovers to the Environments that need them, without printing a value"
	keeps:       "Shrink pending: github_actions_environment_secret would replace it where the value may enter the state; these values must not (ADR-0008), so the command stays until each is classified"
	replaced_by: "github_actions_environment_secret"
	remaining:   "the shrink the census names, as the keeps field says"
	alternatives: [
		{name: "github_actions_environment_secret", url: "https://registry.terraform.io/providers/integrations/github/latest/docs", read: "2026-12-10"},
	]
}
