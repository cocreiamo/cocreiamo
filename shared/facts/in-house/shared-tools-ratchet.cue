package inhouse

inHouse: "shared/tools/src/bin/ratchet.ts": {
	verdict:     "adopt"
	owner_role:  "platform"
	purpose:     "Fails when the measured test coverage is more than a point above its floor, so the floor is raised in the same change"
	replaced_by: "Vitest coverage.thresholds.autoUpdate, set in shared/tools and architecture/tools; this command is removed when services/ and infrastructure/ stop calling it"
	alternatives: [
		{name: "Vitest coverage thresholds.autoUpdate", url: "https://vitest.dev/config/coverage#coverage-thresholds-autoupdate", read: "2026-12-10"},
	]
}
