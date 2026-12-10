// The controls of the Secure Controls Framework domain PRI (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"a-clients-data-is-kept-for-a-declared-period": {
		"title": "Every personal-data store has a declared retention enforced by automatic expiry."
		"scf": [
			"PRI-30",
			"PRI-30.1",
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
					"kind":        "test"
					"requirement": "aClientsDataIsKeptForADeclaredPeriod"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "aClientsDataIsKeptForADeclaredPeriod"
					"todo":        "Scheduled mise task over engagement records plus a check that the R2 backup bucket in infrastructure/ carries a lifecycle rule. Test: Scheduled task and lifecycle check; yearly review of retention periods."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aClientsDataIsKeptForADeclaredPeriod"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"a-data-subject-request-is-answered-within-one-month": {
		"title": "A request to correct, erase, restrict or object to processing is answered within one month by one written runbook. Erasure of client data as processor follows a-clients-data-is-erased-when-asked."
		"scf": [
			"CPL-04",
			"PRI-02",
			"PRI-21",
			"PRI-24",
			"PRI-29.1",
			"PRI-35",
			"PRI-37.1",
			"PRI-39",
			"PRI-39.1",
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
									"component": "product"
								},
							]
						},
						{
							"fact": "processes-personal-data"
						},
					]
				},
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
					"all": [
						{
							"any": [
								{
									"component": "client-site"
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
					"all": [
						{
							"component": "public-monorepo"
						},
						{
							"fact": "processes-personal-data"
						},
					]
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aDataSubjectRequestIsAnsweredWithinOneMonth"
					"todo":        "One runbook with steps for rectification, erasure, restriction and objection, plus a request log; PRIVACY.md states the rights and the request address. Test: Pytest in architecture/tests checking PRIVACY.md for the rights and the contact; yearly dry-run request recorded in a work record."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "aDataSubjectRequestIsAnsweredWithinOneMonth"
					"todo":        "One runbook with steps for rectification, erasure, restriction and objection, plus a request log; PRIVACY.md states the rights and the request address. Test: Pytest in architecture/tests checking PRIVACY.md for the rights and the contact; yearly dry-run request recorded in a work record."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aDataSubjectRequestIsAnsweredWithinOneMonth"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"a-person-can-have-inaccurate-data-rectified": {
		"title": "Inaccurate personal data is rectified in every store and recipients are told"
		"scf": [
			"PRI-39.1"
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
							"component": "product"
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
					"planned":     "periodic"
					"requirement": "aPersonCanHaveInaccurateDataRectified"
					"todo":        "PRIVACY.md grants correction, but no procedure names where each store is corrected (Google Workspace profile, mail provider, CLA record, GitHub is the user's own). Add a 'rectification' section to the request runbook as a per-store table next to erasure.md, including the duty of Art. 19 to tell recipients. For anima, rectification must be a first-class operation in the data model, tested. Verify: manual: covered by the yearly dry run of the request runbook; for anima, an automated test of the update …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aPersonCanHaveInaccurateDataRectified"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"a-person-can-obtain-access-and-a-copy-of-their-data": {
		"title": "A person can obtain access to their data and a copy in a common format within one month"
		"scf": [
			"PRI-39.1"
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
							"component": "product"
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
					"planned":     "periodic"
					"requirement": "aPersonCanObtainAccessAndACopyOfTheirData"
					"todo":        "PRIVACY.md grants the right to see data and receive a copy, but there is no procedure to assemble the copy. Extend the data subject request runbook with an 'access' section that follows the stores table of erasure.md (GitHub, CLA Assistant, Google Workspace Admin export through Google Takeout, Cloudflare, mail provider) and returns a machine-readable file (JSON or CSV) by a secure link. For client sites, the DPA obliges assisting the controller within five working days. For anima, require an export endpoint in the design from day 0. Verify: proposed: the same runbook with a yearly dry run recorded as a work record; for anima, an automated test of the export …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aPersonCanObtainAccessAndACopyOfTheirData"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"a-product-collects-only-the-data-its-purpose-needs": {
		"title": "Every personal-data field collected by a site or product is declared in the register with its purpose; an undeclared field fails the check."
		"scf": [
			"PRI-09",
			"PRI-31.1",
			"TDA-06",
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
									"component": "product"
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
					"all": [
						{
							"component": "product"
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aProductCollectsOnlyTheDataItsPurposeNeeds"
					"todo":        "One mise task (privacy:fields-check) comparing the register of declared fields with the Atlas schema output (anima) and the site build host/field list (www/hosts.json check, client template). Test: Automated: the task fails on an undeclared field or host; manual: founder reviews the register at each release."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aProductCollectsOnlyTheDataItsPurposeNeeds"
					"todo":        "One mise task (privacy:fields-check) comparing the register of declared fields with the Atlas schema output (anima) and the site build host/field list (www/hosts.json check, client template). Test: Automated: the task fails on an undeclared field or host; manual: founder reviews the register at each release."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aProductCollectsOnlyTheDataItsPurposeNeeds"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"consent-is-provable-and-as-easy-to-withdraw-as-to-give": {
		"title": "No personal data is processed on consent unless the consent is provable and as easy to withdraw as to give"
		"scf": [
			"PRI-24",
			"PRI-24.3",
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
					"requirement": "consentIsProvableAndAsEasyToWithdrawAsToGive"
					"todo":        "Today no processing rests on consent (PRIVACY.md and the Art. 30 record name legitimate interest or contract only). Add one requirement that states the rule: no consent-based processing without a provable, withdrawable consent record. Add a test on the client-site template that fails if a non-essential cookie, tracker or embed is loaded before a consent banner choice, with equal-weight accept and reject buttons and a withdraw link in the footer. Prefer cookieless Cloudflare analytics so no consent is needed. For client WordPress sites, make the cookie plugin settings part of the per-client DPA checklist. Verify: proposed: Playwright check in the site template CI that loads each page with a clean profile and fails on any cookie or third-party request before consent; manual: founder reviews each new processing record for its legal basis, at each new …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "consentIsProvableAndAsEasyToWithdrawAsToGive"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"data-obtained-from-other-sources-is-declared-and-notified": {
		"title": "People whose data comes from another source are told within one month, and indirect collection is declared in the record"
		"scf": [
			"PRI-06",
			"PRI-21",
			"PRI-22",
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
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "dataObtainedFromOtherSourcesIsDeclaredAndNotified"
					"todo":        "No processing of data obtained from other sources is declared, and PRIVACY.md has no Art. 14 section. The one real case is GitHub account data and names of contributors read from GitHub, and CLA Assistant data from the GitHub sign-in. Add one sentence in PRIVACY.md naming the source, categories and the one-month time limit of Art. 14(3), and add a column 'source' to the Art. 30 record so any future indirect collection (for example a lead list or an enrichment tool) must be declared. Do not adopt scraped or purchased data sources at all: say so in the requirement. Verify: proposed: the privacy:check task fails when a record lacks a 'source' value; manual: review at each new …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "dataObtainedFromOtherSourcesIsDeclaredAndNotified"
					"todo":        "No processing of data obtained from other sources is declared, and PRIVACY.md has no Art. 14 section. The one real case is GitHub account data and names of contributors read from GitHub, and CLA Assistant data from the GitHub sign-in. Add one sentence in PRIVACY.md naming the source, categories and the one-month time limit of Art. 14(3), and add a column 'source' to the Art. 30 record so any future indirect collection (for example a lead list or an enrichment tool) must be declared. Do not adopt scraped or purchased data sources at all: say so in the requirement. Verify: proposed: the privacy:check task fails when a record lacks a 'source' value; manual: review at each new …"
				},
			]
		}
		"params": {}
	}
	"data-protection-by-design-and-default-is-a-gate-of-every-site-and-product": {
		"title": "Every site and product passes a data-protection-by-design and by-default gate before it ships."
		"scf": [
			"PRI-10"
		]
		"applies": {
			"all": [
				{
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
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
					"requirement": "dataProtectionByDesignAndDefaultIsAGateOfEverySiteAndProduct"
					"todo":        "CI check in the client-site template failing on third-party hosts or cookies, plus a design review checklist for each new processing. Test: CI check; checklist recorded per new processing."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "dataProtectionByDesignAndDefaultIsAGateOfEverySiteAndProduct"
					"todo":        "CI check in the client-site template failing on third-party hosts or cookies, plus a design review checklist for each new processing. Test: CI check; checklist recorded per new processing."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "dataProtectionByDesignAndDefaultIsAGateOfEverySiteAndProduct"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-collection-of-personal-data-links-a-complete-privacy-notice": {
		"title": "Every collection of personal data from a person is accompanied by a notice with all Art. 13 fields"
		"scf": [
			"PRI-06",
			"PRI-21",
			"PRI-22",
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
							"component": "product"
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
					"requirement": "everyCollectionOfPersonalDataLinksACompletePrivacyNotice"
					"todo":        "PRIVACY.md covers controller, purposes, legal basis, recipients, retention and rights for the CLA and the build cache, but it still says the cache processor, logs and retention are 'not yet confirmed' (incomplete Art. 13(1)(e),(f) and 13(2)(a)). Close those gaps (Cloudflare DPA and EU log retention) before the cache is the default. Add a requirement that every public page that collects data (www forms, status, contact) links a notice, and a test that the notice lists all Art. 13 fields. For client sites, the notice template is delivered with the site, since the client is controller. Founder confirmation in chat before merge applies (legal-text requirement). Verify: proposed: mise task that checks PRIVACY.md headings against an Art. 13 field list and that every www page with a form links the notice; manual: review when a processing record is …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyCollectionOfPersonalDataLinksACompletePrivacyNotice"
					"todo":        "PRIVACY.md covers controller, purposes, legal basis, recipients, retention and rights for the CLA and the build cache, but it still says the cache processor, logs and retention are 'not yet confirmed' (incomplete Art. 13(1)(e),(f) and 13(2)(a)). Close those gaps (Cloudflare DPA and EU log retention) before the cache is the default. Add a requirement that every public page that collects data (www forms, status, contact) links a notice, and a test that the notice lists all Art. 13 fields. For client sites, the notice template is delivered with the site, since the client is controller. Founder confirmation in chat before merge applies (legal-text requirement). Verify: proposed: mise task that checks PRIVACY.md headings against an Art. 13 field list and that every www page with a form links the notice; manual: review when a processing record is …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyCollectionOfPersonalDataLinksACompletePrivacyNotice"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-processing-has-a-recorded-purpose": {
		"title": "Every processing has one stated purpose in the Art. 30 record, equal to the notice wording; a change of purpose needs a recorded decision."
		"scf": [
			"PRI-31.1"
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
					"requirement": "everyProcessingHasARecordedPurpose"
					"todo":        "Pytest in architecture/tests over the Art. 30 record (purpose present, equal to notice). Test: Pytest; quarterly purpose review with the register review."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyProcessingHasARecordedPurpose"
					"todo":        "Pytest in architecture/tests over the Art. 30 record (purpose present, equal to notice). Test: Pytest; quarterly purpose review with the register review."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyProcessingHasARecordedPurpose"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-processing-is-described-in-a-complete-privacy-notice": {
		"title": "Each processing is described in a notice stating role, purpose, legal basis and contact."
		"scf": [
			"PRI-02"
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
					"requirement": "everyProcessingIsDescribedInACompletePrivacyNotice"
					"todo":        "Shared notice-completeness test generalising www/tests/privacy.test.mjs, run on every commit; wording follows legal-text-is-merged-only-after-the-founder-reads-it. Test: Automated notice-completeness test; manual: founder confirms the notice summary in chat."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyProcessingIsDescribedInACompletePrivacyNotice"
					"todo":        "Shared notice-completeness test generalising www/tests/privacy.test.mjs, run on every commit; wording follows legal-text-is-merged-only-after-the-founder-reads-it. Test: Automated notice-completeness test; manual: founder confirms the notice summary in chat."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyProcessingIsDescribedInACompletePrivacyNotice"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-processing-record-declares-its-special-category-status": {
		"title": "Every processing record declares its Art. 9 condition or that no special category is processed"
		"scf": [
			"PRI-02",
			"PRI-12",
			"PRI-24",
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
							"component": "product"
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
					"requirement": "everyProcessingRecordDeclaresItsSpecialCategoryStatus"
					"todo":        "The Art. 30 record states that no special category is processed, which is a statement and not a control. Add a requirement that every new processing record declares its Art. 9 condition or the statement 'none', and a schema check on the record file (records-of-processing.md converted to a structured table or TOML) that fails when the field is empty. For client sites, put a DPA clause that the client does not collect special-category data through forms we build (contact forms with a free-text health field are the typical case). For anima, the data model review must classify fields before the first release. Verify: proposed: mise task privacy:check that parses the record and fails on a missing Art. 9 field; manual: review of form fields on each new client site at …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyProcessingRecordDeclaresItsSpecialCategoryStatus"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-processor-relationship-has-a-signed-data-processing-agreement": {
		"title": "Every client relationship (we as processor) and every vendor (our sub-processors) has a signed Art. 28 agreement referenced in the record."
		"scf": [
			"PRI-14"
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
					"requirement": "everyProcessorRelationshipHasASignedDataProcessingAgreement"
					"todo":        "mise task privacy:dpa-check failing when a processor or client folder lacks a DPA reference. Test: Task in CI; founder confirms vendor DPAs yearly."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyProcessorRelationshipHasASignedDataProcessingAgreement"
					"todo":        "mise task privacy:dpa-check failing when a processor or client folder lacks a DPA reference. Test: Task in CI; founder confirms vendor DPAs yearly."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyProcessorRelationshipHasASignedDataProcessingAgreement"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"new-processing-of-personal-data-is-screened-for-high-risk-before-it-starts": {
		"title": "Every new processing is screened for high risk and a DPIA is done where required, before it starts."
		"scf": [
			"PRI-03.2",
			"RSK-19",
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
							"component": "product"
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
					"requirement": "newProcessingOfPersonalDataIsScreenedForHighRiskBeforeItStarts"
					"todo":        "mise task privacy:dpia-screening-check on records that add a personal-data store. Test: Task fails when a new store has no screening; DPIA reviewed when processing changes."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "newProcessingOfPersonalDataIsScreenedForHighRiskBeforeItStarts"
					"todo":        "mise task privacy:dpia-screening-check on records that add a personal-data store. Test: Task fails when a new store has no screening; DPIA reviewed when processing changes."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "newProcessingOfPersonalDataIsScreenedForHighRiskBeforeItStarts"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"personal-data-is-exportable-in-a-machine-readable-format": {
		"title": "A person can receive their data in a structured, commonly used, machine-readable format."
		"scf": [
			"PRI-41",
			"PRI-41.1",
		]
		"applies": {
			"all": [
				{
					"any": [
						{
							"component": "client-site"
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
					"planned":     "periodic"
					"requirement": "personalDataIsExportableInAMachineReadableFormat"
					"todo":        "Export procedure in the request runbook producing JSON or CSV; reuse the export of a-clients-data-can-leave-at-the-end for client datasets. Test: Manual yearly check: export one sample record and one client dataset and open it without special software."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "personalDataIsExportableInAMachineReadableFormat"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"personal-data-is-masked-outside-production": {
		"title": "Personal data never appears unmasked in logs, tests or non-production copies."
		"scf": [
			"DCH-23",
			"PRI-05.3",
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
					"component": "product"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "personalDataIsMaskedOutsideProduction"
			"todo":        "Grep-based fitness function over fixtures (e-mail and IP patterns) plus a Worker unit test on log output. Test: Both run in CI and fail on a personal field or pattern."
		}
		"params": {}
	}
	"personal-data-stores-are-protected-and-restorable": {
		"title": "Every personal-data store has access control, encryption and a tested restore, tied to a risk entry in architecture/risks/."
		"scf": [
			"PRI-10"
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
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "personalDataStoresAreProtectedAndRestorable"
					"todo":        "Composes existing requirements (stored-data-is-encrypted-at-rest, each-night-the-last-backup-is-restored-into-a-throwaway-database) with a risk-register link per store; gitleaks and CodeQL in CI. Test: Nightly restore test, a check that each store has a risk entry; yearly risk review (ISO/IEC 27005, 3x3)."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "personalDataStoresAreProtectedAndRestorable"
					"todo":        "Composes existing requirements (stored-data-is-encrypted-at-rest, each-night-the-last-backup-is-restored-into-a-throwaway-database) with a risk-register link per store; gitleaks and CodeQL in CI. Test: Nightly restore test, a check that each store has a risk entry; yearly risk review (ISO/IEC 27005, 3x3)."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "personalDataStoresAreProtectedAndRestorable"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"recipients-are-told-of-a-rectification-erasure-or-restriction": {
		"title": "Every recipient or processor of the data is told of a rectification, erasure or restriction."
		"scf": [
			"PRI-37.1"
		]
		"applies": {
			"all": [
				{
					"any": [
						{
							"component": "client-site"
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
					"requirement": "recipientsAreToldOfARectificationErasureOrRestriction"
					"todo":        "Request runbook step listing every processor row of records-of-processing.md, checked by a test. Test: Pytest: every processor row of the record is named in the runbook; manual: each logged request lists recipients notified."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "recipientsAreToldOfARectificationErasureOrRestriction"
					"todo":        "Request runbook step listing every processor row of records-of-processing.md, checked by a test. Test: Pytest: every processor row of the record is named in the runbook; manual: each logged request lists recipients notified."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "recipientsAreToldOfARectificationErasureOrRestriction"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"the-need-for-a-data-protection-officer-is-assessed-and-recorded-every-year": {
		"title": "The need for a data protection officer is assessed and recorded, and re-assessed yearly and at anima launch."
		"scf": [
			"PRI-03.2"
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
							"component": "product"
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
					"requirement": "theNeedForADataProtectionOfficerIsAssessedAndRecordedEveryYear"
					"todo":        "Assessment record plus a mise check that it exists and is younger than 12 months, wired to the weekly readiness report. Test: Mise check on record age; founder re-assesses yearly."
				},
				{
					"kind":        "attestation"
					"attestation": "no-data-protection-officer-is-needed-this-year"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "theNeedForADataProtectionOfficerIsAssessedAndRecordedEveryYear"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
}
