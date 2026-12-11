// The controls of the Secure Controls Framework domain CLD (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"cloud-resources-follow-the-eu-baseline-checked-in-code": {
		"title": "Every cloud resource is declared in code, sits in the EU jurisdiction, is private and encrypted, and a resource that breaks this baseline is refused before it is applied."
		"scf": [
			"CLD-01",
			"CLD-02",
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
					"planned":     "test"
					"requirement": "cloudResourcesFollowTheEuBaselineCheckedInCode"
					"todo":        "One conftest (OPA) policy set in shared/ run by the existing infrastructure configuration scan in ci.yml over infrastructure/*.tf; it fails on a non-EU jurisdiction (R2, D1), a public bucket or missing encryption. It extends the existing scan requirement shared/requirements/infrastructure-code-is-scanned-for-misconfiguration.sysml, which has no EU rule today. The declared baseline is the allowed-providers strategy document, whose path was named by the source checklist and not opened. Test: Automated policy unit tests: a fixture with a non-EU jurisdiction, one with a public bucket and one without encryption must each fail the scan, and a compliant fixture must pass; the scan runs on every commit."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "cloudResourcesFollowTheEuBaselineCheckedInCode"
					"todo":        "One conftest (OPA) policy set in shared/ run by the existing infrastructure configuration scan in ci.yml over infrastructure/*.tf; it fails on a non-EU jurisdiction (R2, D1), a public bucket or missing encryption. It extends the existing scan requirement shared/requirements/infrastructure-code-is-scanned-for-misconfiguration.sysml, which has no EU rule today. The declared baseline is the allowed-providers strategy document, whose path was named by the source checklist and not opened. Test: Automated policy unit tests: a fixture with a non-EU jurisdiction, one with a public bucket and one without encryption must each fail the scan, and a compliant fixture must pass; the scan runs on every commit."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "cloudResourcesFollowTheEuBaselineCheckedInCode"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
}
