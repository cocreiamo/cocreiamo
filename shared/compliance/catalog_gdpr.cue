// The catalog GDPR (Regulation (EU) 2016/679): obligations of the organization as controller: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"gdpr": {
		"name":    "GDPR (Regulation (EU) 2016/679): obligations of the organization as controller"
		"version": "Regulation (EU) 2016/679"
		"read":    "2026-12-09"
		"items": {
			"GDPR-5-1a": {
				"title":   "Personal data is processed lawfully, fairly and transparently"
				"level":   "art-5-principles"
				"control": "every-processing-is-described-in-a-complete-privacy-notice"
			}
			"GDPR-5-1b": {
				"title":   "Personal data is collected for stated purposes and not reused incompatibly"
				"level":   "art-5-principles"
				"control": "every-processing-has-a-recorded-purpose"
			}
			"GDPR-5-1c": {
				"title":   "Only the personal data needed for the purpose is processed"
				"level":   "art-5-principles"
				"control": "a-product-collects-only-the-data-its-purpose-needs"
				"narrows": {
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
			}
			"GDPR-5-1d": {
				"title":   "Personal data is accurate and inaccurate data is erased or corrected without delay"
				"level":   "art-5-principles"
				"control": "a-data-subject-request-is-answered-within-one-month"
				"narrows": {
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
			}
			"GDPR-5-1e": {
				"title":   "Personal data is kept in identifiable form no longer than needed"
				"level":   "art-5-principles"
				"control": "a-clients-data-is-kept-for-a-declared-period"
			}
			"GDPR-5-1f": {
				"title":   "Personal data is protected against unauthorised processing, loss and damage"
				"level":   "art-5-principles"
				"control": "personal-data-stores-are-protected-and-restorable"
			}
			"GDPR-5-2": {
				"title":   "The organization can demonstrate compliance with these principles"
				"level":   "art-5-principles"
				"control": "every-legal-and-contractual-duty-maps-to-one-requirement-with-a-test"
				"narrows": {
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
			}
			"GDPR-6": {
				"title":   "A legal basis is identified and recorded for each processing"
				"level":   "lawfulness"
				"control": "every-processing-of-personal-data-has-a-record-a-basis-and-a-dpa"
				"narrows": {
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
			}
			"GDPR-7": {
				"title":   "Where consent is the basis, it is freely given, provable and as easy to withdraw as to give"
				"level":   "lawfulness"
				"control": "consent-is-provable-and-as-easy-to-withdraw-as-to-give"
			}
			"GDPR-9": {
				"title":   "Special categories of data are processed only under a listed condition, or not at all"
				"level":   "lawfulness"
				"control": "every-processing-record-declares-its-special-category-status"
			}
			"GDPR-12": {
				"title":   "Requests of data subjects are answered in clear language within one month"
				"level":   "data-subject-rights"
				"control": "a-data-subject-request-is-answered-within-one-month"
				"narrows": {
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
			}
			"GDPR-13": {
				"title":   "People are told what the controller does with data collected from them"
				"level":   "data-subject-rights"
				"control": "every-collection-of-personal-data-links-a-complete-privacy-notice"
			}
			"GDPR-14": {
				"title":   "People are told what the controller does with data obtained from other sources"
				"level":   "data-subject-rights"
				"control": "data-obtained-from-other-sources-is-declared-and-notified"
			}
			"GDPR-15": {
				"title":   "A person can obtain access to their data and a copy"
				"level":   "data-subject-rights"
				"control": "a-person-can-obtain-access-and-a-copy-of-their-data"
			}
			"GDPR-16": {
				"title":   "A person can have inaccurate data rectified"
				"level":   "data-subject-rights"
				"control": "a-person-can-have-inaccurate-data-rectified"
			}
			"GDPR-17": {
				"title":   "A person can have their data erased where the law gives the right"
				"level":   "data-subject-rights"
				"control": "a-clients-data-is-erased-when-asked"
				"narrows": {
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
			}
			"GDPR-18": {
				"title":   "A person can have processing restricted where the law gives the right"
				"level":   "data-subject-rights"
				"control": "a-data-subject-request-is-answered-within-one-month"
				"narrows": {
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
			}
			"GDPR-19": {
				"title":   "Recipients are told of a rectification, erasure or restriction"
				"level":   "data-subject-rights"
				"control": "recipients-are-told-of-a-rectification-erasure-or-restriction"
			}
			"GDPR-20": {
				"title":   "A person can receive their data in a portable format"
				"level":   "data-subject-rights"
				"control": "personal-data-is-exportable-in-a-machine-readable-format"
			}
			"GDPR-21": {
				"title":   "A person can object to processing and the objection is honoured"
				"level":   "data-subject-rights"
				"control": "a-data-subject-request-is-answered-within-one-month"
				"narrows": {
					"all": [
						{
							"component": "public-monorepo"
						},
						{
							"fact": "processes-personal-data"
						},
					]
				}
			}
			"GDPR-22": {
				"title":   "No decision with legal effect rests solely on automated processing without safeguards"
				"level":   "data-subject-rights"
				"control": "every-processing-of-personal-data-has-a-record-a-basis-and-a-dpa"
				"narrows": {
					"all": [
						{
							"any": [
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
			}
			"GDPR-24": {
				"title":   "Technical and organisational measures, with policies, are in place and reviewed"
				"level":   "controller"
				"control": "every-security-policy-names-the-requirements-and-tests-that-enforce-it"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "processes-personal-data"
						},
					]
				}
			}
			"GDPR-25": {
				"title":   "Data protection is built into design and into the defaults"
				"level":   "controller"
				"control": "data-protection-by-design-and-default-is-a-gate-of-every-site-and-product"
			}
			"GDPR-26": {
				"title":   "Where the organization decides purposes jointly with another party, the split of duties is agreed"
				"level":   "controller"
				"control": "every-processing-of-personal-data-has-a-record-a-basis-and-a-dpa"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "processes-personal-data"
						},
					]
				}
			}
			"GDPR-28": {
				"title":   "Every processor is bound by a contract that meets Article 28"
				"level":   "controller"
				"control": "every-processor-relationship-has-a-signed-data-processing-agreement"
			}
			"GDPR-30": {
				"title":   "A written record of processing activities is kept, or its exemption is checked and recorded"
				"level":   "controller"
				"control": "a-current-record-of-processing-exists-for-every-activity-and-client"
			}
			"GDPR-31": {
				"title":   "The organization cooperates with the supervisory authority on request"
				"level":   "controller"
				"control": "the-supervisory-authority-can-reach-a-named-contact-and-get-the-records"
			}
			"GDPR-32": {
				"title":   "Security fits the risk: encryption, resilience, restore, and regular testing"
				"level":   "security"
				"control": "security-of-processing-measures-are-listed-and-each-has-a-test"
			}
			"GDPR-33-1": {
				"title":   "A personal data breach is notified to the authority within 72 hours where required"
				"level":   "breach"
				"control": "a-written-procedure-notifies-authorities-and-clients-within-the-legal-clocks"
				"narrows": {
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
			}
			"GDPR-33-5": {
				"title":   "Every breach, with facts, effects and action, is documented"
				"level":   "breach"
				"control": "every-incident-record-carries-classification-significance-and-report-clocks"
				"narrows": {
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
			}
			"GDPR-34": {
				"title":   "People are told without delay of a breach that is likely to put them at high risk"
				"level":   "breach"
				"control": "clients-and-affected-people-are-told-without-undue-delay-of-an-incident-or-threat"
				"narrows": {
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
			}
			"GDPR-35": {
				"title":   "A data protection impact assessment is done where processing is likely to be high risk"
				"level":   "controller"
				"control": "new-processing-of-personal-data-is-screened-for-high-risk-before-it-starts"
			}
			"GDPR-36": {
				"title":   "The authority is consulted before processing whose high risk remains"
				"level":   "controller"
				"control": "high-risk-processing-needs-a-dpia-and-an-authority-consultation-before-it-starts"
			}
			"GDPR-37": {
				"title":   "Whether a data protection officer must be designated is assessed and recorded"
				"level":   "controller"
				"control": "the-need-for-a-data-protection-officer-is-assessed-and-recorded-every-year"
			}
			"GDPR-44": {
				"title":   "Every transfer of personal data outside the EEA has a legal basis (adequacy or safeguards)"
				"level":   "transfers"
				"control": "every-transfer-of-personal-data-outside-the-eea-has-a-recorded-legal-basis"
			}
		}
	}
}
