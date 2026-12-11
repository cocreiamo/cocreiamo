// The catalog EU Cyber Resilience Act (Regulation (EU) 2024/2847): Annex I, manufacturer duties of Article 13, reporting of Article 14: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"cra": {
		"name":    "EU Cyber Resilience Act (Regulation (EU) 2024/2847): Annex I, manufacturer duties of Article 13, reporting of Article 14"
		"version": "Regulation (EU) 2024/2847, Official Journal of 2024-11-20"
		"read":    "2026-12-09"
		"items": {
			"CRA-I-1": {
				"title":   "The product is designed for a level of cybersecurity that fits its risks"
				"level":   "annex-i-part-1"
				"control": "a-product-is-designed-for-the-security-level-its-risk-assessment-sets"
			}
			"CRA-I-2a": {
				"title":   "The product ships with no known exploitable vulnerability"
				"level":   "annex-i-part-1"
				"control": "a-release-ships-with-no-known-exploitable-vulnerability"
			}
			"CRA-I-2b": {
				"title":   "The product ships with a secure default configuration and can be reset to it"
				"level":   "annex-i-part-1"
				"control": "a-product-starts-secure-by-default-and-can-be-reset-to-that-state"
			}
			"CRA-I-2c": {
				"title":   "Vulnerabilities can be fixed by security updates, automatic by default with an easy opt-out"
				"level":   "annex-i-part-1"
				"control": "a-product-receives-signed-security-updates-automatic-by-default"
			}
			"CRA-I-2d": {
				"title":   "Unauthorised access is blocked by authentication and access control, and reported"
				"level":   "annex-i-part-1"
				"control": "a-product-refuses-unauthorised-access-and-reports-it"
			}
			"CRA-I-2e": {
				"title":   "Stored and transmitted data is protected in confidentiality, for example by encryption"
				"level":   "annex-i-part-1"
				"control": "a-product-encrypts-its-data-at-rest-and-in-transit"
			}
			"CRA-I-2f": {
				"title":   "Data, commands, programs and configuration are protected in integrity, and corruption is reported"
				"level":   "annex-i-part-1"
				"control": "a-product-verifies-the-integrity-of-its-programs-and-data-and-reports-corruption"
			}
			"CRA-I-2g": {
				"title":   "Only the data needed for the purpose is processed"
				"level":   "annex-i-part-1"
				"control": "a-product-collects-only-the-data-its-purpose-needs"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-I-2h": {
				"title":   "Essential functions stay available after an incident, including against denial of service"
				"level":   "annex-i-part-1"
				"control": "a-product-keeps-its-essential-functions-available-under-incident-and-denial-of-service"
			}
			"CRA-I-2i": {
				"title":   "The product does not harm the availability of other devices or networks"
				"level":   "annex-i-part-1"
				"control": "a-product-bounds-its-own-outbound-traffic-and-retries"
			}
			"CRA-I-2j": {
				"title":   "The attack surface, including external interfaces, is limited"
				"level":   "annex-i-part-1"
				"control": "delivered-components-expose-only-what-they-need"
			}
			"CRA-I-2k": {
				"title":   "Exploitation mitigation techniques reduce the impact of an incident"
				"level":   "annex-i-part-1"
				"control": "a-released-binary-carries-exploitation-mitigations"
			}
			"CRA-I-2l": {
				"title":   "Relevant internal activity is recorded and monitored, with a user opt-out"
				"level":   "annex-i-part-1"
				"control": "a-product-records-security-relevant-activity-and-offers-an-opt-out"
			}
			"CRA-I-2m": {
				"title":   "Users can permanently and securely remove all data and settings"
				"level":   "annex-i-part-1"
				"control": "a-user-can-permanently-erase-all-data-and-settings-of-a-product"
			}
			"CRA-II-1": {
				"title":   "Vulnerabilities and components are identified and documented, with a machine-readable SBOM of at least the top-level dependencies"
				"level":   "annex-i-part-2"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-II-2": {
				"title":   "Vulnerabilities are fixed without delay with security updates, separate from feature updates where feasible"
				"level":   "annex-i-part-2"
				"control": "a-vulnerability-is-fixed-within-its-severity-time-by-a-security-only-update"
			}
			"CRA-II-3": {
				"title":   "The security of the product is tested and reviewed regularly and effectively"
				"level":   "annex-i-part-2"
				"control": "every-distributed-product-is-security-tested-on-every-change-and-weekly"
			}
			"CRA-II-4": {
				"title":   "Once an update is out, information about the fixed vulnerabilities is shared publicly"
				"level":   "annex-i-part-2"
				"control": "a-fixed-vulnerability-is-published-as-an-advisory-when-its-update-is-out"
			}
			"CRA-II-5": {
				"title":   "A coordinated vulnerability disclosure policy is in place and enforced"
				"level":   "annex-i-part-2"
				"control": "every-security-policy-names-private-reporting"
				"narrows": {
					"all": [
						{
							"any": [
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
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-II-6": {
				"title":   "Sharing of vulnerability information is made easy, with a contact address for reports"
				"level":   "annex-i-part-2"
				"control": "every-security-policy-names-private-reporting"
				"narrows": {
					"all": [
						{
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
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-II-7": {
				"title":   "Updates are distributed by a secure mechanism, automatic where applicable"
				"level":   "annex-i-part-2"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-II-8": {
				"title":   "Security updates reach users without delay, free of charge and with advisory messages"
				"level":   "annex-i-part-2"
				"control": "a-vulnerability-is-fixed-or-mitigated-within-the-time-of-its-severity"
				"narrows": {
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
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-13-2": {
				"title":   "A cybersecurity risk assessment is made and used in every phase of the product"
				"level":   "art-13-manufacturer"
				"control": "every-released-component-has-a-dated-security-assessment-and-threat-model"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-13-3": {
				"title":   "The risk assessment is documented and kept up to date during the support period"
				"level":   "art-13-manufacturer"
				"control": "every-released-component-has-a-dated-security-assessment-and-threat-model"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-13-5": {
				"title":   "Due diligence is applied to third-party components, open source included"
				"level":   "art-13-manufacturer"
				"control": "third-party-components-are-vetted-at-adoption-and-kept-current"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-13-6": {
				"title":   "A vulnerability found in a component is reported to its maintainer and remediated"
				"level":   "art-13-manufacturer"
				"control": "a-vulnerability-in-a-component-is-reported-to-its-maintainer-and-remediated"
			}
			"CRA-13-7": {
				"title":   "Security aspects and known vulnerabilities of the product are documented systematically"
				"level":   "art-13-manufacturer"
				"control": "fixed-vulnerabilities-are-published-as-advisories-with-vex-and-credit"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-13-8-support": {
				"title":   "A support period is set, at least five years or the expected time of use if shorter"
				"level":   "art-13-manufacturer"
				"control": "every-released-product-declares-a-support-period-of-five-years-and-an-upgrade-path"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-13-8-policy": {
				"title":   "Policies and procedures, including coordinated disclosure, process reported vulnerabilities"
				"level":   "art-13-manufacturer"
				"control": "every-security-policy-names-private-reporting"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-13-9": {
				"title":   "Each security update stays available for ten years or the rest of the support period"
				"level":   "art-13-manufacturer"
				"control": "every-release-has-a-complete-retained-technical-file-and-declaration-of-conformity"
			}
			"CRA-13-12": {
				"title":   "Technical documentation is drawn up and a conformity assessment done before the product is placed on the market"
				"level":   "art-13-manufacturer"
				"control": "every-release-has-a-complete-retained-technical-file-and-declaration-of-conformity"
			}
			"CRA-13-13": {
				"title":   "Technical documentation and the declaration of conformity are kept ten years or the support period"
				"level":   "art-13-manufacturer"
				"control": "every-release-has-a-complete-retained-technical-file-and-declaration-of-conformity"
			}
			"CRA-13-14": {
				"title":   "Procedures keep every product of a series in conformity"
				"level":   "art-13-manufacturer"
				"control": "every-release-has-a-complete-retained-technical-file-and-declaration-of-conformity"
			}
			"CRA-13-15": {
				"title":   "Each product carries a type, batch or serial number that identifies it"
				"level":   "art-13-manufacturer"
				"control": "released-artefacts-are-referenced-by-digest"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-13-16": {
				"title":   "The manufacturer's name and contact details are given with the product"
				"level":   "art-13-manufacturer"
				"control": "every-release-has-a-complete-retained-technical-file-and-declaration-of-conformity"
			}
			"CRA-13-17": {
				"title":   "A single point of contact is designated and easy for users to find"
				"level":   "art-13-manufacturer"
				"control": "every-security-policy-names-private-reporting"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-13-18": {
				"title":   "The information and instructions of Annex II accompany the product"
				"level":   "art-13-manufacturer"
				"control": "every-release-has-a-complete-retained-technical-file-and-declaration-of-conformity"
			}
			"CRA-13-19": {
				"title":   "The end date of the support period is shown at purchase"
				"level":   "art-13-manufacturer"
				"control": "every-released-product-declares-a-support-period-of-five-years-and-an-upgrade-path"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-13-20": {
				"title":   "An EU declaration of conformity is supplied with the product"
				"level":   "art-13-manufacturer"
				"control": "every-release-has-a-complete-retained-technical-file-and-declaration-of-conformity"
			}
			"CRA-13-21": {
				"title":   "Corrective measures are taken at once when a product or process is found non-conforming"
				"level":   "art-13-manufacturer"
				"control": "a-known-non-conformity-is-corrected-or-withdrawn-by-a-fixed-date"
			}
			"CRA-13-22": {
				"title":   "Information and documentation are given to a market surveillance authority on request"
				"level":   "art-13-manufacturer"
				"control": "every-release-has-a-complete-retained-technical-file-and-declaration-of-conformity"
			}
			"CRA-13-23": {
				"title":   "Authorities and users are informed before the manufacturer ceases operations"
				"level":   "art-13-manufacturer"
				"control": "users-and-authorities-are-told-before-operations-cease"
			}
			"CRA-14-1": {
				"title":   "Every actively exploited vulnerability is notified to the coordinating CSIRT and ENISA through the single reporting platform"
				"level":   "art-14-reporting"
				"control": "a-reportable-vulnerability-or-incident-is-notified-within-its-legal-clock"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-14-2a": {
				"title":   "An early warning of an actively exploited vulnerability is sent within 24 hours of becoming aware"
				"level":   "art-14-reporting"
				"control": "a-reportable-vulnerability-or-incident-is-notified-within-its-legal-clock"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-14-2b": {
				"title":   "A vulnerability notification follows within 72 hours"
				"level":   "art-14-reporting"
				"control": "a-reportable-vulnerability-or-incident-is-notified-within-its-legal-clock"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-14-2c": {
				"title":   "A final report follows within 14 days after a fix or mitigation is available"
				"level":   "art-14-reporting"
				"control": "a-reportable-vulnerability-or-incident-is-notified-within-its-legal-clock"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-14-3": {
				"title":   "Every severe incident affecting the security of the product is notified to the CSIRT and ENISA"
				"level":   "art-14-reporting"
				"control": "a-reportable-vulnerability-or-incident-is-notified-within-its-legal-clock"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-14-4a": {
				"title":   "An early warning of a severe incident is sent within 24 hours of becoming aware"
				"level":   "art-14-reporting"
				"control": "a-reportable-vulnerability-or-incident-is-notified-within-its-legal-clock"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-14-4b": {
				"title":   "An incident notification follows within 72 hours"
				"level":   "art-14-reporting"
				"control": "a-reportable-vulnerability-or-incident-is-notified-within-its-legal-clock"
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
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-14-4c": {
				"title":   "A final report on the incident follows within one month of the notification"
				"level":   "art-14-reporting"
				"control": "a-reportable-vulnerability-or-incident-is-notified-within-its-legal-clock"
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
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-14-6": {
				"title":   "An intermediate status report is given when the CSIRT asks for one"
				"level":   "art-14-reporting"
				"control": "a-reportable-vulnerability-or-incident-is-notified-within-its-legal-clock"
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
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
			"CRA-14-8": {
				"title":   "Impacted users are informed of the vulnerability or incident and of the measures they can take"
				"level":   "art-14-reporting"
				"control": "a-reportable-vulnerability-or-incident-is-notified-within-its-legal-clock"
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
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "places-products-on-the-eu-market"
						},
					]
				}
			}
		}
	}
}
