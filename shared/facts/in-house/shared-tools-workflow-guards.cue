package inhouse

inHouse: "shared/tools/src/bin/workflow-guards.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Checks the generated workflows for rules no vendor tool checks: the agent kill switch, the required merge check, the runner hardening, the standard runner, the allowed-actions list"
	keeps:       "the kill switch, the merge gate, the runner hardening, the agent checkout rule, the runner names and the allowed-actions list"
	replaced_by: "zizmor audits dangerous-triggers, template-injection and excessive-permissions (tests/tree/workflow-rules-by-vendor.test.ts runs it on wrong workflows); the CUE vocabulary requires the timeout of every job"
	remaining:   "the allowed-actions list moves to zizmor forbidden-uses once .github/zizmor.yml, owned by the pipeline lane, carries it"
	alternatives: [
		{name: "zizmor audits", url: "https://docs.zizmor.sh/audits/", read: "2026-12-10"},
		{name: "zizmor configuration", url: "https://docs.zizmor.sh/configuration/", read: "2026-12-10"},
	]
}
