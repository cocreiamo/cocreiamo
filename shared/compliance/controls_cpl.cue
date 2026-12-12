// The controls of the Secure Controls Framework domain CPL (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"a-current-record-of-processing-exists-for-every-activity-and-client": {
		"title": "A current Art. 30(1) record and, for each client, an Art. 30(2) record plus a DPA exist for every processing activity."
		"scf": [
			"CPL-04",
			"PRI-05",
		]
		"applies": {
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
							"component": "public-monorepo"
						},
					]
				},
				{
					"fact": "processes-personal-data"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aCurrentRecordOfProcessingExistsForEveryActivityAndClient"
					"todo":        "One schema-validated register under the architecture folder, checked by the mise task privacy:records-check in CI (schema validation and one entry and one DPA per client folder). Test: privacy:records-check fails on a client folder without a record entry or DPA and on a record that breaks the schema; manual review whenever a store or client is added."
				},
				{
					"kind":        "attestation"
					"attestation": "a-record-of-processing-is-kept"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind": "parts"
						"parts": [
							{
								"kind":        "attestation"
								"attestation": "a-record-of-processing-is-kept"
							},
							{
								"kind":        "attestation"
								"attestation": "each-client-site-has-a-processing-contract"
							},
						]
					}
				},
			]
		}
		"params": {}
	}
	"due-dates-become-work-items": {
		"title": "Every non-conformity is corrected by a dated work record, and one that passes its due date is reopened as a work item."
		"scf": [
			"CPL-06",
			"IAO-10",
			"IAO-12",
			"RSK-17",
			"TDA-20.1",
			"TPM-18",
			"VPM-06",
			"VPM-06.1",
			"VPM-06.2",
		]
		"applies": {
			"all": [
				{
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
				},
				{
					"fact": "is-essential-or-important-entity"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "test"
					"requirement": "dueDatesBecomeWorkItems"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "dueDatesBecomeWorkItems"
					"todo":        "The existing due scan (due.yml) over work records, with overdue ones surfaced in the readiness report blockers. Test: The existing test of the due scan, plus a case where a non-conformity record past its due date opens a work item."
				},
			]
		}
		"params": {}
	}
	"every-file-licensed": {
		"title": "Every file and dependency has a known licence, checked against an allowlist."
		"scf": [
			"CPL-01.1"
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
			"kind":        "pending"
			"planned":     "test"
			"requirement": "everyFileLicensed"
			"todo":        "REUSE check (licenses:check) plus a Trivy licence scan in trivy.yml failing on a denylist; the existing requirement is extended to dependencies. Test: licenses:check and the Trivy licence scan fail on an unlicensed file or a denied licence; manual: client asset licence review at handover."
		}
		"params": {}
	}
	"every-legal-and-contractual-duty-maps-to-one-requirement-with-a-test": {
		"title": "Every legal and contractual duty, including each Art. 5 GDPR principle, maps to one requirement that has a test."
		"scf": [
			"CPL-01",
			"CPL-04",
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
							"fact": "processes-personal-data"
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
					"requirement": "everyLegalAndContractualDutyMapsToOneRequirementWithATest"
					"todo":        "One duty register (OSCAL-style rows) in the architecture folder, checked by a script in CI. Test: Automated check that every register row names an existing requirement file with a verification and that every Art. 5 principle has a row; manual: yearly review by the founder."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyLegalAndContractualDutyMapsToOneRequirementWithATest"
					"todo":        "One duty register (OSCAL-style rows) in the architecture folder, checked by a script in CI. Test: Automated check that every register row names an existing requirement file with a verification and that every Art. 5 principle has a row; manual: yearly review by the founder."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyLegalAndContractualDutyMapsToOneRequirementWithATest"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"software-security-requirements-are-documented-per-product-and-tested": {
		"title": "Every product has documented security requirements, each with its test, reviewed yearly"
		"scf": [
			"CPL-02",
			"TDA-06",
			"TDA-11.1",
		]
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "private-monorepo"
				},
				{
					"component": "product"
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
					"requirement": "softwareSecurityRequirementsAreDocumentedPerProductAndTested"
					"todo":        "The current evidence (shared/agents/core.md) is a list of agent working rules, not product security requirements; replace it. Write the 'Secure development' policy section for software we write (CRA Annex I, OWASP ASVS level, WCAG 2.2 AA for sites, GDPR by design) pointing to SysML requirements with tests, and make anima start with the CRA Annex I set as requirements. Record that the requirements are reviewed yearly. Verify: manual: yearly review of the policy against the requirement list; automatic: model check that each linked requirement has a verification …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "softwareSecurityRequirementsAreDocumentedPerProductAndTested"
					"todo":        "The current evidence (shared/agents/core.md) is a list of agent working rules, not product security requirements; replace it. Write the 'Secure development' policy section for software we write (CRA Annex I, OWASP ASVS level, WCAG 2.2 AA for sites, GDPR by design) pointing to SysML requirements with tests, and make anima start with the CRA Annex I set as requirements. Record that the requirements are reviewed yearly. Verify: manual: yearly review of the policy against the requirement list; automatic: model check that each linked requirement has a verification …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "softwareSecurityRequirementsAreDocumentedPerProductAndTested"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"the-supervisory-authority-can-reach-a-named-contact-and-get-the-records": {
		"title": "A named contact answers the supervisory authority and the records can be produced on request."
		"scf": [
			"CPL-04"
		]
		"applies": {
			"all": [
				{
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "public-monorepo"
						},
					]
				},
				{
					"fact": "processes-personal-data"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "theSupervisoryAuthorityCanReachANamedContactAndGetTheRecords"
			"todo":        "A single contact page naming the security@ alias and the records location, with a CI link check on its references. Test: CI link check resolves every reference of the page; manual: the founder reviews the page yearly."
		}
		"params": {}
	}
}
