package inhouse

inHouse: "infrastructure/tools/src/bin/pipeline-classify.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Decides whether the pipeline may approve a plan by itself: no destroy, replace, import or one-way door, nothing the apply runs from changed"
	keeps:       "Shrink pending: the destroy and replace rules over tofu show -json are Rego for conftest; the gate (the reviewer verdict and the switch) stays typed. Not applied in this change: it needs conftest pinned and its lock written, and the 562 lines carry per-type narrowing rules that must be ported with tests"
	replaced_by: "conftest (OPA policies on JSON)"
	remaining:   "the shrink the census names, as the keeps field says"
	alternatives: [
		{name: "conftest (OPA policies on JSON)", url: "https://www.conftest.dev/", read: "2026-12-10"},
	]
}
