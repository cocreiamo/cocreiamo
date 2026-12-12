// The controls of the Secure Controls Framework domain OPS (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"security-evidence-is-retained-for-the-support-period": {
		"title": "Security evidence (scan results, test and build attestations, review records) is gathered automatically by the pipeline, stored append-only, and kept for at least the five-year support period, including in the nightly encrypted backup."
		"scf": [
			"OPS-04",
			"TDA-03",
			"TDA-06",
		]
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "securityEvidenceIsRetainedForTheSupportPeriod"
					"todo":        "Pipeline writes evidence to one append-only prefix in an EU R2 bucket; the existing nightly encrypted backup (infrastructure/backups) includes that prefix; retention lock set to 5 years. Test: Tofu test in infrastructure/backups/tests/backups.tftest.hcl asserting the evidence prefix is in the backup scope and retention is at least 5 years, plus the existing append-only check (metrics-series-is-append-only style) on the evidence prefix."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "securityEvidenceIsRetainedForTheSupportPeriod"
					"todo":        "Pipeline writes evidence to one append-only prefix in an EU R2 bucket; the existing nightly encrypted backup (infrastructure/backups) includes that prefix; retention lock set to 5 years. Test: Tofu test in infrastructure/backups/tests/backups.tftest.hcl asserting the evidence prefix is in the backup scope and retention is at least 5 years, plus the existing append-only check (metrics-series-is-append-only style) on the evidence prefix."
				},
			]
		}
		"params": {}
	}
}
