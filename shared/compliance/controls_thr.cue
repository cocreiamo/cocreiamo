// The controls of the Secure Controls Framework domain THR (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"a-known-exploited-vulnerability-in-our-inventory-opens-a-work-record": {
		"title": "A vulnerability on the CISA Known Exploited Vulnerabilities list that affects a component in our inventory opens a work record within one week and is fixed within the fixed patch time."
		"scf": [
			"THR-03",
			"THR-04",
		]
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "organization"
				},
				{
					"component": "private-monorepo"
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
					"planned":     "periodic"
					"requirement": "aKnownExploitedVulnerabilityInOurInventoryOpensAWorkRecord"
					"todo":        "Weekly GitHub Actions workflow kev-check.yml in shared/ that matches the KEV catalog against the OSV scanner and SBOM inventory output and opens a work record in work/; client sites covered through the same inventory. Yearly manual review of threat sources. Test: Fitness function kev-check_detects_violation: a fixture inventory containing a KEV-listed component must make the workflow open a record; a clean fixture must not."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aKnownExploitedVulnerabilityInOurInventoryOpensAWorkRecord"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
}
