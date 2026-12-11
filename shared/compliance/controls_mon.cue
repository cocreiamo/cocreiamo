// The controls of the Secure Controls Framework domain MON (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"audit-log-storage-has-room-for-the-full-retention": {
		"title": "Audit log storage always has room to hold the full 400-day retention, with headroom."
		"scf": [
			"MON-05",
			"MON-10",
		]
		"applies": {
			"any": [
				{
					"component": "organization"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "auditLogStorageHasRoomForTheFullRetention"
			"todo":        "mise task audit:check-capacity in the scheduled audit-log workflow; a red run opens a work record via the existing failed-scheduled-run requirement. Test: audit:check-capacity fails when archive size or quota growth leaves less than the headroom for the retention period, and its violation test."
		}
		"params": {}
	}
	"every-platform-audit-log-is-collected-and-kept-in-europe": {
		"title": "Every platform and every service that holds identities has its audit log collected daily into one encrypted EU archive kept at least 400 days, and a gap (no new archived object for 36 hours, or a source without a fetch task) fails a scheduled check."
		"scf": [
			"MON-02",
			"MON-03",
			"MON-04",
			"MON-04.1",
			"MON-05",
			"MON-09",
		]
		"applies": {
			"any": [
				{
					"component": "organization"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyPlatformAuditLogIsCollectedAndKeptInEurope"
					"todo":        "Existing scheduled audit-log workflow (audit-log.yml) with one fetch task per listed source, archived to the EU bucket; a mise check on source list vs fetch tasks and archive freshness. Builds on edge-audit-log-is-read-daily-through-the-api, edge-audit-archive-is-kept-four-hundred-days-in-europe and cloud-audit-log-is-kept-four-hundred-days-in-europe, which stay as parts. Test: Scheduled mise check: every listed source has a fetch task, and the newest archived object per source is under 36 hours old; fails otherwise and opens a work record. Plus its violation test. Manual: yearly review of the source list."
				},
				{
					"kind": "parts"
					"parts": [
						{
							"kind":         "periodic"
							"workflow":     "audit-log.yml"
							"cadence_days": 2
						},
						{
							"kind":        "pending"
							"planned":     "periodic"
							"requirement": "everyPlatformAuditLogIsCollectedAndKeptInEurope"
							"todo":        "Existing scheduled audit-log workflow (audit-log.yml) with one fetch task per listed source, archived to the EU bucket; a mise check on source list vs fetch tasks and archive freshness. Builds on edge-audit-log-is-read-daily-through-the-api, edge-audit-archive-is-kept-four-hundred-days-in-europe and cloud-audit-log-is-kept-four-hundred-days-in-europe, which stay as parts. Test: Scheduled mise check: every listed source has a fetch task, and the newest archived object per source is under 36 hours old; fails otherwise and opens a work record. Plus its violation test. Manual: yearly review of the source list."
						},
					]
				},
			]
		}
		"params": {}
	}
}
