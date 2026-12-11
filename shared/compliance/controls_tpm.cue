// The controls of the Secure Controls Framework domain TPM (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"a-supplier-is-used-only-with-a-register-line-and-security-assessment": {
		"title": "Every service provider used by the organization or its client sites has one register line (data class, contact, security assessment, review date) before it is used."
		"scf": [
			"PRM-07",
			"PRM-08",
			"PRM-09",
			"RSK-20",
			"TDA-02",
			"TDA-05",
			"TPM-01",
			"TPM-02",
			"TPM-03",
			"TPM-04",
			"TPM-04.1",
			"TPM-05",
			"TPM-08",
		]
		"applies": {
			"any": [
				{
					"all": [
						{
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
						},
						{
							"fact": "is-essential-or-important-entity"
						},
					]
				},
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
					"requirement": "aSupplierIsUsedOnlyWithARegisterLineAndSecurityAssessment"
					"todo":        "One register file in the public monorepo (no client or tenant names) and one mise task suppliers:check that compares it with providers in infrastructure/*.tf and .github/workflows. Test: suppliers:check fails when a provider found in infrastructure/*.tf or .github/workflows has no register line or lacks data class, contact or assessment."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aSupplierIsUsedOnlyWithARegisterLineAndSecurityAssessment"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"build-produces-a-bill-of-materials-of-its-components": {
		"title": "Every release carries an SBOM of its dependencies, which are pinned and scanned (pinning and scanning are enforced by existing requirements every-install-reads-its-lock-file and artefacts-and-dependencies-are-scanned-for-known-vulnerabilities)."
		"scf": [
			"TPM-03"
		]
		"applies": {
			"any": [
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
					"kind":        "test"
					"requirement": "buildProducesABillOfMaterialsOfItsComponents"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "buildProducesABillOfMaterialsOfItsComponents"
					"todo":        "Release workflow in releases/ generates the SBOM and attaches it to the release; Renovate, OSV, Trivy and Scorecard already scan; pinact checks digests. Test: Release test that the SBOM is attached to each release, plus pinact check for action and image digests."
				},
			]
		}
		"params": {}
	}
	"every-personal-data-supplier-has-a-recorded-dpa": {
		"title": "Every supplier flagged as processing personal data has an accepted DPA (date and reference) and its security terms recorded, supporting the GDPR processor role and Art. 30(2) record."
		"scf": [
			"TPM-05"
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
					"requirement": "everyPersonalDataSupplierHasARecordedDpa"
					"todo":        "A dpa field in the same supplier register, checked by suppliers:check; client-site suppliers are listed per client in the private monorepo. Test: suppliers:check fails when a supplier flagged as personal-data has no dpa date and reference."
				},
				{
					"kind":        "attestation"
					"attestation": "the-providers-dpas-are-accepted"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "attestation"
						"attestation": "the-providers-dpas-are-accepted"
					}
				},
			]
		}
		"params": {}
	}
	"every-supplier-is-reviewed-yearly": {
		"title": "Every supplier is reviewed at least every 12 months and its changes are watched; an overdue review becomes a work record."
		"scf": [
			"TPM-08"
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
					"requirement": "everySupplierIsReviewedYearly"
					"todo":        "due.yml opens one work record per supplier yearly from the register last_reviewed field; checked by suppliers:check. Test: suppliers:check fails when any last_reviewed is older than 12 months; due-scan test that a work record is opened."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everySupplierIsReviewedYearly"
					"todo":        "due.yml opens one work record per supplier yearly from the register last_reviewed field; checked by suppliers:check. Test: suppliers:check fails when any last_reviewed is older than 12 months; due-scan test that a work record is opened."
				},
			]
		}
		"params": {}
	}
}
