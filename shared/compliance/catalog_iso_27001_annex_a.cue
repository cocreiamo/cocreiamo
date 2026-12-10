// The catalog ISO/IEC 27001:2022 Annex A (numbers and titles only): its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"iso-27001-annex-a": {
		"name":    "ISO/IEC 27001:2022 Annex A (numbers and titles only)"
		"version": "edition 2022"
		"read":    "2026-12-09"
		"items": {
			"A.5.1": {
				"title":   "Policies for information security"
				"level":   "organizational"
				"control": "every-security-policy-names-the-requirements-and-tests-that-enforce-it"
				"narrows": {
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
			}
			"A.5.2": {
				"title":   "Information security roles and responsibilities"
				"level":   "organizational"
				"control": "every-path-that-governs-the-platform-has-a-founder-owner"
			}
			"A.5.3": {
				"title":   "Segregation of duties"
				"level":   "organizational"
				"control": "only-the-reviewer-writes-the-verdict-and-the-findings-review"
			}
			"A.5.4": {
				"title":   "Management responsibilities"
				"level":   "organizational"
				"control": "the-founder-approves-the-security-policies-and-risks-each-year"
				"narrows": {
					"component": "organization"
				}
			}
			"A.5.5": {
				"title":   "Contact with authorities"
				"level":   "organizational"
				"control": "the-authorities-to-notify-are-named-with-the-procedure-for-each"
			}
			"A.5.6": {
				"title":   "Contact with special interest groups"
				"level":   "organizational"
				"control": "the-organization-follows-a-named-list-of-security-advisories"
			}
			"A.5.7": {
				"title":   "Threat intelligence"
				"level":   "organizational"
				"control": "a-known-exploited-vulnerability-in-our-inventory-opens-a-work-record"
			}
			"A.5.8": {
				"title":   "Information security in project management"
				"level":   "organizational"
				"control": "lot-templates-carry-required-fields"
			}
			"A.5.9": {
				"title":   "Inventory of information and other associated assets"
				"level":   "organizational"
				"control": "every-asset-and-data-set-is-inventoried-and-classified-with-handling-rules"
				"narrows": {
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
			}
			"A.5.10": {
				"title":   "Acceptable use of information and other associated assets"
				"level":   "organizational"
				"control": "every-security-policy-is-short-and-enforced-by-named-requirements"
			}
			"A.5.11": {
				"title":   "Return of assets"
				"level":   "organizational"
				"control": "access-and-assets-are-removed-within-a-day-when-a-person-or-client-leaves"
				"narrows": {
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
					]
				}
			}
			"A.5.12": {
				"title":   "Classification of information"
				"level":   "organizational"
				"control": "every-asset-and-data-set-is-inventoried-and-classified-with-handling-rules"
				"narrows": {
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
			}
			"A.5.13": {
				"title":   "Labelling of information"
				"level":   "organizational"
				"control": "every-asset-and-data-set-is-inventoried-and-classified-with-handling-rules"
				"narrows": {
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
			}
			"A.5.14": {
				"title":   "Information transfer"
				"level":   "organizational"
				"control": "information-moves-only-over-named-encrypted-channels"
			}
			"A.5.15": {
				"title":   "Access control"
				"level":   "organizational"
				"control": "access-is-granted-by-declared-role-with-least-privilege-and-reviewed-against-live-state"
			}
			"A.5.16": {
				"title":   "Identity management"
				"level":   "organizational"
				"control": "every-identity-is-registered-with-an-owner-and-issued-through-one-provider"
			}
			"A.5.17": {
				"title":   "Authentication information"
				"level":   "organizational"
				"control": "every-credential-is-unique-strong-and-rotated-on-a-date"
				"narrows": {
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
			}
			"A.5.18": {
				"title":   "Access rights"
				"level":   "organizational"
				"control": "access-rights-are-declared-in-code-and-reviewed-quarterly"
			}
			"A.5.19": {
				"title":   "Information security in supplier relationships"
				"level":   "organizational"
				"control": "a-supplier-is-used-only-with-a-register-line-and-security-assessment"
				"narrows": {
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
			}
			"A.5.20": {
				"title":   "Addressing information security within supplier agreements"
				"level":   "organizational"
				"control": "every-personal-data-supplier-has-a-recorded-dpa"
			}
			"A.5.21": {
				"title":   "Managing information security in the ICT supply chain"
				"level":   "organizational"
				"control": "build-produces-a-bill-of-materials-of-its-components"
			}
			"A.5.22": {
				"title":   "Monitoring, review and change management of supplier services"
				"level":   "organizational"
				"control": "every-supplier-is-reviewed-yearly"
			}
			"A.5.23": {
				"title":   "Information security for use of cloud services"
				"level":   "organizational"
				"control": "cloud-resources-follow-the-eu-baseline-checked-in-code"
			}
			"A.5.24": {
				"title":   "Information security incident management planning and preparation"
				"level":   "organizational"
				"control": "a-written-procedure-notifies-authorities-and-clients-within-the-legal-clocks"
				"narrows": {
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
			}
			"A.5.25": {
				"title":   "Assessment and decision on information security events"
				"level":   "organizational"
				"control": "every-incident-record-carries-classification-significance-and-report-clocks"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"A.5.26": {
				"title":   "Response to information security incidents"
				"level":   "organizational"
				"control": "a-written-procedure-notifies-authorities-and-clients-within-the-legal-clocks"
				"narrows": {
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
			}
			"A.5.27": {
				"title":   "Learning from information security incidents"
				"level":   "organizational"
				"control": "every-closed-incident-has-a-postmortem-a-learning-or-a-reason"
			}
			"A.5.28": {
				"title":   "Collection of evidence"
				"level":   "organizational"
				"control": "incident-evidence-is-preserved-hashed-and-encrypted-before-containment"
			}
			"A.5.29": {
				"title":   "Information security during disruption"
				"level":   "organizational"
				"control": "security-controls-stay-in-force-during-a-disruption"
			}
			"A.5.30": {
				"title":   "ICT readiness for business continuity"
				"level":   "organizational"
				"control": "each-night-the-last-backup-is-restored-into-a-throwaway-database"
				"narrows": {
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
			}
			"A.5.31": {
				"title":   "Legal, statutory, regulatory and contractual requirements"
				"level":   "organizational"
				"control": "every-legal-and-contractual-duty-maps-to-one-requirement-with-a-test"
				"narrows": {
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
			}
			"A.5.32": {
				"title":   "Intellectual property rights"
				"level":   "organizational"
				"control": "every-file-licensed"
			}
			"A.5.33": {
				"title":   "Protection of records"
				"level":   "organizational"
				"control": "every-kept-record-and-data-class-has-a-retention-and-a-protected-copy"
				"narrows": {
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
			}
			"A.5.34": {
				"title":   "Privacy and protection of PII"
				"level":   "organizational"
				"control": "every-processing-of-personal-data-has-a-record-a-basis-and-a-dpa"
				"narrows": {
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
			}
			"A.5.35": {
				"title":   "Independent review of information security"
				"level":   "organizational"
				"control": "the-security-system-is-reviewed-by-an-independent-party-each-year"
			}
			"A.5.36": {
				"title":   "Compliance with policies, rules and standards for information security"
				"level":   "organizational"
				"control": "every-security-policy-is-short-and-enforced-by-named-requirements"
				"narrows": {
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
			}
			"A.5.37": {
				"title":   "Documented operating procedures"
				"level":   "organizational"
				"control": "every-operated-component-has-a-tested-runbook"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"A.6.1": {
				"title":   "Screening"
				"level":   "people"
				"control": "nobody-gets-access-without-a-recorded-screening-signed-terms-and-confidentiality"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "has-staff"
						},
					]
				}
			}
			"A.6.2": {
				"title":   "Terms and conditions of employment"
				"level":   "people"
				"control": "nobody-gets-access-without-a-recorded-screening-signed-terms-and-confidentiality"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "has-staff"
						},
					]
				}
			}
			"A.6.3": {
				"title":   "Information security awareness, education and training"
				"level":   "people"
				"control": "everyone-with-access-completes-a-security-awareness-refresh-each-year"
			}
			"A.6.4": {
				"title":   "Disciplinary process"
				"level":   "people"
				"control": "nobody-gets-access-without-a-recorded-screening-signed-terms-and-confidentiality"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "has-staff"
						},
					]
				}
			}
			"A.6.5": {
				"title":   "Responsibilities after termination or change of employment"
				"level":   "people"
				"control": "access-and-assets-are-removed-within-a-day-when-a-person-or-client-leaves"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "organization"
								},
								{
									"component": "private-monorepo"
								},
							]
						},
						{
							"fact": "has-staff"
						},
					]
				}
			}
			"A.6.6": {
				"title":   "Confidentiality or non-disclosure agreements"
				"level":   "people"
				"control": "nobody-gets-access-without-a-recorded-screening-signed-terms-and-confidentiality"
				"narrows": {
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
					]
				}
			}
			"A.6.7": {
				"title":   "Remote working"
				"level":   "people"
				"control": "every-device-used-for-work-is-encrypted-locked-updated-and-wiped-on-disposal"
				"narrows": {
					"component": "organization"
				}
			}
			"A.6.8": {
				"title":   "Information security event reporting"
				"level":   "people"
				"control": "a-reportable-vulnerability-or-incident-is-notified-within-its-legal-clock"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"A.7.1": {
				"title":   "Physical security perimeters"
				"level":   "physical"
				"control": "physical-security-is-inherited-from-certified-providers-or-excluded-with-a-reason"
			}
			"A.7.2": {
				"title":   "Physical entry"
				"level":   "physical"
				"control": "physical-security-is-inherited-from-certified-providers-or-excluded-with-a-reason"
			}
			"A.7.3": {
				"title":   "Securing offices, rooms and facilities"
				"level":   "physical"
				"control": "physical-security-is-inherited-from-certified-providers-or-excluded-with-a-reason"
			}
			"A.7.4": {
				"title":   "Physical security monitoring"
				"level":   "physical"
				"control": "physical-security-is-inherited-from-certified-providers-or-excluded-with-a-reason"
			}
			"A.7.5": {
				"title":   "Protecting against physical and environmental threats"
				"level":   "physical"
				"control": "each-night-the-last-backup-is-restored-into-a-throwaway-database"
				"narrows": {
					"component": "organization"
				}
			}
			"A.7.6": {
				"title":   "Working in secure areas"
				"level":   "physical"
				"control": "physical-security-is-inherited-from-certified-providers-or-excluded-with-a-reason"
			}
			"A.7.7": {
				"title":   "Clear desk and clear screen"
				"level":   "physical"
				"control": "every-device-used-for-work-is-encrypted-locked-updated-and-wiped-on-disposal"
				"narrows": {
					"component": "organization"
				}
			}
			"A.7.8": {
				"title":   "Equipment siting and protection"
				"level":   "physical"
				"control": "physical-security-is-inherited-from-certified-providers-or-excluded-with-a-reason"
			}
			"A.7.9": {
				"title":   "Security of assets off-premises"
				"level":   "physical"
				"control": "every-device-used-for-work-is-encrypted-locked-updated-and-wiped-on-disposal"
				"narrows": {
					"component": "organization"
				}
			}
			"A.7.10": {
				"title":   "Storage media"
				"level":   "physical"
				"control": "every-device-used-for-work-is-encrypted-locked-updated-and-wiped-on-disposal"
				"narrows": {
					"component": "organization"
				}
			}
			"A.7.11": {
				"title":   "Supporting utilities"
				"level":   "physical"
				"control": "physical-security-is-inherited-from-certified-providers-or-excluded-with-a-reason"
			}
			"A.7.12": {
				"title":   "Cabling security"
				"level":   "physical"
				"control": "physical-security-is-inherited-from-certified-providers-or-excluded-with-a-reason"
			}
			"A.7.13": {
				"title":   "Equipment maintenance"
				"level":   "physical"
				"control": "every-device-used-for-work-is-encrypted-locked-updated-and-wiped-on-disposal"
				"narrows": {
					"component": "organization"
				}
			}
			"A.7.14": {
				"title":   "Secure disposal or re-use of equipment"
				"level":   "physical"
				"control": "every-device-used-for-work-is-encrypted-locked-updated-and-wiped-on-disposal"
				"narrows": {
					"component": "organization"
				}
			}
			"A.8.1": {
				"title":   "User endpoint devices"
				"level":   "technological"
				"control": "every-device-used-for-work-is-encrypted-locked-updated-and-wiped-on-disposal"
				"narrows": {
					"component": "organization"
				}
			}
			"A.8.2": {
				"title":   "Privileged access rights"
				"level":   "technological"
				"control": "access-is-granted-by-declared-role-with-least-privilege-and-reviewed-against-live-state"
				"narrows": {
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
			}
			"A.8.3": {
				"title":   "Information access restriction"
				"level":   "technological"
				"control": "access-is-granted-by-declared-role-with-least-privilege-and-reviewed-against-live-state"
			}
			"A.8.4": {
				"title":   "Access to source code"
				"level":   "technological"
				"control": "access-is-granted-by-declared-role-with-least-privilege-and-reviewed-against-live-state"
				"narrows": {
					"any": [
						{
							"component": "private-monorepo"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"A.8.5": {
				"title":   "Secure authentication"
				"level":   "technological"
				"control": "every-administrator-signs-in-with-a-passkey-through-the-single-identity-provider-and-every"
				"narrows": {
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
			}
			"A.8.6": {
				"title":   "Capacity management"
				"level":   "technological"
				"control": "production-capacity-stays-below-its-declared-limits"
			}
			"A.8.7": {
				"title":   "Protection against malware"
				"level":   "technological"
				"control": "malicious-code-is-detected-in-dependencies-uploads-and-devices"
			}
			"A.8.8": {
				"title":   "Management of technical vulnerabilities"
				"level":   "technological"
				"control": "the-vulnerability-scan-fails-on-a-finding"
			}
			"A.8.9": {
				"title":   "Configuration management"
				"level":   "technological"
				"control": "generated-files-equal-the-generators-output"
			}
			"A.8.10": {
				"title":   "Information deletion"
				"level":   "technological"
				"control": "every-data-class-has-a-declared-retention-period-enforced-by-expiry"
			}
			"A.8.11": {
				"title":   "Data masking"
				"level":   "technological"
				"control": "personal-data-is-masked-outside-production"
			}
			"A.8.12": {
				"title":   "Data leakage prevention"
				"level":   "technological"
				"control": "the-secret-scan-uses-the-whole-default-rule-set"
			}
			"A.8.13": {
				"title":   "Information backup"
				"level":   "technological"
				"control": "each-night-the-last-backup-is-restored-into-a-throwaway-database"
				"narrows": {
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
			}
			"A.8.14": {
				"title":   "Redundancy of information processing facilities"
				"level":   "technological"
				"control": "each-night-the-last-backup-is-restored-into-a-throwaway-database"
				"narrows": {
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
				}
			}
			"A.8.15": {
				"title":   "Logging"
				"level":   "technological"
				"control": "cloud-audit-log-is-kept-four-hundred-days-in-europe"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"A.8.16": {
				"title":   "Monitoring activities"
				"level":   "technological"
				"control": "cost-and-status-alerts-become-work-records"
				"narrows": {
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
				}
			}
			"A.8.17": {
				"title":   "Clock synchronization"
				"level":   "technological"
				"control": "no-unmanaged-compute-or-network-resource-exists"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"A.8.18": {
				"title":   "Use of privileged utility programs"
				"level":   "technological"
				"control": "apply-only-from-main-after-approval"
			}
			"A.8.19": {
				"title":   "Installation of software on operational systems"
				"level":   "technological"
				"control": "every-dependency-pinned"
				"narrows": {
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
			}
			"A.8.20": {
				"title":   "Networks security"
				"level":   "technological"
				"control": "every-served-zone-enforces-https-hsts-and-modern-tls-from-code"
				"narrows": {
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
				}
			}
			"A.8.21": {
				"title":   "Security of network services"
				"level":   "technological"
				"control": "every-external-service-is-registered-with-its-limits-failure-plan-and-exit-route"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"A.8.22": {
				"title":   "Segregation of networks"
				"level":   "technological"
				"control": "no-unmanaged-compute-or-network-resource-exists"
				"narrows": {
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
				}
			}
			"A.8.23": {
				"title":   "Web filtering"
				"level":   "technological"
				"control": "every-device-used-for-work-is-encrypted-locked-updated-and-wiped-on-disposal"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"A.8.24": {
				"title":   "Use of cryptography"
				"level":   "technological"
				"control": "keys-live-in-a-managed-key-service-with-a-documented-life-cycle"
				"narrows": {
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
				}
			}
			"A.8.25": {
				"title":   "Secure development life cycle"
				"level":   "technological"
				"control": "every-released-component-has-a-dated-security-assessment-and-threat-model"
				"narrows": {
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
			}
			"A.8.26": {
				"title":   "Application security requirements"
				"level":   "technological"
				"control": "secure-design-principles-and-vulnerability-classes-name-their-requirement-and-test"
				"narrows": {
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
				}
			}
			"A.8.27": {
				"title":   "Secure system architecture and engineering principles"
				"level":   "technological"
				"control": "secure-design-principles-and-vulnerability-classes-name-their-requirement-and-test"
				"narrows": {
					"any": [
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
				}
			}
			"A.8.28": {
				"title":   "Secure coding"
				"level":   "technological"
				"control": "code-linted"
				"narrows": {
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
			}
			"A.8.29": {
				"title":   "Security testing in development and acceptance"
				"level":   "technological"
				"control": "public-endpoints-are-scanned-dynamically"
			}
			"A.8.30": {
				"title":   "Outsourced development"
				"level":   "technological"
				"control": "nobody-gets-access-without-a-recorded-screening-signed-terms-and-confidentiality"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"A.8.31": {
				"title":   "Separation of development, test and production environments"
				"level":   "technological"
				"control": "a-test-environment-exists-beside-production"
			}
			"A.8.32": {
				"title":   "Change management"
				"level":   "technological"
				"control": "required-checks-run-in-the-merge-queue-and-are-never-skipped"
			}
			"A.8.33": {
				"title":   "Test information"
				"level":   "technological"
				"control": "tests-use-synthetic-data-and-never-production-or-personal-data"
			}
			"A.8.34": {
				"title":   "Protection of information systems during audit testing"
				"level":   "technological"
				"control": "public-endpoints-are-scanned-dynamically"
				"narrows": {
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
			}
		}
	}
}
