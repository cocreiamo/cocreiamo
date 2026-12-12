package inhouse

inHouse: "shared/tools/src/bin/readiness-report.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Weekly report of the counts that may only fall, the Scorecard result and the framework checklists, compared with the last report"
	keeps:       "the counts, which no tool reads; the checklists are computed by shared/tools/src/bin/compliance.ts"
	replaced_by: "OpenSSF Scorecard JSON for the repository-setting items"
	remaining:   "the repository-setting items are still read by hand in lib/readiness.ts"
	alternatives: [
		{name: "OpenSSF Allstar", url: "https://github.com/ossf/allstar", read: "2026-12-10"},
		{name: "OSCAL compliance-trestle", url: "https://github.com/oscal-compass/compliance-trestle", read: "2026-12-10"},
	]
}
