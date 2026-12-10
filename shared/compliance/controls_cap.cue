// The controls of the Secure Controls Framework domain CAP (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"production-capacity-stays-below-its-declared-limits": {
		"title": "Production capacity and spend are measured against declared limits, and an alert is raised before any limit is exhausted."
		"scf": [
			"CAP-01"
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
			"requirement": "productionCapacityStaysBelowItsDeclaredLimits"
			"todo":        "Declared limits kept in one file in architecture/ (Cloudflare plan quotas for R2, D1, Workers, Pages and the monthly budget of about 50 EUR); a weekly.yml step reads Cloudflare usage through the API and fails above 80 percent of any limit; the failure opens a work record through the existing requirement shared/requirements/cost-and-status-alerts-become-work-records.sysml. Test: Fitness function in weekly.yml: feed a usage fixture above the threshold and assert the step fails and opens one work record; feed one below and assert it passes. Until the step exists, manual: the founder reads the usage report monthly."
		}
		"params": {}
	}
}
