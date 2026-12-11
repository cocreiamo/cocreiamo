package inhouse

inHouse: "infrastructure/tools/src/bin/plan-show.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Shows the full detail of the plans and logs of a pipeline run to a maintainer, with their own sign-in"
	keeps:       "Shrink pending: gh run view and gh run download give the logs; the decryption of the saved plans with the maintainer's key is the part that stays"
	replaced_by: "gh run download"
	remaining:   "the shrink the census names, as the keeps field says"
	alternatives: [
		{name: "gh run download", url: "https://cli.github.com/manual/gh_run_download", read: "2026-12-10"},
	]
}
