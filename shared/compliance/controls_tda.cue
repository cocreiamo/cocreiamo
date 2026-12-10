// The controls of the Secure Controls Framework domain TDA (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"a-code-scanning-alert-past-its-patch-time-becomes-a-work-record": {
		"title": "Every code scanning alert is triaged into the backlog within its patch time."
		"scf": [
			"TDA-17.1",
			"TDA-17.2",
		]
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "aCodeScanningAlertPastItsPatchTimeBecomesAWorkRecord"
			"todo":        "Scheduled task reading code scanning alerts through the API … Test: Task fails on a fixture alert older than its patch time."
		}
		"params": {}
	}
	"a-component-is-built-in-house-only-with-a-recorded-reason": {
		"title": "A component is built in-house only with a recorded reason why adoption does not fit."
		"scf": [
			"TDA-03.1",
			"TDA-04",
			"TDA-05",
			"TDA-06",
		]
		"applies": {
			"any": [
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
					"kind":        "test"
					"requirement": "everyInHouseComponentIsJustified"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aComponentIsBuiltInHouseOnlyWithARecordedReason"
					"todo":        "mise run components:check on the manifest field … Test: Check fails on a manifest entry without the field."
				},
			]
		}
		"params": {}
	}
	"a-fixed-vulnerability-is-published-as-an-advisory-when-its-update-is-out": {
		"title": "Every fixed vulnerability is disclosed publicly with the fixed version once the update is out."
		"scf": [
			"TDA-06.3"
		]
		"applies": {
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
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "aFixedVulnerabilityIsPublishedAsAnAdvisoryWhenItsUpdateIsOut"
			"todo":        "Scheduled mise task using gh api read-only on repository security … Test: Task fails on a fixed advisory still in draft after 7 days."
		}
		"params": {}
	}
	"a-fixed-vulnerability-is-searched-for-in-all-code-and-gets-a-scanner-rule": {
		"title": "After a fix, the same class is searched across all code and a scanner rule keeps checking it."
		"scf": [
			"TDA-06",
			"TDA-17",
		]
		"applies": {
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
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aFixedVulnerabilityIsSearchedForInAllCodeAndGetsAScannerRule"
					"todo":        "records:check extension (Same class elsewhere section) plus custom CodeQL … Test: Check fails on a closed vulnerability postmortem with an empty section."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aFixedVulnerabilityIsSearchedForInAllCodeAndGetsAScannerRule"
					"todo":        "records:check extension (Same class elsewhere section) plus custom CodeQL … Test: Check fails on a closed vulnerability postmortem with an empty section."
				},
			]
		}
		"params": {}
	}
	"a-guide-tells-how-to-report-a-defect": {
		"title": "A public guide tells users how to report a defect."
		"scf": [
			"IRO-10",
			"TDA-02",
		]
		"applies": {
			"any": [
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
			"requirement": "aGuideTellsHowToReportADefect"
			"todo":        "Test in shared/tests on CONTRIBUTING.md and the bug issue … Test: Test fails when the section or bug.yml is missing."
		}
		"params": {}
	}
	"a-product-bounds-its-own-outbound-traffic-and-retries": {
		"title": "A product has an outbound-rate ceiling and bounded retries."
		"scf": [
			"TDA-05",
			"TDA-06",
		]
		"applies": {
			"all": [
				{
					"component": "product"
				},
				{
					"fact": "places-products-on-the-eu-market"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "aProductBoundsItsOwnOutboundTrafficAndRetries"
			"todo":        "Retry-storm test per product; design review checks the … Test: Retry-storm test shows outbound rate under the ceiling and retries stop at the bound."
		}
		"params": {}
	}
	"a-product-is-designed-for-the-security-level-its-risk-assessment-sets": {
		"title": "A current risk assessment per distributed product (ISO/IEC 27005, 3x3) sets its security level."
		"scf": [
			"TDA-06",
			"TDA-08.5",
		]
		"applies": {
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
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aProductIsDesignedForTheSecurityLevelItsRiskAssessmentSets"
					"todo":        "mise task readiness:product-risk-assessment-exists in shared/mise-tasks; the paved road is an assessment template in the risk … Test: Run the task on a fixture with a missing and with a 13-month-old assessment: it must fail; with a fresh one it passes."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aProductIsDesignedForTheSecurityLevelItsRiskAssessmentSets"
					"todo":        "mise task readiness:product-risk-assessment-exists in shared/mise-tasks; the paved road is an assessment template in the risk … Test: Run the task on a fixture with a missing and with a 13-month-old assessment: it must fail; with a fresh one it passes."
				},
			]
		}
		"params": {}
	}
	"a-product-keeps-its-essential-functions-available-under-incident-and-denial-of-service": {
		"title": "A product keeps its essential functions available under incident and denial of service."
		"scf": [
			"TDA-05",
			"TDA-06",
		]
		"applies": {
			"all": [
				{
					"component": "product"
				},
				{
					"fact": "places-products-on-the-eu-market"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aProductKeepsItsEssentialFunctionsAvailableUnderIncidentAndDenialOfService"
					"todo":        "Load and fault test per product in CI; design review checklist … Test: CI load and fault test meets the stated availability threshold; reviewer confirms requirement and test exist."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aProductKeepsItsEssentialFunctionsAvailableUnderIncidentAndDenialOfService"
					"todo":        "Load and fault test per product in CI; design review checklist … Test: CI load and fault test meets the stated availability threshold; reviewer confirms requirement and test exist."
				},
			]
		}
		"params": {}
	}
	"a-product-receives-signed-security-updates-automatic-by-default": {
		"title": "A product receives signed security updates, automatic by default with opt-out, notification and postponement, for at least five years."
		"scf": [
			"TDA-06.3"
		]
		"applies": {
			"all": [
				{
					"component": "product"
				},
				{
					"fact": "places-products-on-the-eu-market"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aProductReceivesSignedSecurityUpdatesAutomaticByDefault"
					"todo":        "Anima updater tested in the release pipeline; signature by the same cosign identity as the … Test: Release test: install previous version, publish update, check automatic install, opt-out, notification, postpone."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aProductReceivesSignedSecurityUpdatesAutomaticByDefault"
					"todo":        "Anima updater tested in the release pipeline; signature by the same cosign identity as the … Test: Release test: install previous version, publish update, check automatic install, opt-out, notification, postpone."
				},
			]
		}
		"params": {}
	}
	"a-product-records-security-relevant-activity-and-offers-an-opt-out": {
		"title": "A product records security-relevant activity and the user can opt out."
		"scf": [
			"TDA-06.3"
		]
		"applies": {
			"all": [
				{
					"component": "product"
				},
				{
					"fact": "places-products-on-the-eu-market"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "aProductRecordsSecurityRelevantActivityAndOffersAnOptOut"
			"todo":        "Anima audit setting with an integration test; privacy review of logged … Test: Integration test toggles the setting and asserts events appear or stop."
		}
		"params": {}
	}
	"a-product-refuses-unauthorised-access-and-reports-it": {
		"title": "A product refuses unauthenticated and unauthorised access by default and logs each attempt."
		"scf": [
			"TDA-13"
		]
		"applies": {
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
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "aProductRefusesUnauthorisedAccessAndReportsIt"
			"todo":        "Route-by-route test in the anima suite built from OWASP ASVS 5.0 chapters V6, V8, … Test: Call every route without token and with a wrong role: expect refusal plus one security-log event each."
		}
		"params": {}
	}
	"a-product-starts-secure-by-default-and-can-be-reset-to-that-state": {
		"title": "A fresh install is secure by default and one documented command restores that state."
		"scf": [
			"TDA-13.1"
		]
		"applies": {
			"all": [
				{
					"component": "product"
				},
				{
					"fact": "places-products-on-the-eu-market"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aProductStartsSecureByDefaultAndCanBeResetToThatState"
					"todo":        "Anima release test in CI: clean image, fixed probe list of ports and credentials, reset command, probe … Test: Release test passes only if both probes show no open port or default credential outside the declared list."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aProductStartsSecureByDefaultAndCanBeResetToThatState"
					"todo":        "Anima release test in CI: clean image, fixed probe list of ports and credentials, reset command, probe … Test: Release test passes only if both probes show no open port or default credential outside the declared list."
				},
			]
		}
		"params": {}
	}
	"a-product-verifies-the-integrity-of-its-programs-and-data-and-reports-corruption": {
		"title": "A product verifies the integrity of updates, programs and configuration and reports corruption."
		"scf": [
			"TDA-05",
			"TDA-11.1",
			"TDA-13.1",
		]
		"applies": {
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
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "aProductVerifiesTheIntegrityOfItsProgramsAndDataAndReportsCorruption"
			"todo":        "Signature and digest verification in the anima updater and loader; cosign verify of each … Test: Tamper test: altered package and altered configuration are refused with a security-log event."
		}
		"params": {}
	}
	"a-release-documents-how-to-verify-it": {
		"title": "Every release documents how to verify integrity and authenticity and publishes the expected signer identity."
		"scf": [
			"CLD-04",
			"IAC-09",
			"TDA-17",
		]
		"applies": {
			"any": [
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
			"requirement": "aReleaseDocumentsHowToVerifyIt"
			"todo":        "Test in releases/ comparing the documented identity and both verify commands with … Test: Test fails when a command is missing or the identity differs from publish.yml."
		}
		"params": {}
	}
	"a-release-ships-a-user-guide": {
		"title": "Every release ships a user guide for basic functions."
		"scf": [
			"OPS-02",
			"TDA-05",
		]
		"applies": {
			"any": [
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
			"requirement": "aReleaseShipsAUserGuide"
			"todo":        "Release gate in … Test: Release fails if docs/user-guide.md is missing."
		}
		"params": {}
	}
	"a-release-ships-with-no-known-exploitable-vulnerability": {
		"title": "No release ships with a known exploitable vulnerability unless a VEX statement assesses it."
		"scf": [
			"TDA-11.1",
			"TDA-13",
			"TDA-13.2",
		]
		"applies": {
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
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "aReleaseShipsWithNoKnownExploitableVulnerability"
			"todo":        "Release gate in publish.yml before the attest job: osv-scanner and Trivy with fail-on-exploitable policy plus CISA KEV lookup, VEX statements as OpenVEX … Test: Workflow test with a fixture dependency carrying a KEV entry: release fails; with a VEX not_affected statement it passes."
		}
		"params": {}
	}
	"a-released-binary-carries-exploitation-mitigations": {
		"title": "Every built binary carries exploitation mitigations, verified at release."
		"scf": [
			"TDA-05",
			"TDA-06",
		]
		"applies": {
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
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "aReleasedBinaryCarriesExploitationMitigations"
			"todo":        "checksec on release binaries in the SLSA release workflow; Observatory for web headers and … Test: Workflow fails on a fixture binary built without PIE, NX or stack protection."
		}
		"params": {}
	}
	"a-user-can-permanently-erase-all-data-and-settings-of-a-product": {
		"title": "A user can permanently and securely erase all data and settings of a product."
		"scf": [
			"TDA-06"
		]
		"applies": {
			"all": [
				{
					"component": "product"
				},
				{
					"fact": "places-products-on-the-eu-market"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "aUserCanPermanentlyEraseAllDataAndSettingsOfAProduct"
			"todo":        "Erase command in anima with an erase-and-verify integration test per … Test: Erase-and-verify test finds no residual data; annual drill."
		}
		"params": {}
	}
	"a-vulnerability-is-fixed-or-mitigated-within-the-time-of-its-severity": {
		"title": "Each vulnerability is fixed within the patch time of its severity, free of charge, or carries a dated accepted mitigation."
		"scf": [
			"TDA-05.2",
			"TDA-06",
			"TDA-06.3",
			"TDA-17",
			"VPM-06",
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
					"requirement": "aVulnerabilityIsFixedOrMitigatedWithinTheTimeOfItsSeverity"
					"todo":        "Scheduled due.yml check plus the time-to-patch measure in … Test: Check fails on a record open past its time or an accepted risk past expiry; weekly report fails above the threshold."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aVulnerabilityIsFixedOrMitigatedWithinTheTimeOfItsSeverity"
					"todo":        "Scheduled due.yml check plus the time-to-patch measure in … Test: Check fails on a record open past its time or an accepted risk past expiry; weekly report fails above the threshold."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aVulnerabilityIsFixedOrMitigatedWithinTheTimeOfItsSeverity"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"a-workflow-that-checks-a-pull-request-holds-no-secret": {
		"title": "Development and delivery environments are separated and access-protected."
		"scf": [
			"TDA-15",
			"TDA-15.1",
		]
		"applies": {
			"any": [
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
					"requirement": "aWorkflowThatChecksAPullRequestHoldsNoSecret"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aWorkflowThatChecksAPullRequestHoldsNoSecret"
					"todo":        "tftest on infrastructure/source-control and Cloudflare Access policies; workflows-secure … Test: Terraform tests assert the separation and Access policies; the workflow check fails on a secret in a pull-request job."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aWorkflowThatChecksAPullRequestHoldsNoSecret"
					"todo":        "tftest on infrastructure/source-control and Cloudflare Access policies; workflows-secure … Test: Terraform tests assert the separation and Access policies; the workflow check fails on a secret in a pull-request job."
				},
			]
		}
		"params": {}
	}
	"artefacts-and-dependencies-are-scanned-for-known-vulnerabilities": {
		"title": "Every third-party component and artefact is scanned for known vulnerabilities and end of life on every change and weekly, public sources are watched, and findings carry fixed patch times."
		"scf": [
			"TDA-04",
			"TDA-08.2",
			"TDA-08.3",
			"TDA-11.1",
			"TDA-11.2",
			"TDA-21.1",
			"TDA-21.2",
			"TDA-21.4",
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
					"kind":        "test"
					"requirement": "artefactsAndDependenciesAreScannedForKnownVulnerabilities"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "artefactsAndDependenciesAreScannedForKnownVulnerabilities"
					"todo":        "mise run vulnerabilities:scan in CI plus the weekly osv-scanner.yml and trivy.yml; end-of-life check against the endoflife.date API; quarterly check that private reporting is … Test: Existing scan test plus the weekly run: a seeded vulnerable lock entry and an end-of-life runtime each fail the run."
				},
				{
					"kind": "parts"
					"parts": [
						{
							"kind":         "periodic"
							"workflow":     "osv-scanner.yml"
							"cadence_days": 8
						},
						{
							"kind":         "periodic"
							"workflow":     "trivy.yml"
							"cadence_days": 8
						},
						{
							"kind":        "pending"
							"planned":     "periodic"
							"requirement": "artefactsAndDependenciesAreScannedForKnownVulnerabilities"
							"todo":        "mise run vulnerabilities:scan in CI plus the weekly osv-scanner.yml and trivy.yml; end-of-life check against the endoflife.date API; quarterly check that private reporting is … Test: Existing scan test plus the weekly run: a seeded vulnerable lock entry and an end-of-life runtime each fail the run."
						},
					]
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "artefactsAndDependenciesAreScannedForKnownVulnerabilities"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"build-tools-run-with-their-security-features-on": {
		"title": "Build tools run with their approved security configuration, recorded and checked."
		"scf": [
			"TDA-03",
			"TDA-05",
			"TDA-05.3",
			"TDA-06",
		]
		"applies": {
			"any": [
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
			"requirement": "buildToolsRunWithTheirSecurityFeaturesOn"
			"todo":        "mise task toolchain:check-hardening (tsconfig strict, ruff S rules) with the approved … Test: Task fails on a tsconfig without strict true or a ruff config without the S rules."
		}
		"params": {}
	}
	"code-scanning-runs-on-every-change-and-weekly": {
		"title": "Code is analysed by CodeQL on every change and weekly and reviewed before merge."
		"scf": [
			"TDA-05.4",
			"TDA-17",
		]
		"applies": {
			"any": [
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
					"requirement": "codeScanningRunsOnEveryChangeAndWeekly"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "codeScanningRunsOnEveryChangeAndWeekly"
					"todo":        "codeql.yml on pull_request, merge queue and weekly … Test: Existing test of the requirement; a red scheduled run opens a work record."
				},
			]
		}
		"params": {}
	}
	"delivered-components-expose-only-what-they-need": {
		"title": "Every product exposes only declared external interfaces."
		"scf": [
			"TDA-05",
			"TDA-06",
		]
		"applies": {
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
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "deliveredComponentsExposeOnlyWhatTheyNeed"
			"todo":        "mise task diffing the declared interface list against Cloudflare routes and ZAP … Test: Add an undeclared route to a fixture: the task fails."
		}
		"params": {}
	}
	"each-release-states-scope-and-five-year-support": {
		"title": "Each release states its scope, a support period of at least five years and the end date of security updates."
		"scf": [
			"TDA-17",
			"TPM-05",
		]
		"applies": {
			"any": [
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
					"requirement": "eachReleaseStatesScopeAndFiveYearSupport"
					"todo":        "Per-release table in SECURITY.md with a release … Test: Gate fails when the new release has no row or no end date, or the period is under five years."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "eachReleaseStatesScopeAndFiveYearSupport"
					"todo":        "Per-release table in SECURITY.md with a release … Test: Gate fails when the new release has no row or no end date, or the period is under five years."
				},
			]
		}
		"params": {}
	}
	"every-build-input-is-pinned": {
		"title": "The tools of each toolchain and their connections are specified in code and pinned"
		"scf": [
			"TDA-03",
			"TDA-05.3",
		]
		"applies": {
			"any": [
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
					"kind": "parts"
					"parts": [
						{
							"kind":        "test"
							"requirement": "everyDependencyPinned"
						},
						{
							"kind":        "test"
							"requirement": "everyInstallReadsItsLockFile"
						},
						{
							"kind":        "test"
							"requirement": "everyRunnerImageIsNamedByVersion"
						},
						{
							"kind":        "test"
							"requirement": "languageRuntimesHaveOneVersionEverywhere"
						},
						{
							"kind":        "pending"
							"planned":     "test"
							"requirement": "everyBuildInputIsPinned"
							"todo":        "The same shown for the private monorepo and the client sites, whose checks the public monorepo cannot see: a check there with its failing companion, linked here by a private record."
						},
					]
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyBuildInputIsPinned"
					"todo":        "Tool versions are pinned in mise.toml (with mise.lock) and the pipeline is code in .github/workflows, but nothing states which tool types each toolchain must include or how they connect, and the private monorepo has its own workflows. Add a short generated table (scanner types: Renovate, CodeQL, Scorecard, OSV, Trivy, ZAP, gitleaks; build: Bazel; secrets: SOPS) from the architecture model, and cover the private monorepo with the same tool set. Verify: automatic: existing mise lock/pinning checks (mise.lock, every-build-input-is-pinned); manual: quarterly look that the list matches the …"
				},
			]
		}
		"params": {}
	}
	"every-closed-vulnerability-states-its-root-cause": {
		"title": "Every closed vulnerability states its CWE class or a learning."
		"scf": [
			"TDA-17"
		]
		"applies": {
			"any": [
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
			"requirement": "everyClosedVulnerabilityStatesItsRootCause"
			"todo":        "records:check … Test: Check fails on a closed vulnerability record with no CWE or learning link."
		}
		"params": {}
	}
	"every-product-setting-has-a-secure-default-and-is-documented": {
		"title": "Every setting of a distributed product has a secure default and a documented purpose, options and impact."
		"scf": [
			"TDA-03.2",
			"TDA-11.1",
			"TDA-13.1",
		]
		"applies": {
			"any": [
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
			"requirement": "everyProductSettingHasASecureDefaultAndIsDocumented"
			"todo":        "mise task over the config schema and the generated settings … Test: Fixture schema with an undocumented setting must make the task fail."
		}
		"params": {}
	}
	"every-security-policy-names-private-reporting": {
		"title": "A coordinated disclosure policy is published in SECURITY.md and security.txt with timeline, scope, safe harbour, support period and a working security mailbox, including the CRA 24h/72h and GDPR 72h procedures."
		"scf": [
			"TDA-06.3",
			"TDA-07",
			"THR-12",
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
				},
				{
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
				},
				{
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
				},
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
					"kind":        "test"
					"requirement": "everySecurityPolicyNamesPrivateReporting"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everySecurityPolicyNamesPrivateReporting"
					"todo":        "mise check in shared/mise-tasks plus the www site-files … Test: Tests assert the headings, the address in SECURITY.md and in the built security.txt, a Policy line and a valid Expires."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everySecurityPolicyNamesPrivateReporting"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-security-tool-leaves-a-retained-record": {
		"title": "Every security scanner run leaves a retained record."
		"scf": [
			"TDA-03",
			"TDA-08.2",
			"TDA-08.3",
			"TDA-21.1",
			"TDA-21.2",
			"TDA-21.4",
		]
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "everySecurityToolLeavesARetainedRecord"
			"todo":        "mise task checking each scanner workflow uploads SARIF or appends to the metrics … Test: Task fails on a fixture workflow with no upload or append."
		}
		"params": {}
	}
	"every-vulnerability-is-analysed-for-severity-and-exploitability-before-its-response": {
		"title": "Every vulnerability is analysed for CVSS v4 severity, exploitability and exposure before a response."
		"scf": [
			"TDA-17"
		]
		"applies": {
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
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyVulnerabilityIsAnalysedForSeverityAndExploitabilityBeforeItsResponse"
					"todo":        "records:check extension on vulnerability work … Test: Check fails on a vulnerability record lacking CVSS v4, exploitability or affected versions."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyVulnerabilityIsAnalysedForSeverityAndExploitabilityBeforeItsResponse"
					"todo":        "records:check extension on vulnerability work … Test: Check fails on a vulnerability record lacking CVSS v4, exploitability or affected versions."
				},
			]
		}
		"params": {}
	}
	"high-risk-code-is-reviewed-for-security": {
		"title": "A change touching a sensitive path is reviewed against the security requirements by someone who did not write it."
		"scf": [
			"TDA-05.4"
		]
		"applies": {
			"any": [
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
					"kind":        "test"
					"requirement": "highRiskCodeIsReviewedForSecurity"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "highRiskCodeIsReviewedForSecurity"
					"todo":        "Sensitive-path list in the review policy; check that the review report names the … Test: Check fails on a fixture change to a sensitive path without a naming review report."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "highRiskCodeIsReviewedForSecurity"
					"todo":        "Sensitive-path list in the review policy; check that the review report names the … Test: Check fails on a fixture change to a sensitive path without a naming review report."
				},
			]
		}
		"params": {}
	}
	"incident-is-recorded-before-any-fix-and-closed-with-a-protection": {
		"title": "Every incident cause leads to a changed process or check, and recurrence per class is counted."
		"scf": [
			"TDA-02",
			"TDA-05",
			"TDA-06",
			"TDA-14.1",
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
			"kind": "parts"
			"parts": [
				{
					"kind":        "test"
					"requirement": "incidentIsRecordedBeforeAnyFixAndClosedWithAProtection"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "incidentIsRecordedBeforeAnyFixAndClosedWithAProtection"
					"todo":        "records:check and learnings:recurrence in … Test: Weekly run fails when a class recurs after its rule date."
				},
			]
		}
		"params": {}
	}
	"parsers-are-fuzzed-on-change-and-weekly": {
		"title": "Security test runs are scoped and scheduled, and failures open work records."
		"scf": [
			"TDA-17"
		]
		"applies": {
			"any": [
				{
					"component": "product"
				},
				{
					"component": "public-monorepo"
				},
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "test"
					"requirement": "parsersAreFuzzedOnChangeAndWeekly"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "parsersAreFuzzedOnChangeAndWeekly"
					"todo":        "fuzzing.yml and zap.yml scheduled runs; registry check that each parser has a fuzz … Test: Registry check fails on a parser with no fuzz target; a failed scheduled run opens a work record."
				},
			]
		}
		"params": {}
	}
	"pushed-branch-is-never-rewritten": {
		"title": "All code and configuration-as-code lives in repositories with least-privilege access."
		"scf": [
			"TDA-16.1"
		]
		"applies": {
			"any": [
				{
					"component": "private-monorepo"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind":        "test"
			"requirement": "pushedBranchIsNeverRewritten"
		}
		"params": {}
	}
	"recurring-vulnerability-root-causes-are-reviewed-each-quarter": {
		"title": "Root causes of vulnerabilities are reviewed each quarter for recurring patterns."
		"scf": [
			"TDA-17"
		]
		"applies": {
			"any": [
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
			"planned":     "periodic"
			"requirement": "recurringVulnerabilityRootCausesAreReviewedEachQuarter"
			"todo":        "Quarterly review of the CWE tally, later automated in … Test: Manual check: a dated review record each quarter."
		}
		"params": {}
	}
	"released-artefacts-carry-provenance-and-bill-of-materials": {
		"title": "Every release is signed, carries SLSA level 3 provenance and a valid SPDX SBOM that anyone can verify, over a secure channel."
		"scf": [
			"TDA-06",
			"TDA-06.3",
			"TDA-06.5",
			"TDA-08.3",
			"TDA-21.4",
		]
		"applies": {
			"any": [
				{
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
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "test"
					"requirement": "releasedArtefactsCarryProvenanceAndBillOfMaterials"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "releasedArtefactsCarryProvenanceAndBillOfMaterials"
					"todo":        "One release drill in releases/ and publish.yml: gh attestation verify --signer-workflow, cosign verify, SBOM SPDX validation with top-level dependencies; scheduled on the latest … Test: test_released_artefacts_carry_provenance_and_bill_of_materials at promotion plus the scheduled drill on the latest released …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "releasedArtefactsCarryProvenanceAndBillOfMaterials"
					"todo":        "One release drill in releases/ and publish.yml: gh attestation verify --signer-workflow, cosign verify, SBOM SPDX validation with top-level dependencies; scheduled on the latest … Test: test_released_artefacts_carry_provenance_and_bill_of_materials at promotion plus the scheduled drill on the latest released …"
				},
			]
		}
		"params": {}
	}
	"secure-coding-rules-exist-per-language-and-framework": {
		"title": "Every language in use has a written secure coding standard enforced by linters and scanners."
		"scf": [
			"TDA-03.2",
			"TDA-05",
			"TDA-06",
			"TDA-11.1",
			"TDA-13.1",
			"TDA-17",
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
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "test"
					"requirement": "secureCodingRulesExistPerLanguageAndFramework"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "secureCodingRulesExistPerLanguageAndFramework"
					"todo":        "Mise task listing languages by file extension against the standard's … Test: Task fails when a language in the repository has no section."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "secureCodingRulesExistPerLanguageAndFramework"
					"todo":        "Mise task listing languages by file extension against the standard's … Test: Task fails when a language in the repository has no section."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "secureCodingRulesExistPerLanguageAndFramework"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"security-check-criteria-are-defined-and-tracked": {
		"title": "Security check criteria have thresholds and are tracked weekly."
		"scf": [
			"TDA-17"
		]
		"applies": {
			"any": [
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
			"requirement": "securityCheckCriteriaAreDefinedAndTracked"
			"todo":        "mise check linking each criterion to a series.csv measure and … Test: Check fails on a criterion with no measure or threshold."
		}
		"params": {}
	}
	"security-features-use-standard-services-and-never-home-made-code": {
		"title": "Authentication, cryptography and secrets use standard services, never home-made code."
		"scf": [
			"TDA-03.2",
			"TDA-05",
			"TDA-11.1",
		]
		"applies": {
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
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "securityFeaturesUseStandardServicesAndNeverHomeMadeCode"
					"todo":        "Semgrep p/security-audit in CI plus ADR review of each change adding auth, crypto or … Test: Semgrep fails on a fixture with home-made crypto; reviewer checks the ADR per pull request."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "securityFeaturesUseStandardServicesAndNeverHomeMadeCode"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"source-of-each-component-is-evaluated-before-trust": {
		"title": "Every third-party component is evaluated and recorded before adoption, then pinned and updated."
		"scf": [
			"TDA-11.1",
			"TDA-11.3",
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
					"kind":        "test"
					"requirement": "sourceOfEachComponentIsEvaluatedBeforeTrust"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "sourceOfEachComponentIsEvaluatedBeforeTrust"
					"todo":        "mise task dependencies:adopted-check on lock files; Renovate for … Test: Task fails on a new lock entry with no adoption record."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "sourceOfEachComponentIsEvaluatedBeforeTrust"
					"todo":        "mise task dependencies:adopted-check on lock files; Renovate for … Test: Task fails on a new lock entry with no adoption record."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "sourceOfEachComponentIsEvaluatedBeforeTrust"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"technical-threat-model-is-done-for-new-or-changed-functions": {
		"title": "Every component has a threat model kept current and linked to the risk register."
		"scf": [
			"TDA-05.2"
		]
		"applies": {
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
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "test"
					"requirement": "technicalThreatModelIsDoneForNewOrChangedFunctions"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "technicalThreatModelIsDoneForNewOrChangedFunctions"
					"todo":        "mise task threat-model:check against the component manifest; quarterly … Test: Task fails when a manifest component lacks its threat model file."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "technicalThreatModelIsDoneForNewOrChangedFunctions"
					"todo":        "mise task threat-model:check against the component manifest; quarterly … Test: Task fails when a manifest component lacks its threat model file."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "technicalThreatModelIsDoneForNewOrChangedFunctions"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"the-security-test-types-per-component-type-are-decided-and-written": {
		"title": "The security test types each component type needs are decided, written, and each has a test."
		"scf": [
			"TDA-06",
			"TDA-17",
		]
		"applies": {
			"any": [
				{
					"component": "client-site"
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
					"requirement": "theSecurityTestTypesPerComponentTypeAreDecidedAndWritten"
					"todo":        "Test-types table in the security policy; automated rows enforced by their own … Test: Yearly read that each component type has a row (manual)."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "theSecurityTestTypesPerComponentTypeAreDecidedAndWritten"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"traceability": {
		"title": "Security requirements, risks and decisions are versioned records with owners and review cycle."
		"scf": [
			"TDA-06",
			"TDA-11.1",
		]
		"applies": {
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
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "traceability"
					"todo":        "mise run check (model validation) plus monthly review.yml and a risk-link … Test: mise run check fails on a risk or requirement without owner or link."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "traceability"
					"todo":        "mise run check (model validation) plus monthly review.yml and a risk-link … Test: mise run check fails on a risk or requirement without owner or link."
				},
			]
		}
		"params": {}
	}
}
