package inhouse

inHouse: "infrastructure/tools/src/bin/pipeline-heartbeat-handover.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Hands the addresses of the heartbeats, read from the state of the unit that declares them, to one secret of an Environment without printing them"
	reason:     "The pipeline's own handover (pipeline-handover) writes credentials of secrets/apply/ and never an output of a state; this one reads one output and sets one secret through the input of gh"
	alternatives: [
		{name: "the handover of the pipeline (secrets/handovers)", url: "https://cli.github.com/manual/gh_secret_set", read: "2026-12-10"},
		{name: "the GitHub provider's environment secret resource in the unit", url: "https://registry.opentofu.org/providers/integrations/github/latest/docs/resources/actions_environment_secret", read: "2026-12-10"},
	]
}
