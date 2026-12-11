package inhouse

inHouse: "infrastructure/tools/src/bin/pipeline-leak-check.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Searches the public logs of the pipeline runs for any value of the encrypted files, and fails on a finding"
	keeps:       "Shrink pending: GitHub masking covers registered secrets and gitleaks covers patterns, but only this search knows the exact values of our encrypted files; the pattern part can move to gitleaks --no-git later"
	replaced_by: "gitleaks"
	remaining:   "the shrink the census names, as the keeps field says"
	alternatives: [
		{name: "gitleaks", url: "https://github.com/gitleaks/gitleaks", read: "2026-12-10"},
	]
}
