// The catalog NIS2 Directive ((EU) 2022/2555): measures of Article 21, governance of Article 20, reporting of Article 23: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"nis2": {
		"name":    "NIS2 Directive ((EU) 2022/2555): measures of Article 21, governance of Article 20, reporting of Article 23"
		"version": "Directive (EU) 2022/2555"
		"read":    "2026-12-09"
		"items": {
			"NIS2-2": {
				"title":   "Whether the organization is an essential or important entity (Articles 2 and 3) is decided and recorded"
				"level":   "scope"
				"control": "the-scope-decisions-of-the-regulations-are-recorded-and-reviewed-yearly"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "is-essential-or-important-entity"
						},
					]
				}
			}
			"NIS2-20-1": {
				"title":   "Management approves the cybersecurity risk-management measures and oversees them"
				"level":   "governance"
				"control": "the-founder-approves-the-security-policies-and-risks-each-year"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "is-essential-or-important-entity"
						},
					]
				}
			}
			"NIS2-20-2": {
				"title":   "Management members follow cybersecurity training and staff are offered it regularly"
				"level":   "governance"
				"control": "the-founder-gets-security-training-every-three-months"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "is-essential-or-important-entity"
						},
					]
				}
			}
			"NIS2-21-1": {
				"title":   "Measures are appropriate and proportionate to the risks, and based on the current state of the art"
				"level":   "article-21-measures"
				"control": "every-security-requirement-names-the-risk-it-treats"
			}
			"NIS2-21-2a": {
				"title":   "Policies on risk analysis and information system security"
				"level":   "article-21-measures"
				"control": "every-security-policy-names-the-requirements-and-tests-that-enforce-it"
				"narrows": {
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
							"fact": "is-essential-or-important-entity"
						},
					]
				}
			}
			"NIS2-21-2b": {
				"title":   "Incident handling"
				"level":   "article-21-measures"
				"control": "a-security-incident-is-notified-within-24-and-72-hours"
			}
			"NIS2-21-2c": {
				"title":   "Business continuity: backup management, disaster recovery and crisis management"
				"level":   "article-21-measures"
				"control": "every-datastore-has-an-encrypted-backup-and-a-tested-restore-within-24-hours"
			}
			"NIS2-21-2d": {
				"title":   "Supply chain security, including relations with direct suppliers and service providers"
				"level":   "article-21-measures"
				"control": "every-provider-in-use-is-registered-and-reviewed-each-year"
			}
			"NIS2-21-2e": {
				"title":   "Security in acquiring, developing and maintaining systems, including vulnerability handling and disclosure"
				"level":   "article-21-measures"
				"control": "vulnerabilities-are-handled-and-disclosed-by-a-written-procedure"
			}
			"NIS2-21-2f": {
				"title":   "Policies and procedures to assess whether the measures work"
				"level":   "article-21-measures"
				"control": "the-effectiveness-of-the-measures-is-measured-weekly"
			}
			"NIS2-21-2g": {
				"title":   "Basic cyber hygiene and cybersecurity training"
				"level":   "article-21-measures"
				"control": "cybersecurity-training-is-completed-and-recorded-every-year"
			}
			"NIS2-21-2h": {
				"title":   "Policies and procedures on cryptography and, where appropriate, encryption"
				"level":   "article-21-measures"
				"control": "cryptography-is-used-by-a-written-rule-with-a-test"
			}
			"NIS2-21-2i": {
				"title":   "Human resources security, access control policies and asset management"
				"level":   "article-21-measures"
				"control": "every-asset-is-inventoried-and-every-access-is-reviewed"
			}
			"NIS2-21-2j": {
				"title":   "Multi-factor or continuous authentication, secured voice, video and text, and secured emergency communication, where appropriate"
				"level":   "article-21-measures"
				"control": "every-sign-in-to-an-organization-system-needs-multi-factor-authentication"
			}
			"NIS2-21-3": {
				"title":   "Supplier choice weighs each supplier's vulnerabilities and the quality of its practices"
				"level":   "article-21-measures"
				"control": "a-supplier-is-used-only-with-a-register-line-and-security-assessment"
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
							"fact": "is-essential-or-important-entity"
						},
					]
				}
			}
			"NIS2-21-4": {
				"title":   "Non-compliance with a measure is corrected without undue delay"
				"level":   "article-21-measures"
				"control": "due-dates-become-work-items"
			}
			"NIS2-23-1": {
				"title":   "A significant incident is notified to the CSIRT or competent authority without undue delay"
				"level":   "article-23-reporting"
				"control": "a-written-procedure-notifies-authorities-and-clients-within-the-legal-clocks"
				"narrows": {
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
							"fact": "is-essential-or-important-entity"
						},
					]
				}
			}
			"NIS2-23-1r": {
				"title":   "Recipients of the services are told without undue delay of a significant incident that may affect them"
				"level":   "article-23-reporting"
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
							]
						},
						{
							"fact": "is-essential-or-important-entity"
						},
					]
				}
			}
			"NIS2-23-2": {
				"title":   "Recipients potentially affected by a significant cyber threat are told what they can do"
				"level":   "article-23-reporting"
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
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "is-essential-or-important-entity"
						},
					]
				}
			}
			"NIS2-23-3": {
				"title":   "A rule decides when an incident is significant: severe disruption or loss, or considerable damage to others"
				"level":   "article-23-reporting"
				"control": "every-incident-record-carries-classification-significance-and-report-clocks"
				"narrows": {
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
							"fact": "is-essential-or-important-entity"
						},
					]
				}
			}
			"NIS2-23-4a": {
				"title":   "An early warning is sent within 24 hours of becoming aware of a significant incident"
				"level":   "article-23-reporting"
				"control": "a-written-procedure-notifies-authorities-and-clients-within-the-legal-clocks"
				"narrows": {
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
							"fact": "is-essential-or-important-entity"
						},
					]
				}
			}
			"NIS2-23-4b": {
				"title":   "An incident notification with first assessment follows within 72 hours"
				"level":   "article-23-reporting"
				"control": "a-written-procedure-notifies-authorities-and-clients-within-the-legal-clocks"
				"narrows": {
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
							"fact": "is-essential-or-important-entity"
						},
					]
				}
			}
			"NIS2-23-4c": {
				"title":   "An intermediate report is given on request"
				"level":   "article-23-reporting"
				"control": "a-written-procedure-notifies-authorities-and-clients-within-the-legal-clocks"
				"narrows": {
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
							"fact": "is-essential-or-important-entity"
						},
					]
				}
			}
			"NIS2-23-4d": {
				"title":   "A final report follows not later than one month after the notification"
				"level":   "article-23-reporting"
				"control": "every-incident-record-carries-classification-significance-and-report-clocks"
				"narrows": {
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
							"fact": "is-essential-or-important-entity"
						},
					]
				}
			}
			"NIS2-23-4e": {
				"title":   "For an incident still ongoing, a progress report is sent and a final report within one month of handling"
				"level":   "article-23-reporting"
				"control": "every-incident-record-carries-classification-significance-and-report-clocks"
				"narrows": {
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
							"fact": "is-essential-or-important-entity"
						},
					]
				}
			}
		}
	}
}
