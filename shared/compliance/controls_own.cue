// The controls no Secure Controls Framework domain names.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"a-budget-heavy-incident-or-outage-class-becomes-a-p0-work-item": {
		"title": "A budget heavy incident or outage class becomes a p0 work item."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aBudgetHeavyIncidentOrOutageClassBecomesAP0WorkItem"
					"todo":        "manual review with a dated work … Test: existing mise run records:check (everyClosedIncidentHasAPostmortemALearningOrAReason) extended to require a priority-P0 action …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aBudgetHeavyIncidentOrOutageClassBecomesAP0WorkItem"
					"todo":        "manual review with a dated work … Test: existing mise run records:check (everyClosedIncidentHasAPostmortemALearningOrAReason) extended to require a priority-P0 action …"
				},
			]
		}
		"params": {}
	}
	"a-change-stays-within-the-batch-size-ceiling": {
		"title": "Every change is a small batch with a measured size ceiling"
		"scf":   []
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
			"requirement": "aChangeStaysWithinTheBatchSizeCeiling"
			"todo":        "running-a-lot rule 1 says a lot is large and one pull request, which pulls against DORA small batches and its AI warning. Add a measured ceiling (changed lines and days open per pull request) as a SysML requirement with a test in metrics:report, report the median PR size weekly, and make the judge of a lot flag a PR over the ceiling. Verify: proposed: metrics:report adds median changed lines and days open per merged PR, threshold set by the founder; manual: review the weekly …"
		}
		"params": {}
	}
	"a-change-that-alters-behaviour-adds-or-updates-an-automated-test": {
		"title": "A change that alters behaviour adds or updates an automated test."
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aChangeThatAltersBehaviourAddsOrUpdatesAnAutomatedTest"
					"todo":        "mise task | … Test: proposed: pull-request check that a fix: commit touches a test file; weekly ratio in …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aChangeThatAltersBehaviourAddsOrUpdatesAnAutomatedTest"
					"todo":        "mise task | … Test: proposed: pull-request check that a fix: commit touches a test file; weekly ratio in …"
				},
			]
		}
		"params": {}
	}
	"a-change-touches-only-the-folders-it-lies-in": {
		"title": "A change touches only the folders it lies in."
		"scf":   []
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
					"requirement": "aChangeTouchesOnlyTheFoldersItLiesIn"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "aChangeTouchesOnlyTheFoldersItLiesIn"
					"todo":        "manual review with a dated work … Test: existing test of a-change-touches-only-the-folders-it-lies-in; manual: yearly check that no deploy workflow needs another …"
				},
			]
		}
		"params": {}
	}
	"a-client-site-admits-only-reviewed-plugins-from-trusted-sources": {
		"title": "A client site admits only reviewed plugins from trusted sources."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "client-site"
				},
				{
					"fact": "runs-wordpress"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aClientSiteAdmitsOnlyReviewedPluginsFromTrustedSources"
					"todo":        "mise task | … Test: proposed: mise task sites:plugin-denylist in cocreiamo-private, run by …"
				},
				{
					"kind":        "attestation"
					"attestation": "client-site-plugins-come-from-trusted-sources"
				},
			]
		}
		"params": {}
	}
	"a-client-site-host-is-assessed-for-security-and-recovery": {
		"title": "A client site host is assessed for security and recovery."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "client-site"
				},
				{
					"fact": "runs-wordpress"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "aClientSiteHostIsAssessedForSecurityAndRecovery"
			"todo":        "mise … Test: manual: yearly, a person re-reads the host's isolation documentation and updates the dated note in the host …"
		}
		"params": {}
	}
	"a-client-wordpress-site-exposes-only-the-intended-urls-over-https": {
		"title": "A client wordpress site exposes only the intended urls over https."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "client-site"
				},
				{
					"fact": "runs-wordpress"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "aClientWordpressSiteExposesOnlyTheIntendedUrlsOverHttps"
			"todo":        "Healthchecks; curl probe; scheduled … Test: proposed: curl probe in a scheduled private-monorepo workflow that GET /wp-includes/rss-functions.php returns 403 or …"
		}
		"params": {}
	}
	"a-client-wordpress-site-is-behind-a-web-application-firewall": {
		"title": "A client wordpress site is behind a web application firewall."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "client-site"
				},
				{
					"fact": "runs-wordpress"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aClientWordpressSiteIsBehindAWebApplicationFirewall"
					"todo":        "manual review with a dated work … Test: proposed: scheduled check that each client domain returns a Cloudflare cf-ray header; manual yearly review of WAF …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "aClientWordpressSiteIsBehindAWebApplicationFirewall"
					"todo":        "manual review with a dated work … Test: proposed: scheduled check that each client domain returns a Cloudflare cf-ray header; manual yearly review of WAF …"
				},
			]
		}
		"params": {}
	}
	"a-client-wordpress-site-keeps-its-configuration-and-secrets-out-of-the-repository-and-the": {
		"title": "A client wordpress site keeps its configuration and secrets out of the repository and the web."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "client-site"
				},
				{
					"fact": "runs-wordpress"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "aClientWordpressSiteKeepsItsConfigurationAndSecretsOutOfTheRepositoryAndThe"
			"todo":        "gitleaks Test: manual: stat wp-config.php on each live client host once a year and after migrations; record mode and date in the client …"
		}
		"params": {}
	}
	"a-code-of-conduct-with-a-reachable-contact-is-published": {
		"title": "A code of conduct with a reachable contact is published."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "aCodeOfConductWithAReachableContactIsPublished"
			"todo":        "Scorecard Test: manual: yearly check that community@cocreiamo.com is reachable; file existence is checked by Scorecard-style tooling or the …"
		}
		"params": {}
	}
	"a-compiled-product-follows-the-standard-build-and-install-conventions": {
		"title": "A compiled product follows the standard build and install conventions."
		"scf":   []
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
					"requirement": "aCompiledProductFollowsTheStandardBuildAndInstallConventions"
					"todo":        "manual review with a dated work … Test: manual: N/A justification now; later an automated DESTDIR install test in the product's release …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aCompiledProductFollowsTheStandardBuildAndInstallConventions"
					"todo":        "manual review with a dated work … Test: manual: N/A justification now; later an automated DESTDIR install test in the product's release …"
				},
			]
		}
		"params": {}
	}
	"a-consumer-reaches-only-the-data-and-fields-it-holds-permission-for": {
		"title": "A consumer reaches only the data and fields it holds permission for."
		"scf":   []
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
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aConsumerReachesOnlyTheDataAndFieldsItHoldsPermissionFor"
					"todo":        "manual review with a dated work record | … Test: proposed: contract test per API resource posting extra and forbidden fields and asserting rejection; manual: review at the start …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aConsumerReachesOnlyTheDataAndFieldsItHoldsPermissionFor"
					"todo":        "manual review with a dated work record | … Test: proposed: contract test per API resource posting extra and forbidden fields and asserting rejection; manual: review at the start …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aConsumerReachesOnlyTheDataAndFieldsItHoldsPermissionFor"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"a-cookie-a-site-sets-carries-the-agreed-attributes-or-none-is-set": {
		"title": "A cookie a site sets carries the agreed attributes or none is set."
		"scf":   []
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
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aCookieASiteSetsCarriesTheAgreedAttributesOrNoneIsSet"
					"todo":        "manual review with a dated work record | services/sites/tests, … Test: proposed: same Set-Cookie test, regex ^__Host- on …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aCookieASiteSetsCarriesTheAgreedAttributesOrNoneIsSet"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"a-cryptographic-inventory-is-generated-checked-and-algorithms-are-replaceable": {
		"title": "A cryptographic inventory is generated checked and algorithms are replaceable."
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aCryptographicInventoryIsGeneratedCheckedAndAlgorithmsAreReplaceable"
					"todo":        "mise task; Semgrep; SOPS | … Test: proposed fitness function: mise run crypto:inventory fails when a KMS key in infrastructure/*.tf is missing from the …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aCryptographicInventoryIsGeneratedCheckedAndAlgorithmsAreReplaceable"
					"todo":        "mise task; Semgrep; SOPS | … Test: proposed fitness function: mise run crypto:inventory fails when a KMS key in infrastructure/*.tf is missing from the …"
				},
			]
		}
		"params": {}
	}
	"a-decision-that-adds-a-paid-service-states-its-monthly-cost": {
		"title": "A decision that adds a paid service states its monthly cost."
		"scf":   []
		"applies": {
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
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aDecisionThatAddsAPaidServiceStatesItsMonthlyCost"
					"todo":        "manual review with a dated work … Test: fitness-function proposed: extend the existing decision front-matter check so a decision that names a provider or plan fails …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aDecisionThatAddsAPaidServiceStatesItsMonthlyCost"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"a-dispute-on-a-readiness-count-is-decided-by-one-named-decider": {
		"title": "A dispute on a readiness count is decided by one named decider."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "aDisputeOnAReadinessCountIsDecidedByOneNamedDecider"
			"todo":        "manual review with a dated work … Test: proposed: SysML requirement test that greps the merged stabilisation policy on main for a 'Decider' line naming the founder …"
		}
		"params": {}
	}
	"a-download-sets-its-own-filename-in-content-disposition": {
		"title": "A download sets its own filename in content disposition."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "product"
				},
				{
					"detected": "file-upload"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "aDownloadSetsItsOwnFilenameInContentDisposition"
			"todo":        "manual review with a dated work … Test: proposed: anima contract test with names containing quotes, CR/LF and non-ASCII; assert encoded …"
		}
		"params": {}
	}
	"a-failed-scheduled-run-opens-or-updates-one-work-record": {
		"title": "A failed scheduled run opens or updates one work record."
		"scf":   []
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
					"requirement": "aFailedScheduledRunOpensOrUpdatesOneWorkRecord"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aFailedScheduledRunOpensOrUpdatesOneWorkRecord"
					"todo":        "manual review with a dated work … Test: auto:workflows:check (mise.toml) plus the requirement's test …"
				},
			]
		}
		"params": {}
	}
	"a-high-value-flow-of-a-product-needs-approval-of-a-second-person": {
		"title": "A high value flow of a product needs approval of a second person."
		"scf":   []
		"applies": {
			"component": "product"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "aHighValueFlowOfAProductNeedsApprovalOfASecondPerson"
			"todo":        "manual review with a dated work … Test: manual: at each anima design review, check the requirement exists and has a test; otherwise recorded …"
		}
		"params": {}
	}
	"a-known-non-conformity-is-corrected-or-withdrawn-by-a-fixed-date": {
		"title": "A known non conformity is corrected or withdrawn by a fixed date."
		"scf":   []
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
					"requirement": "aKnownNonConformityIsCorrectedOrWithdrawnByAFixedDate"
					"todo":        "manual review with a dated work … Test: proposed: test that a failed conformity or scan finding opens a work record carrying a due date and the withdraw-or-fix …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aKnownNonConformityIsCorrectedOrWithdrawnByAFixedDate"
					"todo":        "manual review with a dated work … Test: proposed: test that a failed conformity or scan finding opens a work record carrying a due date and the withdraw-or-fix …"
				},
			]
		}
		"params": {}
	}
	"a-lost-or-stolen-authentication-factor-is-revoked-the-same-day": {
		"title": "Any authentication factor can be revoked on loss or theft within a documented procedure"
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "organization"
				},
				{
					"component": "product"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "aLostOrStolenAuthenticationFactorIsRevokedTheSameDay"
			"todo":        "For the organization, document in the access-control policy that a lost passkey or security key is revoked in the Google Workspace admin console (Security > Users > Security keys/passkeys, sign-out and reset sign-in) and add a lost-device runbook with a yearly drill; the session reset also revokes Cloudflare Access sessions. For anima, require Keycloak admin-revocable credentials (delete credential, logout all sessions) in a requirement with a test. Verify: manual: yearly lost-device drill recorded as a work record; for anima a Keycloak integration test deleting a …"
		}
		"params": {}
	}
	"a-lot-without-a-verdict-of-success-is-never-merged": {
		"title": "Every merged change has an independent review verdict recorded on the pull request"
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aLotWithoutAVerdictOfSuccessIsNeverMerged"
					"todo":        "Score is 0 (0 of 30 approved) and rules.tf sets required_approving_review_count = 0, so the declared exception is honest but incomplete. Keep it, reword the title, and link the existing requirement that no lot merges without a verdict. For the right shape, have the judge submit a GitHub review from a separate App identity so the API shows an approval by someone other than the author; that moves the score without a fake human. Verify: scorecard:Code-Review read for its detail (exception declared); automated: test of …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aLotWithoutAVerdictOfSuccessIsNeverMerged"
					"todo":        "Score is 0 (0 of 30 approved) and rules.tf sets required_approving_review_count = 0, so the declared exception is honest but incomplete. Keep it, reword the title, and link the existing requirement that no lot merges without a verdict. For the right shape, have the judge submit a GitHub review from a separate App identity so the API shows an approval by someone other than the author; that moves the score without a fake human. Verify: scorecard:Code-Review read for its detail (exception declared); automated: test of …"
				},
			]
		}
		"params": {}
	}
	"a-monthly-cost-report-with-allocation-forecast-and-unit-costs-reaches-the-founder": {
		"title": "A monthly cost report with allocation forecast and unit costs reaches the founder."
		"scf":   []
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
					"requirement": "aMonthlyCostReportWithAllocationForecastAndUnitCostsReachesTheFounder"
					"todo":        "mise task; scheduled workflow | infrastructure/**/*.tf, … Test: fitness-function proposed: report generator fails when the forecast section is missing; manual: founder confirms the forecast …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aMonthlyCostReportWithAllocationForecastAndUnitCostsReachesTheFounder"
					"todo":        "mise task; scheduled workflow | infrastructure/**/*.tf, … Test: fitness-function proposed: report generator fails when the forecast section is missing; manual: founder confirms the forecast …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aMonthlyCostReportWithAllocationForecastAndUnitCostsReachesTheFounder"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"a-multi-step-flow-is-enforced-in-order-and-at-human-speed-on-the-server": {
		"title": "A multi step flow is enforced in order and at human speed on the server."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "product"
				},
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "aMultiStepFlowIsEnforcedInOrderAndAtHumanSpeedOnTheServer"
			"todo":        "manual review with a dated work … Test: manual: at anima design review; sites recorded as not …"
		}
		"params": {}
	}
	"a-new-developer-builds-and-tests-from-a-fresh-clone-with-the-documented-commands": {
		"title": "A new developer builds and tests from a fresh clone with the documented commands."
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aNewDeveloperBuildsAndTestsFromAFreshCloneWithTheDocumentedCommands"
					"todo":        "mise … Test: automated: proposed test that every command in the CONTRIBUTING.md build section exists as a mise task; manual: fresh-clone …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aNewDeveloperBuildsAndTestsFromAFreshCloneWithTheDocumentedCommands"
					"todo":        "mise … Test: automated: proposed test that every command in the CONTRIBUTING.md build section exists as a mise task; manual: fresh-clone …"
				},
			]
		}
		"params": {}
	}
	"a-principal-is-identified-by-issuer-and-subject-and-a-change-of-authorisation-takes-effect": {
		"title": "A principal is identified by issuer and subject and a change of authorisation takes effect in time."
		"scf":   []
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
									"component": "worker"
								},
							]
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				},
				{
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				},
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aPrincipalIsIdentifiedByIssuerAndSubjectAndAChangeOfAuthorisationTakesEffect"
					"todo":        "manual review with a dated work record | … Test: manual: at anima design review, check the account key; later an automated test of two issuers with the same …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aPrincipalIsIdentifiedByIssuerAndSubjectAndAChangeOfAuthorisationTakesEffect"
					"todo":        "manual review with a dated work record | … Test: manual: at anima design review, check the account key; later an automated test of two issuers with the same …"
				},
			]
		}
		"params": {}
	}
	"a-public-repository-has-a-public-channel-for-issues-and-proposed-changes": {
		"title": "A public repository has a public channel for issues and proposed changes."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aPublicRepositoryHasAPublicChannelForIssuesAndProposedChanges"
					"todo":        "mise … Test: proposed: mise task asserting gh api repos/cocreiamo/cocreiamo has_issues=true, run from weekly.yml; manual: confirm …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aPublicRepositoryHasAPublicChannelForIssuesAndProposedChanges"
					"todo":        "mise … Test: proposed: mise task asserting gh api repos/cocreiamo/cocreiamo has_issues=true, run from weekly.yml; manual: confirm …"
				},
			]
		}
		"params": {}
	}
	"a-released-artifact-rebuilds-bit-for-bit": {
		"title": "A released artifact rebuilds bit for bit."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "aReleasedArtifactRebuildsBitForBit"
			"todo":        "manual review with a dated work record | … Test: proposed: a release workflow job that rebuilds twice on separate runners and compares sha256, diffoscope on mismatch, run at …"
		}
		"params": {}
	}
	"a-reportable-vulnerability-or-incident-is-notified-within-its-legal-clock": {
		"title": "A reportable vulnerability or incident is notified within its legal clock."
		"scf":   []
		"applies": {
			"any": [
				{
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
				},
				{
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aReportableVulnerabilityOrIncidentIsNotifiedWithinItsLegalClock"
					"todo":        "mise task; Healthchecks; scheduled … Test: proposed fitness function: same deadline check as the 24h step, extended to 72h; manual: annual …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "aReportableVulnerabilityOrIncidentIsNotifiedWithinItsLegalClock"
					"todo":        "mise task; Healthchecks; scheduled … Test: proposed fitness function: same deadline check as the 24h step, extended to 72h; manual: annual …"
				},
			]
		}
		"params": {}
	}
	"a-response-with-non-public-data-is-never-cached": {
		"title": "A response with non public data is never cached."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aResponseWithNonPublicDataIsNeverCached"
					"todo":        "vitest | services/sites/tests, … Test: fitness-function: a contract test in services/sites/tests (proposed) run by …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aResponseWithNonPublicDataIsNeverCached"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"a-roadmap-of-the-next-year-is-published-and-current": {
		"title": "A roadmap of the next year is published and current."
		"scf":   []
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
			"requirement": "aRoadmapOfTheNextYearIsPublishedAndCurrent"
			"todo":        "mise … Test: auto: mise task roadmap:check (proposed) that fails if ROADMAP.md is older than 90 days or is not linked from README.md; …"
		}
		"params": {}
	}
	"a-scorecard-check-we-cannot-act-on-is-a-declared-exception-with-its-reason": {
		"title": "A scorecard check we cannot act on is a declared exception with its reason"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "aScorecardCheckWeCannotActOnIsADeclaredExceptionWithItsReason"
			"todo":        "Score is 0 (no contributing organisations) and cannot be raised by a one-person house. Keep the declared exception; do not recruit to move it. Revisit only if external contributors arrive through CONTRIBUTING.md and CLA.md (both exist). Verify: manual: read the Contributors detail once a year; exception declared in …"
		}
		"params": {}
	}
	"a-sensitive-action-needs-strong-and-recent-authentication": {
		"title": "A sensitive action needs strong and recent authentication."
		"scf":   []
		"applies": {
			"any": [
				{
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
							"detected": "oauth-or-oidc"
						},
					]
				},
				{
					"component": "organization"
				},
				{
					"component": "product"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aSensitiveActionNeedsStrongAndRecentAuthentication"
					"todo":        "manual review with a dated work … Test: manual: check the Workspace reauthentication settings each year; later a Keycloak flow …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aSensitiveActionNeedsStrongAndRecentAuthentication"
					"todo":        "manual review with a dated work … Test: manual: check the Workspace reauthentication settings each year; later a Keycloak flow …"
				},
			]
		}
		"params": {}
	}
	"a-session-can-be-ended-by-its-user-an-administrator-or-an-account-disable": {
		"title": "A session can be ended by its user an administrator or an account disable."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "organization"
				},
				{
					"component": "product"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aSessionCanBeEndedByItsUserAnAdministratorOrAnAccountDisable"
					"todo":        "manual review with a dated work … Test: manual: confirm Google 'Your devices' sign-out works annually; later a Keycloak account-console …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "aSessionCanBeEndedByItsUserAnAdministratorOrAnAccountDisable"
					"todo":        "manual review with a dated work … Test: manual: confirm Google 'Your devices' sign-out works annually; later a Keycloak account-console …"
				},
			]
		}
		"params": {}
	}
	"a-site-serves-and-deploys-only-allowed-files": {
		"title": "A site serves and deploys only allowed files."
		"scf":   []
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
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aSiteServesAndDeploysOnlyAllowedFiles"
					"todo":        "mise task; vitest | … Test: proposed: vitest test in services/sites/tests/sites.test.js (a .bak, .sql, .env, .map file is refused by resolve and by the …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aSiteServesAndDeploysOnlyAllowedFiles"
					"todo":        "mise task; vitest | … Test: proposed: vitest test in services/sites/tests/sites.test.js (a .bak, .sql, .env, .map file is refused by resolve and by the …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aSiteServesAndDeploysOnlyAllowedFiles"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"a-test-environment-exists-beside-production": {
		"title": "A test environment exists beside production."
		"scf":   []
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
					"kind":        "test"
					"requirement": "aTestEnvironmentExistsBesideProduction"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aTestEnvironmentExistsBesideProduction"
					"todo":        "manual review with a dated work … Test: manual: confirm a preview URL exists on a sample pull request each quarter; proposed automatic check: a workflows:check guard …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aTestEnvironmentExistsBesideProduction"
					"todo":        "manual review with a dated work … Test: manual: confirm a preview URL exists on a sample pull request each quarter; proposed automatic check: a workflows:check guard …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aTestEnvironmentExistsBesideProduction"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"a-token-is-trusted-only-after-signature-validity-type-and-audience-are-verified": {
		"title": "A token is trusted only after signature validity type and audience are verified."
		"scf":   []
		"applies": {
			"any": [
				{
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
							"detected": "oauth-or-oidc"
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
									"component": "worker"
								},
							]
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				},
				{
					"all": [
						{
							"component": "worker"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				},
				{
					"all": [
						{
							"component": "worker"
						},
						{
							"detected": "self-contained-tokens"
						},
					]
				},
				{
					"component": "organization"
				},
				{
					"component": "product"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aTokenIsTrustedOnlyAfterSignatureValidityTypeAndAudienceAreVerified"
					"todo":        "vitest; Vale | services/build-cache/tests/build-cache.test.js, … Test: fitness-function: services/status/tests/status.test.js (proposed test for wrong-purpose token)"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aTokenIsTrustedOnlyAfterSignatureValidityTypeAndAudienceAreVerified"
					"todo":        "vitest; Vale | services/build-cache/tests/build-cache.test.js, … Test: fitness-function: services/status/tests/status.test.js (proposed test for wrong-purpose token)"
				},
			]
		}
		"params": {}
	}
	"a-vulnerability-in-a-component-is-reported-to-its-maintainer-and-remediated": {
		"title": "A vulnerability in a component is reported to its maintainer and remediated."
		"scf":   []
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
					"requirement": "aVulnerabilityInAComponentIsReportedToItsMaintainerAndRemediated"
					"todo":        "mise … Test: proposed: mise task 'vulns:upstream-reported' reading closed findings; manual: founder reviews open upstream reports …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "aVulnerabilityInAComponentIsReportedToItsMaintainerAndRemediated"
					"todo":        "mise … Test: proposed: mise task 'vulns:upstream-reported' reading closed findings; manual: founder reviews open upstream reports …"
				},
			]
		}
		"params": {}
	}
	"a-worker-is-deployed-only-after-its-tests": {
		"title": "Automated tests run on every change and gate deployment"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "test"
			"requirement": "aWorkerIsDeployedOnlyAfterItsTests"
		}
		"params": {}
	}
	"access-and-assets-are-removed-within-a-day-when-a-person-or-client-leaves": {
		"title": "Access and assets are removed within a day when a person or client leaves."
		"scf":   []
		"applies": {
			"any": [
				{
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
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "accessAndAssetsAreRemovedWithinADayWhenAPersonOrClientLeaves"
					"todo":        "manual review with a dated work … Test: manual: on every offboarding follow the runbook and record it in a work record; annual review that no access outlives its …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "accessAndAssetsAreRemovedWithinADayWhenAPersonOrClientLeaves"
					"todo":        "manual review with a dated work … Test: manual: on every offboarding follow the runbook and record it in a work record; annual review that no access outlives its …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "accessAndAssetsAreRemovedWithinADayWhenAPersonOrClientLeaves"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"access-is-granted-by-declared-role-with-least-privilege-and-reviewed-against-live-state": {
		"title": "Access is granted by declared role with least privilege and reviewed against live state."
		"scf":   []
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
					"requirement": "accessIsGrantedByDeclaredRoleWithLeastPrivilegeAndReviewedAgainstLiveState"
					"todo":        "drift.yml; scheduled workflow | infrastructure/organization/*.tf, … Test: automated: proposed generated-file freshness check in mise run generate, failing when the team input and MAINTAINERS.md differ; …"
				},
				{
					"kind":        "attestation"
					"attestation": "access-was-reviewed-within-three-months"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "accessIsGrantedByDeclaredRoleWithLeastPrivilegeAndReviewedAgainstLiveState"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"accessibility-exemptions-are-never-claimed-without-a-documented-assessment": {
		"title": "No accessibility exemption is claimed without a documented, retained assessment"
		"scf":   []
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
									"component": "public-monorepo"
								},
							]
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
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
							]
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
					]
				},
				{
					"all": [
						{
							"component": "organization"
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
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
					"planned":     "periodic"
					"requirement": "accessibilityExemptionsAreNeverClaimedWithoutADocumentedAssessment"
					"todo":        "Record a founder decision as an ADR in architecture/decisions/ that the organization does not rely on Art. 14(1) for any site it builds (WCAG 2.2 AA on every site), so the register of relied-on exemptions is empty. Add an Annex VI assessment template in shared/ for a rare non-conformant third-party component, filled copies kept 5 years in the private monorepo. There is no accessibility requirement in shared/requirements yet (only agent-job requirements exist), so create the new requirement file named below with its test, and link the ADR and template from it. Verify: manual: yearly and on every new site, a human checks that no accessibility statement claims an exemption without a stored assessment; proposed CI check (grep in the www and freelance site builds) failing if an accessibility page mentions 'disproportionate burden' or 'fundamental alteration' without a matching assessment …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "accessibilityExemptionsAreNeverClaimedWithoutADocumentedAssessment"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"an-accessibility-non-conformity-is-corrected-and-notified-to-the-authority": {
		"title": "An accessibility non conformity is corrected and notified to the authority."
		"scf":   []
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
					]
				},
				{
					"not": {
						"fact": "is-a-microenterprise-under-the-eaa"
					}
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "anAccessibilityNonConformityIsCorrectedAndNotifiedToTheAuthority"
					"todo":        "manual review with a dated work … Test: manual: yearly check that a conformity file exists for each live site and the latest reports are …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "anAccessibilityNonConformityIsCorrectedAndNotifiedToTheAuthority"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"an-oidc-client-validates-state-nonce-issuer-and-audience-of-every-response": {
		"title": "An oidc client validates state nonce issuer and audience of every response."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "product"
				},
				{
					"detected": "oauth-or-oidc"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "anOidcClientValidatesStateNonceIssuerAndAudienceOfEveryResponse"
					"todo":        "Semgrep Test: proposed: unit test with a fake discovery document returning a mismatching issuer, run in anima …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "anOidcClientValidatesStateNonceIssuerAndAudienceOfEveryResponse"
					"todo":        "Semgrep Test: proposed: unit test with a fake discovery document returning a mismatching issuer, run in anima …"
				},
			]
		}
		"params": {}
	}
	"an-online-sale-is-offered-only-with-accessible-identification-payment-and-product": {
		"title": "An online sale is offered only with accessible identification payment and product information."
		"scf":   []
		"applies": {
			"any": [
				{
					"all": [
						{
							"component": "client-site"
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
						{
							"fact": "takes-payments"
						},
					]
				},
				{
					"all": [
						{
							"component": "client-site"
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
					]
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "anOnlineSaleIsOfferedOnlyWithAccessibleIdentificationPaymentAndProduct"
			"todo":        "axe-core Test: manual: yearly review of the site inventory for any payment or login function; if found, run axe-core on those …"
		}
		"params": {}
	}
	"an-onward-call-carries-the-permissions-of-the-originating-subject": {
		"title": "An onward call carries the permissions of the originating subject."
		"scf":   []
		"applies": {
			"component": "product"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "anOnwardCallCarriesThePermissionsOfTheOriginatingSubject"
			"todo":        "manual review with a dated work … Test: manual: review each anima service-to-service call in the architecture model at design review; later a contract test that a call …"
		}
		"params": {}
	}
	"an-out-of-band-code-works-only-for-the-request-that-created-it": {
		"title": "Every out-of-band code is bound to its own request and single use"
		"scf":   []
		"applies": {
			"component": "product"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "anOutOfBandCodeWorksOnlyForTheRequestThatCreatedIt"
			"todo":        "We issue no out-of-band codes now. In anima, use Keycloak's single-use action tokens bound to the session/authentication request, and test that a code from request A fails on request B and that a used code fails. Not applicable to the organization today. Verify: manual: at anima design review; later an integration test that replays a code on a different authentication …"
		}
		"params": {}
	}
	"an-unexpected-error-or-failing-dependency-never-leaks-or-grants-access": {
		"title": "An unexpected error or failing dependency never leaks or grants access."
		"scf":   []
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
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "anUnexpectedErrorOrFailingDependencyNeverLeaksOrGrantsAccess"
					"todo":        "vitest | … Test: proposed: vitest fail-closed tests for build-cache and status configure, run on every …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "anUnexpectedErrorOrFailingDependencyNeverLeaksOrGrantsAccess"
					"todo":        "vitest | … Test: proposed: vitest fail-closed tests for build-cache and status configure, run on every …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "anUnexpectedErrorOrFailingDependencyNeverLeaksOrGrantsAccess"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"an-unused-resource-is-found-monthly-and-removed": {
		"title": "An unused resource is found monthly and removed."
		"scf":   []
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
					"planned":     "test"
					"requirement": "anUnusedResourceIsFoundMonthlyAndRemoved"
					"todo":        "scheduled … Test: proposed: scheduled workflow orphan-resources-report that fails when a live resource is not in …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "anUnusedResourceIsFoundMonthlyAndRemoved"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"an-upload-feature-declares-and-enforces-type-size-archive-limits-and-scanning": {
		"title": "An upload feature declares and enforces type size archive limits and scanning."
		"scf":   []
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
							]
						},
						{
							"detected": "file-upload"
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
									"component": "worker"
								},
							]
						},
						{
							"detected": "file-upload"
						},
					]
				},
				{
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "file-upload"
						},
					]
				},
				{
					"detected": "file-upload"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "anUploadFeatureDeclaresAndEnforcesTypeSizeArchiveLimitsAndScanning"
					"todo":        "mise … Test: proposed fitness function: a mise task that fails when a declared upload feature lacks the documentation section; until then …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "anUploadFeatureDeclaresAndEnforcesTypeSizeArchiveLimitsAndScanning"
					"todo":        "mise … Test: proposed fitness function: a mise task that fails when a declared upload feature lacks the documentation section; until then …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "anUploadFeatureDeclaresAndEnforcesTypeSizeArchiveLimitsAndScanning"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"anima-authentication-uses-a-vetted-library-and-protects-its-verification-material": {
		"title": "Anima authentication uses a vetted library and protects its verification material."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "product"
				},
				{
					"detected": "oauth-or-oidc"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "animaAuthenticationUsesAVettedLibraryAndProtectsItsVerificationMaterial"
			"todo":        "manual review with a dated work … Test: manual: at the start of anima authentication work, check where verification certificates are stored; then per …"
		}
		"params": {}
	}
	"anima-authorization-server-expires-and-revokes-codes-and-tokens": {
		"title": "Anima authorization server expires and revokes codes and tokens."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "product"
				},
				{
					"detected": "oauth-or-oidc"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "animaAuthorizationServerExpiresAndRevokesCodesAndTokens"
					"todo":        "manual review with a dated work … Test: automated: proposed realm-config test asserting the code lifetime is at most 60 seconds, run in anima …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "animaAuthorizationServerExpiresAndRevokesCodesAndTokens"
					"todo":        "manual review with a dated work … Test: automated: proposed realm-config test asserting the code lifetime is at most 60 seconds, run in anima …"
				},
			]
		}
		"params": {}
	}
	"anima-cost-data-uses-the-focus-format": {
		"title": "Anima cost data uses the FOCUS format from its first line"
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "organization"
				},
				{
					"component": "product"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "animaCostDataUsesTheFocusFormat"
			"todo":        "Defer: with about five providers and EUR 50/month a common dataset adds nothing now. Record an exception tied to anima (metering is an anima capability, ADR 2026-12-03-observability-and-metering-are-capabilities-of-anima) and adopt FOCUS as the format of the future cost port from day 0 of that component, using the FOCUS column names and the open-source FinOps Foundation focus_validator rather than a custom schema. Verify: manual: reviewed when anima's cost port starts; exception reason kept in …"
		}
		"params": {}
	}
	"anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained": {
		"title": "Anima oauth clients are declared with exact uris safe grants pkce and sender constrained tokens."
		"scf":   []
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
									"component": "worker"
								},
							]
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				},
				{
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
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
					"requirement": "animaOauthClientsAreDeclaredWithExactUrisSafeGrantsPkceAndSenderConstrained"
					"todo":        "mise task; Keycloak … Test: fitness-function: proposed check of the Keycloak realm export that every client enforces PKCE S256 (anima only)"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "animaOauthClientsAreDeclaredWithExactUrisSafeGrantsPkceAndSenderConstrained"
					"todo":        "mise task; Keycloak … Test: fitness-function: proposed check of the Keycloak realm export that every client enforces PKCE S256 (anima only)"
				},
			]
		}
		"params": {}
	}
	"anima-one-time-codes-are-single-use-random-and-short-lived": {
		"title": "Anima one time codes are single use random and short lived."
		"scf":   []
		"applies": {
			"component": "product"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "animaOneTimeCodesAreSingleUseRandomAndShortLived"
			"todo":        "Playwright Test: proposed: anima Playwright end-to-end test replaying a used code; manual until anima exists: not applicable …"
		}
		"params": {}
	}
	"anima-password-policy-is-declared-in-the-realm-and-tested": {
		"title": "Anima password policy is declared in the realm and tested."
		"scf":   []
		"applies": {
			"component": "product"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "animaPasswordPolicyIsDeclaredInTheRealmAndTested"
			"todo":        "mise … Test: fitness-function (proposed): realm test setting a 64-character password; until anima exists, …"
		}
		"params": {}
	}
	"anima-password-screens-pass-the-acceptance-tests": {
		"title": "Anima password screens pass the acceptance tests."
		"scf":   []
		"applies": {
			"component": "product"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "animaPasswordScreensPassTheAcceptanceTests"
					"todo":        "Playwright Test: fitness-function (proposed): Playwright test pasting into the anima login password field and checking autocomplete; until anima …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "animaPasswordScreensPassTheAcceptanceTests"
					"todo":        "Playwright Test: fitness-function (proposed): Playwright test pasting into the anima login password field and checking autocomplete; until anima …"
				},
			]
		}
		"params": {}
	}
	"any-component-is-released-on-demand-from-its-green-ref": {
		"title": "Any component can be released on demand from its green ref, safely and repeatably"
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "anyComponentIsReleasedOnDemandFromItsGreenRef"
					"todo":        "The skill and promote.yml exist, so release on demand is documented and wired. Make it checkable: add a fitness function that every released component has a promote.yml run in the last 30 days (release-please-config.json lists the components), and carry SLSA L3 provenance and the CRA 5-year support period into the same requirement. Official text: continuous delivery is the ability to release changes of all kinds on demand quickly, safely and sustainably (https://dora.dev/capabilities/continuous-delivery/). Verify: manual: monthly confirmation that a release via promote.yml worked end to end; proposed automated check on promote.yml run …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "anyComponentIsReleasedOnDemandFromItsGreenRef"
					"todo":        "The skill and promote.yml exist, so release on demand is documented and wired. Make it checkable: add a fitness function that every released component has a promote.yml run in the last 30 days (release-please-config.json lists the components), and carry SLSA L3 provenance and the CRA 5-year support period into the same requirement. Official text: continuous delivery is the ability to release changes of all kinds on demand quickly, safely and sustainably (https://dora.dev/capabilities/continuous-delivery/). Verify: manual: monthly confirmation that a release via promote.yml worked end to end; proposed automated check on promote.yml run …"
				},
			]
		}
		"params": {}
	}
	"apply-only-from-main-after-approval": {
		"title": "Apply only from main after approval."
		"scf":   []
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
					"requirement": "applyOnlyFromMainAfterApproval"
					"todo":        "manual review with a dated work … Test: auto: existing requirements (apply-only-from-main-after-approval, pipeline-least-privilege); manual: quarterly review of …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "applyOnlyFromMainAfterApproval"
					"todo":        "manual review with a dated work … Test: auto: existing requirements (apply-only-from-main-after-approval, pipeline-least-privilege); manual: quarterly review of …"
				},
			]
		}
		"params": {}
	}
	"authentication-authorisation-denials-security-events-and-errors-are-logged": {
		"title": "Authentication authorisation denials security events and errors are logged."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "authenticationAuthorisationDenialsSecurityEventsAndErrorsAreLogged"
					"todo":        "vitest | services/build-cache/tests, … Test: proposed: vitest in services/build-cache/tests and services/status/tests that a 401/403 emits an authz_denied …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "authenticationAuthorisationDenialsSecurityEventsAndErrorsAreLogged"
					"todo":        "vitest | services/build-cache/tests, … Test: proposed: vitest in services/build-cache/tests and services/status/tests that a 401/403 emits an authz_denied …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "authenticationAuthorisationDenialsSecurityEventsAndErrorsAreLogged"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"backend-calls-use-individual-short-lived-identities-and-never-a-default-credential": {
		"title": "Backend calls use individual short lived identities and never a default credential."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "private-monorepo"
				},
				{
					"component": "product"
				},
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "backendCallsUseIndividualShortLivedIdentitiesAndNeverADefaultCredential"
			"todo":        "mise task; gitleaks | … Test: new fitness check (mise task) scanning .github/workflows and services/*/wrangler.jsonc for static API keys; manual: review at …"
		}
		"params": {}
	}
	"biometrics-are-never-the-sole-authentication-factor": {
		"title": "Biometrics are only ever a secondary factor next to possession or knowledge"
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "organization"
				},
				{
					"component": "product"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "biometricsAreNeverTheSoleAuthenticationFactor"
			"todo":        "Passkeys unlock on-device with biometrics but the biometric never reaches us and the passkey is the possession factor, which satisfies the intent. Record this in the authentication policy and, for anima, forbid a biometric-only login in the Keycloak flow (WebAuthn user verification as second element of a possession factor, never an alone factor). Verify: manual: review of the authentication policy and the Keycloak flow at each anima design …"
		}
		"params": {}
	}
	"blameless-practice-is-written-before-a-second-person-joins": {
		"title": "Blameless, high-trust practice is written for the day the organization has more than one person"
		"scf":   []
		"applies": {
			"component": "organization"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "blamelessPracticeIsWrittenBeforeASecondPersonJoins"
			"todo":        "This is a culture of trust and information flow defined by the Westrum typology; for a one-person organization it has no direct measure. Declare it as an exception with the reason in dora.toml (no team to survey), and write a short blameless-postmortem policy (postmortems/ and the incident skill exist) to be revisited when a second person or contractor joins. Do not build a survey process now. Verify: manual: founder re-evaluates on the day a second person joins (recorded as a due-date record)"
		}
		"params": {}
	}
	"browser-message-handlers-validate-origin-and-shape": {
		"title": "Browser message handlers validate origin and shape."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "browserMessageHandlersValidateOriginAndShape"
					"todo":        "Semgrep Test: proposed: Semgrep rule for message listeners without an origin check, run by the shared CI workflow over www/, services/ and …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "browserMessageHandlersValidateOriginAndShape"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"browser-storage-of-our-sites-holds-no-sensitive-data": {
		"title": "Browser storage of our sites holds no sensitive data."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "browserStorageOfOurSitesHoldsNoSensitiveData"
					"todo":        "manual review with a dated work record | … Test: fitness-function: extend www/tests/privacy.test.mjs into a shared storage-inspecting check over every site build (proposed)"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "browserStorageOfOurSitesHoldsNoSensitiveData"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"build-files-not-public": {
		"title": "Build files not public."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "private-monorepo"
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
					"requirement": "buildFilesNotPublic"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "buildFilesNotPublic"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"built-site-output-has-no-gesture-motion-timing-or-shortcut-barrier": {
		"title": "Built site output has no gesture motion timing or shortcut barrier."
		"scf":   []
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
					"planned":     "test"
					"requirement": "builtSiteOutputHasNoGestureMotionTimingOrShortcutBarrier"
					"todo":        "Playwright; ESLint | … Test: fitness-function: proposed grep check for devicemotion/deviceorientation in built …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "builtSiteOutputHasNoGestureMotionTimingOrShortcutBarrier"
					"todo":        "Playwright; ESLint | … Test: fitness-function: proposed grep check for devicemotion/deviceorientation in built …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "builtSiteOutputHasNoGestureMotionTimingOrShortcutBarrier"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"change-fail-rate-is-measured-over-deployments": {
		"title": "Change fail rate is the share of deployments needing rollback or hotfix, measured weekly"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "changeFailRateIsMeasuredOverDeployments"
			"todo":        "Compute change fail rate as deployments followed by a rollback (services/sites rollback action) or a hotfix pull request within 24h, over deployments, from the same deploy-run data as DORA-M2; keep the problem-report link as a second indicator. Verify: existing auto:metrics:report; proposed: fixture test with a deploy followed by a …"
		}
		"params": {}
	}
	"change-lead-time-is-measured-to-production-and-recorded-weekly": {
		"title": "Change lead time from commit to production is measured every week and kept in an append-only series"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "changeLeadTimeIsMeasuredToProductionAndRecordedWeekly"
			"todo":        "Redefine change lead time in metrics_report.py as first commit of a pull request to the completed deploy run (deploy-sites.yml, apply.yml, release publish) read from the GitHub Actions API, bump DEFINITION_VERSION, then enable the metrics-series.yml schedule (disabled today, workflow_dispatch only) so architecture/metrics/series.csv (header only today) gets weekly lines; add a SysML requirement stating the measure stops at production. Verify: existing auto:metrics:report (shared/mise.toml task metrics:report) plus shared/tests/test_metrics.py; proposed: metrics:series-check fails if the last week is missing from …"
		}
		"params": {}
	}
	"check-task-scans-history-for-committed-secrets": {
		"title": "Check task scans history for committed secrets."
		"scf": [
			"CRY-05",
			"IAC-01",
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
					"requirement": "checkTaskScansHistoryForCommittedSecrets"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "checkTaskScansHistoryForCommittedSecrets"
					"todo":        "gitleaks; … Test: auto:secrets:check plus proposed per-service malformed-input …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "checkTaskScansHistoryForCommittedSecrets"
					"todo":        "gitleaks; … Test: auto:secrets:check plus proposed per-service malformed-input …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "checkTaskScansHistoryForCommittedSecrets"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"client-side-assets-are-self-hosted-or-integrity-checked-and-sensitive-data-reaches-only": {
		"title": "Client side assets are self hosted or integrity checked and sensitive data reaches only declared hosts."
		"scf":   []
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
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "clientSideAssetsAreSelfHostedOrIntegrityCheckedAndSensitiveDataReachesOnly"
					"todo":        "Semgrep | www/tests/site-files.test.mjs, … Test: existing: www/tests/delivery.test.mjs CSP test; proposed: shared check that fails on external script or link tags without …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "clientSideAssetsAreSelfHostedOrIntegrityCheckedAndSensitiveDataReachesOnly"
					"todo":        "Semgrep | www/tests/site-files.test.mjs, … Test: existing: www/tests/delivery.test.mjs CSP test; proposed: shared check that fails on external script or link tags without …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "clientSideAssetsAreSelfHostedOrIntegrityCheckedAndSensitiveDataReachesOnly"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"client-site-files-are-transferred-only-over-encrypted-channels": {
		"title": "Client site files are transferred only over encrypted channels."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "client-site"
				},
				{
					"fact": "runs-wordpress"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "clientSiteFilesAreTransferredOnlyOverEncryptedChannels"
					"todo":        "mise … Test: manual: at each client review, confirm in the host panel that plain FTP is disabled. Automated part: a mise task that greps …"
				},
				{
					"kind":        "by-hand"
					"entry":       "shared hosting at Hostinger of client sites, left to expire"
					"attestation": "client-site-files-travel-only-over-sftp-or-ssh"
				},
			]
		}
		"params": {}
	}
	"client-site-logs-and-administrative-actions-are-recorded-and-reviewed": {
		"title": "Client site logs and administrative actions are recorded and reviewed."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "client-site"
				},
				{
					"fact": "runs-wordpress"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "clientSiteLogsAndAdministrativeActionsAreRecordedAndReviewed"
			"todo":        "manual review with a dated work … Test: manual: monthly, read the host error log and Cloudflare analytics for each client WordPress site and note anomalies in the …"
		}
		"params": {}
	}
	"client-wordpress-administrators-have-personal-names-generated-passwords-and-two-step-sign": {
		"title": "Client wordpress administrators have personal names generated passwords and two step sign in."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "client-site"
				},
				{
					"fact": "runs-wordpress"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "clientWordpressAdministratorsHavePersonalNamesGeneratedPasswordsAndTwoStepSign"
			"todo":        "manual review with a dated work … Test: manual: once per client site per year, run wp user list over the host's SSH and record the result in the engagement …"
		}
		"params": {}
	}
	"client-wordpress-file-permissions-follow-the-least-write-scheme": {
		"title": "Client wordpress file permissions follow the least write scheme."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "client-site"
				},
				{
					"fact": "runs-wordpress"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "clientWordpressFilePermissionsFollowTheLeastWriteScheme"
					"todo":        "mise … Test: manual: SSH find over wp-admin for group/other write bits, …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "clientWordpressFilePermissionsFollowTheLeastWriteScheme"
					"todo":        "mise … Test: manual: SSH find over wp-admin for group/other write bits, …"
				},
			]
		}
		"params": {}
	}
	"client-wordpress-sites-are-monitored-for-file-changes-defacement-and-malware": {
		"title": "Client wordpress sites are monitored for file changes defacement and malware."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "client-site"
				},
				{
					"fact": "runs-wordpress"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "clientWordpressSitesAreMonitoredForFileChangesDefacementAndMalware"
			"todo":        "WP-CLI; scheduled … Test: proposed: scheduled workflow `wp-external-scan` (scanner lookup and marker-string check per WordPress client domain); a red run …"
		}
		"params": {}
	}
	"cloud-audit-log-is-kept-four-hundred-days-in-europe": {
		"title": "Cloud audit log is kept four hundred days in europe."
		"scf":   []
		"applies": {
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
					"requirement": "cloudAuditLogIsKeptFourHundredDaysInEurope"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "cloudAuditLogIsKeptFourHundredDaysInEurope"
					"todo":        "manual review with a dated work … Test: auto: existing fitness functions of the audit-log requirements (commit trigger) plus the scheduled audit-log.yml run; proposed: …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "cloudAuditLogIsKeptFourHundredDaysInEurope"
					"todo":        "manual review with a dated work … Test: auto: existing fitness functions of the audit-log requirements (commit trigger) plus the scheduled audit-log.yml run; proposed: …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "cloudAuditLogIsKeptFourHundredDaysInEurope"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"code-based-authentication-attempts-are-rate-limited": {
		"title": "Code-based authentication attempts are rate limited against brute force"
		"scf":   []
		"applies": {
			"component": "product"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "codeBasedAuthenticationAttemptsAreRateLimited"
			"todo":        "We run no code-based out-of-band mechanism. In anima, enable Keycloak brute-force detection (failure factor, wait increase) and Cloudflare rate-limiting rules in front of the login endpoint, with codes of at least 64 bits of entropy; record the limits in a requirement tested against a staging realm. Google Workspace already rate limits for the organization. Verify: manual: at anima design review; later an automated test that exceeds the limit and expects lockout (HTTP 429)"
		}
		"params": {}
	}
	"code-linted": {
		"title": "Code linted."
		"scf":   []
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
					"requirement": "codeLinted"
				},
				{
					"kind":        "test"
					"requirement": "typedCodeAndCueAreCheckedAtTheCommitMoment"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "codeLinted"
					"todo":        "The same shown for the private monorepo and the client sites, whose checks the public monorepo cannot see: a check there with its failing companion, linked here by a private record."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "codeLinted"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"components-are-versioned-independently": {
		"title": "Components are versioned independently."
		"scf":   []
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
					"requirement": "componentsAreVersionedIndependently"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "componentsAreVersionedIndependently"
					"todo":        "mise … Test: auto: test of requirement components-are-versioned-independently (extend to check the tags of the published releases are unique …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "componentsAreVersionedIndependently"
					"todo":        "mise … Test: auto: test of requirement components-are-versioned-independently (extend to check the tags of the published releases are unique …"
				},
			]
		}
		"params": {}
	}
	"consent-and-new-sessions-need-an-explicit-user-action": {
		"title": "Consent and new sessions need an explicit user action."
		"scf":   []
		"applies": {
			"any": [
				{
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				},
				{
					"component": "product"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "consentAndNewSessionsNeedAnExplicitUserAction"
					"todo":        "Playwright Test: proposed: jq check over the realm export (consentRequired true for every client not on the first-party list) in anima …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "consentAndNewSessionsNeedAnExplicitUserAction"
					"todo":        "Playwright Test: proposed: jq check over the realm export (consentRequired true for every client not on the first-party list) in anima …"
				},
			]
		}
		"params": {}
	}
	"cost-and-status-alerts-become-work-records": {
		"title": "Cost and status alerts become work records."
		"scf":   []
		"applies": {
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
					"requirement": "costAndStatusAlertsBecomeWorkRecords"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "costAndStatusAlertsBecomeWorkRecords"
					"todo":        "mise task; vitest; Healthchecks; scheduled workflow | services/*/wrangler.jsonc, … Test: auto: unit test of the audit-log reader's anomaly rule; manual: weekly look at the status page and work …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "costAndStatusAlertsBecomeWorkRecords"
					"todo":        "mise task; vitest; Healthchecks; scheduled workflow | services/*/wrangler.jsonc, … Test: auto: unit test of the audit-log reader's anomaly rule; manual: weekly look at the status page and work …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "costAndStatusAlertsBecomeWorkRecords"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"cost-data-adapters-declare-the-focus-version-they-produce": {
		"title": "Cost data adapters declare the focus version they produce."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "costDataAdaptersDeclareTheFocusVersionTheyProduce"
			"todo":        "mise … Test: manual: while no cost port exists, confirm quarterly that none was added; once it exists, an automated test in the adapter's …"
		}
		"params": {}
	}
	"credentials-rotate": {
		"title": "Credentials rotate."
		"scf":   []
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
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "credentialsRotate"
					"todo":        "mise task; gitleaks; scheduled workflow | infrastructure/tests/repository, … Test: mise task secrets/check (gitleaks) plus a new test that no component embeds a credential literal; manual: yearly review of the …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "credentialsRotate"
					"todo":        "mise task; gitleaks; scheduled workflow | infrastructure/tests/repository, … Test: mise task secrets/check (gitleaks) plus a new test that no component embeds a credential literal; manual: yearly review of the …"
				},
			]
		}
		"params": {}
	}
	"csp-violations-are-reported-to-an-eu-endpoint": {
		"title": "Csp violations are reported to an eu endpoint."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "cspViolationsAreReportedToAnEuEndpoint"
					"todo":        "manual review with a dated work record | … Test: automated: policyFaults in services/sites/src/check.js fails when a CSP of an in-scope site has no report-to/report-uri; client …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "cspViolationsAreReportedToAnEuEndpoint"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"customer-feedback-is-recorded-and-linked-to-the-work-it-changes": {
		"title": "Customer feedback is collected through a stated channel and recorded into the product backlog"
		"scf":   []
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
					"planned":     "periodic"
					"requirement": "customerFeedbackIsRecordedAndLinkedToTheWorkItChanges"
					"todo":        "Feedback is currently the founder's aggregated informal summary (stakeholders.md) and public issue forms. Write a requirement that every client site and product has a named feedback channel (issue form for products, a contact route for client sites), and that the aggregated feedback summary is a dated record at least quarterly, linked from the work it changed. Reuse the existing GitHub issue forms; adopt no survey tool. Verify: manual: founder reviews that the quarterly feedback summary record exists and cites the work it produced (quarterly, via the due-dates mechanism)"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "customerFeedbackIsRecordedAndLinkedToTheWorkItChanges"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"dangerous-functionality-and-components-are-documented-and-isolated": {
		"title": "Dangerous functionality and components are documented and isolated."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "dangerousFunctionalityAndComponentsAreDocumentedAndIsolated"
					"todo":        "Semgrep | shared/mise-tasks, … Test: proposed: Semgrep rule set for dangerous sinks run in .github/workflows/ci.yml, compared to the documented …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "dangerousFunctionalityAndComponentsAreDocumentedAndIsolated"
					"todo":        "Semgrep | shared/mise-tasks, … Test: proposed: Semgrep rule set for dangerous sinks run in .github/workflows/ci.yml, compared to the documented …"
				},
			]
		}
		"params": {}
	}
	"deployment-frequency-counts-production-deployments": {
		"title": "Deployment frequency counts real production deployments per week for every deployable"
		"scf":   []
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
			"requirement": "deploymentFrequencyCountsProductionDeployments"
			"todo":        "Count successful runs of deploy-sites.yml, deploy-status.yml, deploy-build-cache.yml and apply.yml (Actions API, conclusion success on main) in metrics_report.py instead of merges, per component; extend to the private monorepo client-site workflows, reporting by counts only so no client name enters the public series. Verify: existing auto:metrics:report; proposed: test in shared/tests/test_metrics.py that deployments equal successful deploy runs on a …"
		}
		"params": {}
	}
	"deployment-rework-rate-follows-the-dora-definition": {
		"title": "Deployment rework rate counts unplanned incident-driven deployments over all deployments"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "deploymentReworkRateFollowsTheDoraDefinition"
			"todo":        "Rename the current work-item measure (for example rework of work items) and add a true deployment rework rate: deployments of a hotfix or rollback opened as response to an incident record, over all deployments, from deploy runs and incident records; bump DEFINITION_VERSION in metrics_report.py. Verify: existing auto:metrics:report; proposed: fixture test distinguishing planned from incident-driven …"
		}
		"params": {}
	}
	"deploys-verify-the-provenance-of-what-they-deploy": {
		"title": "Deploys verify the provenance of what they deploy."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "deploysVerifyTheProvenanceOfWhatTheyDeploy"
			"todo":        "gh attestation | … Test: fitness-function: proposed test in shared/tests/test_workflow_guards.py asserting a 'gh attestation verify' step precedes every …"
		}
		"params": {}
	}
	"each-token-of-the-edge-provider-holds-only-what-its-job-needs": {
		"title": "Each token of the edge provider holds only what its job needs."
		"scf":   []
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
					"requirement": "eachTokenOfTheEdgeProviderHoldsOnlyWhatItsJobNeeds"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "eachTokenOfTheEdgeProviderHoldsOnlyWhatItsJobNeeds"
					"todo":        "drift.yml Test: auto:workflows:check for CI permissions; proposed: tofu plan test in infrastructure/ on the token permission list; existing …"
				},
			]
		}
		"params": {}
	}
	"earned-achievements-are-linked-from-the-readme": {
		"title": "Earned achievements are linked from the readme."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "earnedAchievementsAreLinkedFromTheReadme"
			"todo":        "manual review with a dated work … Test: auto: proposed grep check in check.yml that README.md contains the bestpractices.dev project URL once the badge id is recorded …"
		}
		"params": {}
	}
	"every-administrative-account-signs-in-with-a-passkey-or-a-second-factor": {
		"title": "Every administrative account of the organization signs in with a passkey or a second factor."
		"scf":   []
		"applies": {
			"any": [
				{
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
							"detected": "oauth-or-oidc"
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
					"kind": "attestation"
					"attestation": "every-console-of-ours-asks-a-second-factor"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "attestation"
						"requirement": "clientWordpressAdministratorsHavePersonalNamesGeneratedPasswordsAndTwoStepSign"
						"todo":        "Two-step sign-in on the WordPress administrators of the client sites: not now (the founder, 2026-12-10)."
					}
				},
			]
		}
		"params": {}
	}
	"every-administrator-signs-in-through-one-identity-provider": {
		"title": "Every administrator signs in to every console of the organization through one identity provider, Google Workspace, and every admin surface of ours sits behind access."
		"scf":   []
		"applies": {
			"any": [
				{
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
							"detected": "oauth-or-oidc"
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
					"kind": "attestation"
					"attestation": "every-console-of-ours-asks-a-second-factor"
				},
				{
					"kind": "pending"
					"planned": "test"
					"requirement": "googleCloudGrantsRolesOnlyToAccountsOfTheWorkspaceDirectory"
					"todo": "Google Cloud: its consoles are entered with the Workspace account by construction, and the organization policy iam.allowedPolicyMemberDomains already refuses a role to an account of another directory (infrastructure/organization/tests/organization.tftest.hcl, run roles_only_to_accounts_of_known_directories). Test: give that run a requirement of the model and a failing companion (a plan with the list open); then this part is test evidence."
				},
				{
					"kind": "pending"
					"planned": "test"
					"requirement": "cloudflareDashboardSignInGoesThroughTheWorkspace"
					"todo": "Cloudflare: dashboard single sign-on is free on every plan since 2025-09-25 and takes an identity provider of Cloudflare Zero Trust, Google Workspace among them; it needs the email domain verified by a TXT record, and while the connector is on no password sign-in is left. The connector has no OpenTofu resource, so it is configured through the API as an entry of infrastructure/configured-by-hand.yaml. Test: a weekly read-only GET of /accounts/{account_id}/sso_connectors that fails when the connector of the company domain is missing or disabled."
				},
				{
					"kind": "pending"
					"planned": "test"
					"requirement": "githubOrganizationRequiresASecondFactor"
					"todo": "GitHub: single sign-on of an organization through SAML needs GitHub Enterprise Cloud, and the organization is on the Team plan. Proposed to the founder, not accepted: an exception for this part, with a passkey on every member as the compensating control. Test of the compensating control: a scheduled read of GET /orgs/{org} that fails when two_factor_requirement_enabled is false."
				},
				{
					"kind": "pending"
					"planned": "by-hand"
					"requirement": "hostingerSignInIsLinkedToTheWorkspace"
					"todo": "Hostinger: Google can be linked as a social sign-in of the account, but nothing lets the account require it, so the password stays. Proposed to the founder, not accepted: link the Workspace account, and an exception for what Hostinger cannot enforce, with a passkey or second factor on the account as the compensating control."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "attestation"
						"requirement": "clientWordpressAdministratorsHavePersonalNamesGeneratedPasswordsAndTwoStepSign"
						"todo":        "Two-step sign-in on the WordPress administrators of the client sites: not now (the founder, 2026-12-10)."
					}
				},
			]
		}
		"params": {}
	}
	"every-application-has-its-own-hostname": {
		"title": "Every application has its own hostname."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyApplicationHasItsOwnHostname"
					"todo":        "manual review with a dated work record | … Test: automated: a hostname-uniqueness check in services/sites (one site per host) plus manual review when anima adds an …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyApplicationHasItsOwnHostname"
					"todo":        "manual review with a dated work record | … Test: automated: a hostname-uniqueness check in services/sites (one site per host) plus manual review when anima adds an …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyApplicationHasItsOwnHostname"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-asset-and-data-set-is-inventoried-and-classified-with-handling-rules": {
		"title": "Every asset and data set is inventoried and classified with handling rules."
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyAssetAndDataSetIsInventoriedAndClassifiedWithHandlingRules"
					"todo":        "mise task | shared/mise-tasks/schemas, … Test: proposed: the A.5.9 register check fails on a row without a valid level; manual: annual review of the …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyAssetAndDataSetIsInventoriedAndClassifiedWithHandlingRules"
					"todo":        "mise task | shared/mise-tasks/schemas, … Test: proposed: the A.5.9 register check fails on a row without a valid level; manual: annual review of the …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyAssetAndDataSetIsInventoriedAndClassifiedWithHandlingRules"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-authentication-path-of-anima-is-declared-strong-and-resists-abuse": {
		"title": "Every authentication path of anima is declared strong and resists abuse."
		"scf":   []
		"applies": {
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
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyAuthenticationPathOfAnimaIsDeclaredStrongAndResistsAbuse"
					"todo":        "mise task; Playwright; gitleaks; Keycloak … Test: fitness-function (proposed): test of lockout after N failed logins; until anima exists, …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyAuthenticationPathOfAnimaIsDeclaredStrongAndResistsAbuse"
					"todo":        "mise task; Playwright; gitleaks; Keycloak … Test: fitness-function (proposed): test of lockout after N failed logins; until anima exists, …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyAuthenticationPathOfAnimaIsDeclaredStrongAndResistsAbuse"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-boundary-between-components-is-declared-and-has-a-contract-test": {
		"title": "Every boundary between components is declared and has a contract test."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "test"
					"requirement": "everyBoundaryBetweenComponentsIsDeclaredAndHasAContractTest"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyBoundaryBetweenComponentsIsDeclaredAndHasAContractTest"
					"todo":        "mise task | … Test: auto: mise run interfaces:check (existing task), extended to fail when a released component's interface description is missing …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyBoundaryBetweenComponentsIsDeclaredAndHasAContractTest"
					"todo":        "mise task | … Test: auto: mise run interfaces:check (existing task), extended to fail when a released component's interface description is missing …"
				},
			]
		}
		"params": {}
	}
	"every-change-is-integrated-and-verified-automatically-before-it-reaches-main": {
		"title": "Every change is integrated and verified automatically on every push and in the merge queue"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "test"
					"requirement": "requiredChecksRunInTheMergeQueueAndAreNeverSkipped"
				},
				{
					"kind":        "test"
					"requirement": "theRequiredCheckFailsOnAFailedOrCancelledJob"
				},
				{
					"kind":        "test"
					"requirement": "typedCodeAndCueAreCheckedAtTheCommitMoment"
				},
			]
		}
		"params": {}
	}
	"every-change-is-reviewed-by-an-independent-reviewer-before-merge": {
		"title": "Every change is reviewed by an independent reviewer before merge."
		"scf":   []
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
			"requirement": "everyChangeIsReviewedByAnIndependentReviewerBeforeMerge"
			"todo":        "mise task; Scorecard; GitHub … Test: auto: proposed check comparing the live ruleset (gh api repos/<org>/<repo>/rulesets, read-only) with the declared count in …"
		}
		"params": {}
	}
	"every-client-site-has-an-encrypted-hash-checked-backup-within-24-hours-and-a-tested": {
		"title": "Every client site has an encrypted hash checked backup within 24 hours and a tested restore."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "client-site"
				},
				{
					"fact": "runs-wordpress"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyClientSiteHasAnEncryptedHashCheckedBackupWithin24HoursAndATested"
					"todo":        "scheduled … Test: proposed: scheduled check in the backup workflow that lists R2 snapshots and fails if fewer than two dated snapshots at least 7 …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyClientSiteHasAnEncryptedHashCheckedBackupWithin24HoursAndATested"
					"todo":        "scheduled … Test: proposed: scheduled check in the backup workflow that lists R2 snapshots and fails if fewer than two dated snapshots at least 7 …"
				},
			]
		}
		"params": {}
	}
	"every-client-wordpress-core-plugin-and-theme-is-current-within-the-patch-time": {
		"title": "Every client wordpress core plugin and theme is current within the patch time."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "client-site"
				},
				{
					"fact": "runs-wordpress"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "everyClientWordpressCorePluginAndThemeIsCurrentWithinThePatchTime"
			"todo":        "mise task; WP-CLI; scheduled … Test: proposed: the wordpress:core-version-current and plugin-version checks run weekly; manual: when the host changes, confirm who …"
		}
		"params": {}
	}
	"every-codebase-is-listed-and-enforces-requirements-as-strict-as-the-primary": {
		"title": "Every codebase is listed and enforces requirements as strict as the primary."
		"scf":   []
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
			"requirement": "everyCodebaseIsListedAndEnforcesRequirementsAsStrictAsThePrimary"
			"todo":        "mise … Test: proposed: mise task in shared that compares root folders with the table in AGENTS.md; manual: founder reviews the list when a …"
		}
		"params": {}
	}
	"every-component-has-the-deploy-workflow-the-deploy-task-starts": {
		"title": "Every component has the deploy workflow the deploy task starts."
		"scf":   []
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
					"requirement": "everyComponentHasTheDeployWorkflowTheDeployTaskStarts"
				},
				{
					"kind": "parts"
					"parts": [
						{
							"kind":        "test"
							"requirement": "everyComponentHasTheDeployWorkflowTheDeployTaskStarts"
						},
						{
							"kind":        "pending"
							"planned":     "test"
							"requirement": "everyComponentHasTheDeployWorkflowTheDeployTaskStarts"
							"todo":        "The same shown for the private monorepo and the client sites, whose checks the public monorepo cannot see: a check there with its failing companion, linked here by a private record."
						},
					]
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyComponentHasTheDeployWorkflowTheDeployTaskStarts"
					"todo":        "mise task | … Test: auto:check (mise task root:check, run in .github/workflows/ci.yml)"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyComponentHasTheDeployWorkflowTheDeployTaskStarts"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-connection-is-encrypted-with-no-plaintext-fallback": {
		"title": "Every connection is encrypted with no plaintext fallback."
		"scf":   []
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
									"component": "worker"
								},
							]
						},
						{
							"detected": "websocket"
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
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyConnectionIsEncryptedWithNoPlaintextFallback"
					"todo":        "mise task | services/sites/tests/check.test.js, … Test: existing: services/sites/tests/check.test.js (extend with ws:// rejection); runs in CI for every site …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyConnectionIsEncryptedWithNoPlaintextFallback"
					"todo":        "mise task | services/sites/tests/check.test.js, … Test: existing: services/sites/tests/check.test.js (extend with ws:// rejection); runs in CI for every site …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyConnectionIsEncryptedWithNoPlaintextFallback"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-contribution-carries-a-signed-cla-by-a-required-check": {
		"title": "Every contribution carries a signed cla by a required check."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "everyContributionCarriesASignedClaByARequiredCheck"
			"todo":        "manual review with a dated work record | infrastructure/source-control/tests, … Test: proposed: a test in infrastructure/source-control/tests that fails when the CLA check is missing from the required checks of the …"
		}
		"params": {}
	}
	"every-dependency-pinned": {
		"title": "Every dependency pinned."
		"scf":   []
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
					"requirement": "everyDependencyPinned"
				},
				{
					"kind":        "test"
					"requirement": "everyInstallReadsItsLockFile"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyDependencyPinned"
					"todo":        "The same shown for the private monorepo and the client sites, whose checks the public monorepo cannot see: a check there with its failing companion, linked here by a private record."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyDependencyPinned"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-deployed-component-declares-its-expected-load-and-is-load-tested": {
		"title": "Every deployed component declares its expected load and is load tested."
		"scf":   []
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
					"planned":     "test"
					"requirement": "everyDeployedComponentDeclaresItsExpectedLoadAndIsLoadTested"
					"todo":        "mise task; … Test: proposed: mise task capacity:check that fails if a component with a deployment has no capacity note; review once a …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyDeployedComponentDeclaresItsExpectedLoadAndIsLoadTested"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-deployment-runs-from-an-approved-workflow-and-never-by-hand": {
		"title": "Every deployment of infrastructure and services is done by an automated, approved workflow, never by hand"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyDeploymentRunsFromAnApprovedWorkflowAndNeverByHand"
					"todo":        "apply.yml applies the encrypted plan approved in the same run (plan, maintainer approval, apply) and drift.yml replans daily. Keep it; add a requirement and test that Cloudflare writes happen only from workflows, and give the private monorepo client-site deployments the same plan-then-approve shape. Verify: manual: evidence files exist; proposed check: shared/requirements test that deploy workflows are the only path to Cloudflare writes, reviewed …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyDeploymentRunsFromAnApprovedWorkflowAndNeverByHand"
					"todo":        "apply.yml applies the encrypted plan approved in the same run (plan, maintainer approval, apply) and drift.yml replans daily. Keep it; add a requirement and test that Cloudflare writes happen only from workflows, and give the private monorepo client-site deployments the same plan-then-approve shape. Verify: manual: evidence files exist; proposed check: shared/requirements test that deploy workflows are the only path to Cloudflare writes, reviewed …"
				},
			]
		}
		"params": {}
	}
	"every-device-used-for-work-is-encrypted-locked-updated-and-wiped-on-disposal": {
		"title": "Every device used for work is encrypted locked updated and wiped on disposal."
		"scf":   []
		"applies": {
			"any": [
				{
					"all": [
						{
							"component": "client-site"
						},
						{
							"fact": "runs-wordpress"
						},
					]
				},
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
					"requirement": "everyDeviceUsedForWorkIsEncryptedLockedUpdatedAndWipedOnDisposal"
					"todo":        "manual review with a dated work … Test: manual: yearly review of media inventory; each disposal leaves a work record with the wipe …"
				},
				{
					"kind":        "attestation"
					"attestation": "work-devices-are-encrypted-locked-and-updated"
				},
				{
					"kind":        "attestation"
					"attestation": "a-retired-device-is-wiped"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyDeviceUsedForWorkIsEncryptedLockedUpdatedAndWipedOnDisposal"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-distributed-component-documents-what-it-is-how-to-install-and-use-it-and-its-actors": {
		"title": "Every distributed component documents what it is how to install and use it and its actors."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyDistributedComponentDocumentsWhatItIsHowToInstallAndUseItAndItsActors"
					"todo":        "manual review with a dated work record | shared/tests, … Test: proposed: a test in shared/tests that README.md has a non-empty 'What it is' section and www/src/index.njk contains the same …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyDistributedComponentDocumentsWhatItIsHowToInstallAndUseItAndItsActors"
					"todo":        "manual review with a dated work record | shared/tests, … Test: proposed: a test in shared/tests that README.md has a non-empty 'What it is' section and www/src/index.njk contains the same …"
				},
			]
		}
		"params": {}
	}
	"every-experiment-is-a-time-boxed-record-with-a-recorded-result": {
		"title": "Every experiment is a time-boxed record with a hypothesis and a recorded result"
		"scf":   []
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
			"planned":     "attestation"
			"requirement": "everyExperimentIsATimeBoxedRecordWithARecordedResult"
			"todo":        "No experiment practice was found in principles.md or elsewhere opened. Add a short requirement that an experiment is a work record with a hypothesis, a time box and a result written to learnings/, citing shared/skills/learning-cycle as the home of the result. Adopt no feature-flag tool before anima exists. Verify: manual: at the monthly review of learnings, the founder checks that every record tagged experiment has a result (due-date record, monthly)"
		}
		"params": {}
	}
	"every-external-service-is-registered-with-its-limits-failure-plan-and-exit-route": {
		"title": "Every external service is registered with its limits failure plan and exit route."
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyExternalServiceIsRegisteredWithItsLimitsFailurePlanAndExitRoute"
					"todo":        "mise task; Semgrep | … Test: auto (proposed): test that every provider in versions.tf appears in the register; manual: yearly review of supplier terms and …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyExternalServiceIsRegisteredWithItsLimitsFailurePlanAndExitRoute"
					"todo":        "mise task; Semgrep | … Test: auto (proposed): test that every provider in versions.tf appears in the register; manual: yearly review of supplier terms and …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyExternalServiceIsRegisteredWithItsLimitsFailurePlanAndExitRoute"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-file-has-type-and-cache-rule": {
		"title": "Every file has type and cache rule."
		"scf":   []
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
									"component": "worker"
								},
							]
						},
						{
							"detected": "file-upload"
						},
					]
				},
				{
					"component": "client-site"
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
					"requirement": "everyFileHasTypeAndCacheRule"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyFileHasTypeAndCacheRule"
					"todo":        "manual review with a dated work record | … Test: existing: services/sites/tests/sites.test.js (test_every_file_has_type_and_cache_rule); proposed: broaden the charset assertion …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyFileHasTypeAndCacheRule"
					"todo":        "manual review with a dated work record | … Test: existing: services/sites/tests/sites.test.js (test_every_file_has_type_and_cache_rule); proposed: broaden the charset assertion …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyFileHasTypeAndCacheRule"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-identity-is-registered-with-an-owner-and-issued-through-one-provider": {
		"title": "Every identity is registered with an owner and issued through one provider."
		"scf":   []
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
					"requirement": "everyIdentityIsRegisteredWithAnOwnerAndIssuedThroughOneProvider"
					"todo":        "manual review with a dated work … Test: proposed: extend inventory:show generator to fail on an account without owner/purpose/exception flag; manual: quarterly check in …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyIdentityIsRegisteredWithAnOwnerAndIssuedThroughOneProvider"
					"todo":        "manual review with a dated work … Test: proposed: extend inventory:show generator to fail on an account without owner/purpose/exception flag; manual: quarterly check in …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyIdentityIsRegisteredWithAnOwnerAndIssuedThroughOneProvider"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-input-of-a-service-is-validated-against-its-declared-allowlist-schema": {
		"title": "Every input of a service is validated against its declared allowlist schema."
		"scf":   []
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
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyInputOfAServiceIsValidatedAgainstItsDeclaredAllowlistSchema"
					"todo":        "mise task; vitest; CodeQL; ESLint | … Test: automated: CodeQL (codeql.yml) plus proposed vitest case with a __proto__ …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyInputOfAServiceIsValidatedAgainstItsDeclaredAllowlistSchema"
					"todo":        "mise task; vitest; CodeQL; ESLint | … Test: automated: CodeQL (codeql.yml) plus proposed vitest case with a __proto__ …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyInputOfAServiceIsValidatedAgainstItsDeclaredAllowlistSchema"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-kept-record-and-data-class-has-a-retention-and-a-protected-copy": {
		"title": "Every kept record and data class has a retention and a protected copy."
		"scf":   []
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
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyKeptRecordAndDataClassHasARetentionAndAProtectedCopy"
					"todo":        "mise task; conftest | … Test: fitness-function: conftest policy over infrastructure/*.tf failing when a bucket lacks a lifecycle or retention rule (proposed)"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyKeptRecordAndDataClassHasARetentionAndAProtectedCopy"
					"todo":        "mise task; conftest | … Test: fitness-function: conftest policy over infrastructure/*.tf failing when a bucket lacks a lifecycle or retention rule (proposed)"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyKeptRecordAndDataClassHasARetentionAndAProtectedCopy"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-language-in-the-repositories-has-a-named-style-guide": {
		"title": "Every language in the repositories has a named style guide."
		"scf":   []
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
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyLanguageInTheRepositoriesHasANamedStyleGuide"
					"todo":        "manual review with a dated work … Test: manual: CONTRIBUTING.md names a guide for each language found in the repo, reviewed when a language is added; the enforcement is …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyLanguageInTheRepositoriesHasANamedStyleGuide"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-mail-domain-publishes-spf-dkim-and-an-enforcing-dmarc-policy": {
		"title": "Every mail domain publishes spf dkim and an enforcing dmarc policy."
		"scf":   []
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
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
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
							"fact": "receives-mail-on-own-domain"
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
					"requirement": "everyMailDomainPublishesSpfDkimAndAnEnforcingDmarcPolicy"
					"todo":        "mise task; tofu test; checkdmarc | … Test: proposed: weekly mise task mail:check (checkdmarc) failing on missing …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyMailDomainPublishesSpfDkimAndAnEnforcingDmarcPolicy"
					"todo":        "mise task; tofu test; checkdmarc | … Test: proposed: weekly mise task mail:check (checkdmarc) failing on missing …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyMailDomainPublishesSpfDkimAndAnEnforcingDmarcPolicy"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-mail-server-of-ours-passes-the-mail-tls-scan": {
		"title": "Every mail server of ours passes the mail tls scan."
		"scf":   []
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
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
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
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				},
				{
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "receives-mail-on-own-domain"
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
					"requirement": "everyMailServerOfOursPassesTheMailTlsScan"
					"todo":        "mise task; internet.nl; … Test: proposed: weekly mise task mail:check running sslyze against each …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyMailServerOfOursPassesTheMailTlsScan"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-monthly-invoice-is-reconciled-against-declared-services": {
		"title": "Every monthly invoice is reconciled against the declared services"
		"scf":   []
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
					"kind":        "attestation"
					"attestation": "the-invoices-are-reconciled-every-month"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyMonthlyInvoiceIsReconciledAgainstDeclaredServices"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-operated-component-has-a-tested-runbook": {
		"title": "Every operated component has a tested runbook."
		"scf":   []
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
					"requirement": "everyOperatedComponentHasATestedRunbook"
					"todo":        "mise task; scheduled … Test: proposed: mise task runbooks:check (each deployed component links a failure-modes runbook); manual: review …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyOperatedComponentHasATestedRunbook"
					"todo":        "mise task; scheduled … Test: proposed: mise task runbooks:check (each deployed component links a failure-modes runbook); manual: review …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyOperatedComponentHasATestedRunbook"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-outbound-call-has-a-timeout-bounded-retries-and-length-limits": {
		"title": "Every outbound call has a timeout bounded retries and length limits."
		"scf":   []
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
			"kind":        "pending"
			"planned":     "test"
			"requirement": "everyOutboundCallHasATimeoutBoundedRetriesAndLengthLimits"
			"todo":        "vitest; Semgrep; … Test: unit tests per service asserting timeout and retry settings; ESLint rule rejecting fetch without a …"
		}
		"params": {}
	}
	"every-paid-service-has-a-declared-monthly-cap": {
		"title": "Every paid service has a written cap and an alert that opens a work record"
		"scf":   []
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
					"requirement": "everyPaidServiceHasADeclaredMonthlyCap"
					"todo":        "Write one short English cost policy under shared/policy/ (one per ISO 27001 theme style) stating the EUR 50/month ceiling, the guardrails already in code (google_billing_budget at 50%/100%/forecast in spending.tf, GitHub spending limit zero) and the cost risks in the architecture/risks/ ISO 27005 register. Add requirement 'every paid service has a declared monthly cap' with a test that scans infrastructure/*.tf for budget/limit resources plus a manual list of Cloudflare and SaaS plans. Map this item to it. Verify: manual: monthly, founder confirms the policy lists every paid service and its cap; plus existing infrastructure/bootstrap/tests/bootstrap.tftest.hcl (spending_is_reported_to_every_contact) for the budget …"
				},
				{
					"kind":        "attestation"
					"attestation": "every-paid-service-has-a-cap-at-its-provider"
				},
			]
		}
		"params": {}
	}
	"every-paid-subscription-is-inventoried-and-its-plan-reviewed-yearly": {
		"title": "Every paid subscription is inventoried and its plan reviewed yearly."
		"scf":   []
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
					"requirement": "everyPaidSubscriptionIsInventoriedAndItsPlanReviewedYearly"
					"todo":        "manual review with a dated work record | … Test: proposed: mise inventory check failing when an [accounts] entry lacks cost and renewal …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyPaidSubscriptionIsInventoriedAndItsPlanReviewedYearly"
					"todo":        "manual review with a dated work record | … Test: proposed: mise inventory check failing when an [accounts] entry lacks cost and renewal …"
				},
			]
		}
		"params": {}
	}
	"every-processing-of-personal-data-has-a-record-a-basis-and-a-dpa": {
		"title": "Every processing of personal data has a record a basis and a dpa."
		"scf":   []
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
				},
				{
					"all": [
						{
							"component": "organization"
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
					"requirement": "everyProcessingOfPersonalDataHasARecordABasisAndADpa"
					"todo":        "mise … Test: auto: proposed test over the Art. 30 register (legal basis present, balancing-test link where Art. 6(1)(f)); manual: review with …"
				},
				{
					"kind":        "attestation"
					"attestation": "a-record-of-processing-is-kept"
				},
				{
					"kind":        "attestation"
					"attestation": "each-client-site-has-a-processing-contract"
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
	"every-public-dynamic-endpoint-has-a-request-rate-limit": {
		"title": "Every public dynamic endpoint has a request rate limit."
		"scf":   []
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
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyPublicDynamicEndpointHasARequestRateLimit"
					"todo":        "conftest; k6 | infrastructure/edge/tests, … Test: proposed: tofu plan test in infrastructure/edge/tests asserting a rate limit ruleset exists for each Worker …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyPublicDynamicEndpointHasARequestRateLimit"
					"todo":        "conftest; k6 | infrastructure/edge/tests, … Test: proposed: tofu plan test in infrastructure/edge/tests asserting a rate limit ruleset exists for each Worker …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyPublicDynamicEndpointHasARequestRateLimit"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-public-hostname-passes-the-weekly-tls-scan": {
		"title": "Every public hostname passes the weekly tls scan."
		"scf":   []
		"applies": {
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
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyPublicHostnamePassesTheWeeklyTlsScan"
					"todo":        "ZAP; testssl.sh; internet.nl; MDN Observatory | infrastructure/doors.toml, … Test: proposed: the same internet.nl scan as the other web TLS …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyPublicHostnamePassesTheWeeklyTlsScan"
					"todo":        "ZAP; testssl.sh; internet.nl; MDN Observatory | infrastructure/doors.toml, … Test: proposed: the same internet.nl scan as the other web TLS …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyPublicHostnamePassesTheWeeklyTlsScan"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-queue-consumer-has-bounded-retries-and-a-dead-letter-queue": {
		"title": "Every queue consumer has bounded retries and a dead letter queue."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "everyQueueConsumerHasBoundedRetriesAndADeadLetterQueue"
			"todo":        "manual review with a dated work record | … Test: proposed: jq check over services/*/wrangler.jsonc that every consumer has max_retries and …"
		}
		"params": {}
	}
	"every-release-carries-a-changelog-of-functional-and-security-changes": {
		"title": "Every release carries a changelog of functional and security changes."
		"scf":   []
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
					"requirement": "everyReleaseCarriesAChangelogOfFunctionalAndSecurityChanges"
					"todo":        "manual review with a dated work … Test: auto: test of a new requirement run at the release pull request, failing when the release notes lack a '## Changelog' heading …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyReleaseCarriesAChangelogOfFunctionalAndSecurityChanges"
					"todo":        "manual review with a dated work … Test: auto: test of a new requirement run at the release pull request, failing when the release notes lack a '## Changelog' heading …"
				},
			]
		}
		"params": {}
	}
	"every-release-has-a-complete-retained-technical-file-and-declaration-of-conformity": {
		"title": "Every release has a complete retained technical file and declaration of conformity."
		"scf":   []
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
					"requirement": "everyReleaseHasACompleteRetainedTechnicalFileAndDeclarationOfConformity"
					"todo":        "mise task | shared/requirements/a-restored-backup-matches-its-manifest.sysml, … Test: proposed fitness function: mise task that fails when a product in releases/ lacks a technical-file index entry; plus manual: …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyReleaseHasACompleteRetainedTechnicalFileAndDeclarationOfConformity"
					"todo":        "mise task | shared/requirements/a-restored-backup-matches-its-manifest.sysml, … Test: proposed fitness function: mise task that fails when a product in releases/ lacks a technical-file index entry; plus manual: …"
				},
			]
		}
		"params": {}
	}
	"every-released-asset-carries-its-open-licence-text": {
		"title": "Every released asset carries its open licence text."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "everyReleasedAssetCarriesItsOpenLicenceText"
			"todo":        "mise task; … Test: proposed: mise task releases:licence-travels run in publish.yml, listing the archive/image content and failing without LICENSE; …"
		}
		"params": {}
	}
	"every-released-component-has-a-dated-security-assessment-and-threat-model": {
		"title": "Every released component has a dated security assessment and threat model."
		"scf":   []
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
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyReleasedComponentHasADatedSecurityAssessmentAndThreatModel"
					"todo":        "mise … Test: automated: every-test-verifies-requirement and workflow checks exist; add a check that every new component directory has a …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyReleasedComponentHasADatedSecurityAssessmentAndThreatModel"
					"todo":        "mise … Test: automated: every-test-verifies-requirement and workflow checks exist; add a check that every new component directory has a …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyReleasedComponentHasADatedSecurityAssessmentAndThreatModel"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-released-product-declares-a-support-period-of-five-years-and-an-upgrade-path": {
		"title": "Every released product declares a support period of five years and an upgrade path."
		"scf":   []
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
					"requirement": "everyReleasedProductDeclaresASupportPeriodOfFiveYearsAndAnUpgradePath"
					"todo":        "mise task; Scorecard; scheduled … Test: manual: SECURITY.md section reviewed at each release; auto: links:check for the …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyReleasedProductDeclaresASupportPeriodOfFiveYearsAndAnUpgradePath"
					"todo":        "mise task; Scorecard; scheduled … Test: manual: SECURITY.md section reviewed at each release; auto: links:check for the …"
				},
			]
		}
		"params": {}
	}
	"every-request-is-authorised-on-the-server-and-refused-by-default": {
		"title": "Every request is authorised on the server and refused by default."
		"scf":   []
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
					"requirement": "everyRequestIsAuthorisedOnTheServerAndRefusedByDefault"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyRequestIsAuthorisedOnTheServerAndRefusedByDefault"
					"todo":        "vitest | services/*/tests, … Test: automated: tests in services/status/tests/status.test.js (GET /config 405 exists; add Allow: POST assertion)"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyRequestIsAuthorisedOnTheServerAndRefusedByDefault"
					"todo":        "vitest | services/*/tests, … Test: automated: tests in services/status/tests/status.test.js (GET /config 405 exists; add Allow: POST assertion)"
				},
			]
		}
		"params": {}
	}
	"every-response-carries-security-headers": {
		"title": "Every response carries security headers."
		"scf":   []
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
					"requirement": "everyResponseCarriesSecurityHeaders"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyResponseCarriesSecurityHeaders"
					"todo":        "mise task; vitest; ZAP | services/sites/tests/sites.test.js, … Test: existing services/sites/tests/sites.test.js (extend); proposed post-deploy curl check per …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyResponseCarriesSecurityHeaders"
					"todo":        "mise task; vitest; ZAP | services/sites/tests/sites.test.js, … Test: existing services/sites/tests/sites.test.js (extend); proposed post-deploy curl check per …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyResponseCarriesSecurityHeaders"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-response-returns-only-its-declared-fields": {
		"title": "Every response returns only its declared fields."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyResponseReturnsOnlyItsDeclaredFields"
					"todo":        "vitest | services/sites/contracts, … Test: fitness-function: contract tests of each Worker response against a JSON schema (proposed, extends services/sites/contracts)"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyResponseReturnsOnlyItsDeclaredFields"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-schema-change-is-versioned-linted-and-applied-before-the-code": {
		"title": "Every database schema change is versioned, linted, applied automatically before the code, and restorable"
		"scf":   []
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
					"requirement": "everySchemaChangeIsVersionedLintedAndAppliedBeforeTheCode"
					"todo":        "Versioned migrations exist and deploy-status.yml applies them before the code (wrangler d1 migrations apply). The decided target is Atlas Pro declarative management of D1 schemas; no atlas config exists in the repo yet: add atlas.hcl for services/status with `atlas migrate lint` in CI, and close the open work item on backup and restore drill so RPO/RTO 24h hold. Official text: database changes are a major source of risk and delay in deployments (https://dora.dev/capabilities/database-change-management/). Verify: manual: evidence path exists; proposed auto check: atlas migrate lint in CI and a restore drill in …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everySchemaChangeIsVersionedLintedAndAppliedBeforeTheCode"
					"todo":        "Versioned migrations exist and deploy-status.yml applies them before the code (wrangler d1 migrations apply). The decided target is Atlas Pro declarative management of D1 schemas; no atlas config exists in the repo yet: add atlas.hcl for services/status with `atlas migrate lint` in CI, and close the open work item on backup and restore drill so RPO/RTO 24h hold. Official text: database changes are a major source of risk and delay in deployments (https://dora.dev/capabilities/database-change-management/). Verify: manual: evidence path exists; proposed auto check: atlas migrate lint in CI and a restore drill in …"
				},
			]
		}
		"params": {}
	}
	"every-security-policy-is-short-and-enforced-by-named-requirements": {
		"title": "Every security policy is short and enforced by named requirements."
		"scf":   []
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
					"requirement": "everySecurityPolicyIsShortAndEnforcedByNamedRequirements"
					"todo":        "mise … Test: proposed: mise task policies:check in check.yml; existing: weekly readiness …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everySecurityPolicyIsShortAndEnforcedByNamedRequirements"
					"todo":        "mise … Test: proposed: mise task policies:check in check.yml; existing: weekly readiness …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everySecurityPolicyIsShortAndEnforcedByNamedRequirements"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-served-zone-enforces-https-hsts-and-modern-tls-from-code": {
		"title": "Every served zone enforces https hsts and modern tls from code."
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyServedZoneEnforcesHttpsHstsAndModernTlsFromCode"
					"todo":        "mise task; Trivy; ZAP; tofu test | infrastructure/modules/cell/tests/cell.tftest.hcl, … Test: auto: tofu test on zone settings (proposed) plus scheduled ZAP and internet.nl/Observatory …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyServedZoneEnforcesHttpsHstsAndModernTlsFromCode"
					"todo":        "mise task; Trivy; ZAP; tofu test | infrastructure/modules/cell/tests/cell.tftest.hcl, … Test: auto: tofu test on zone settings (proposed) plus scheduled ZAP and internet.nl/Observatory …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyServedZoneEnforcesHttpsHstsAndModernTlsFromCode"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-served-zone-is-dnssec-signed": {
		"title": "Every served zone is DNSSEC-signed with the DS record published at the registrar"
		"scf":   []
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
					"planned":     "test"
					"requirement": "everyServedZoneIsDnssecSigned"
					"todo":        "The cell module manages cloudflare_zone_dnssec per zone with status from the encrypted inputs (the zone comment says the DS record is published by hand at the registrar), but the tests use dnssec = disabled and nothing forces active. Add a variable validation in modules/cell/variables.tf requiring dnssec = active for every zone of a served site, and a documented registrar DS step. Verify: proposed: tofu test assertion in infrastructure/modules/cell/tests/cell.tftest.hcl that dnssec is active, plus weekly internet.nl …"
				},
				{
					"kind":        "pending"
					"planned":     "by-hand"
					"requirement": "everyServedZoneIsDnssecSigned"
					"todo":        "The cell module manages cloudflare_zone_dnssec per zone with status from the encrypted inputs (the zone comment says the DS record is published by hand at the registrar), but the tests use dnssec = disabled and nothing forces active. Add a variable validation in modules/cell/variables.tf requiring dnssec = active for every zone of a served site, and a documented registrar DS step. Verify: proposed: tofu test assertion in infrastructure/modules/cell/tests/cell.tftest.hcl that dnssec is active, plus weekly internet.nl …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyServedZoneIsDnssecSigned"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-service-documents-and-enforces-its-business-limits": {
		"title": "Every service documents and enforces its business limits."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "product"
				},
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "everyServiceDocumentsAndEnforcesItsBusinessLimits"
			"todo":        "mise task; vitest | services/*/docs, … Test: proposed: vitest per service asserting the documented limits are rejected when exceeded (extend services/status/tests/status.test."
		}
		"params": {}
	}
	"every-service-documents-its-authorization-rules": {
		"title": "Every service documents its authorization rules."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyServiceDocumentsItsAuthorizationRules"
					"todo":        "mise task | … Test: manual: review of the authorization document with each change to an Access policy or the Worker's refusal …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyServiceDocumentsItsAuthorizationRules"
					"todo":        "mise task | … Test: manual: review of the authorization document with each change to an Access policy or the Worker's refusal …"
				},
			]
		}
		"params": {}
	}
	"every-service-has-a-declared-slo-and-is-measured-against-it": {
		"title": "Every service has a declared slo and is measured against it."
		"scf":   []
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
					"planned":     "test"
					"requirement": "everyServiceHasADeclaredSloAndIsMeasuredAgainstIt"
					"todo":        "mise task; Lighthouse CI; k6; Healthchecks | .github/workflows/site.yml, … Test: proposed fitness function: mise run requirements:check fails when a service in services/ or a site in freelance/ has no SLO …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyServiceHasADeclaredSloAndIsMeasuredAgainstIt"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change": {
		"title": "Every site passes the automated wcag 2 2 aa scan on every change."
		"scf":   []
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
									"component": "public-monorepo"
								},
							]
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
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
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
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
					"requirement": "everySitePassesTheAutomatedWcag22AaScanOnEveryChange"
					"todo":        "Playwright; axe-core; scheduled workflow | … Test: auto: lhci in .github/workflows/site.yml asserting …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everySitePassesTheAutomatedWcag22AaScanOnEveryChange"
					"todo":        "Playwright; axe-core; scheduled workflow | … Test: auto: lhci in .github/workflows/site.yml asserting …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everySitePassesTheAutomatedWcag22AaScanOnEveryChange"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests": {
		"title": "Every site passes the wcag 2 2 aa browser behaviour tests."
		"scf":   []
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
					"planned":     "test"
					"requirement": "everySitePassesTheWcag22AaBrowserBehaviourTests"
					"todo":        "Playwright; axe-core | .github/workflows/site.yml, … Test: automated proposal: Playwright test comparing accessible names of repeated components across built pages; manual review at …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everySitePassesTheWcag22AaBrowserBehaviourTests"
					"todo":        "Playwright; axe-core | .github/workflows/site.yml, … Test: automated proposal: Playwright test comparing accessible names of repeated components across built pages; manual review at …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everySitePassesTheWcag22AaBrowserBehaviourTests"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-site-passes-the-wcag-2-2-aa-manual-review-before-release": {
		"title": "Every site passes the wcag 2 2 aa manual review before release."
		"scf":   []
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
					"planned":     "test"
					"requirement": "everySitePassesTheWcag22AaManualReviewBeforeRelease"
					"todo":        "axe-core Test: manual: submit each form with invalid input at release; axe-core in lhci as …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everySitePassesTheWcag22AaManualReviewBeforeRelease"
					"todo":        "axe-core Test: manual: submit each form with invalid input at release; axe-core in lhci as …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everySitePassesTheWcag22AaManualReviewBeforeRelease"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-site-publishes-a-current-accessibility-statement-with-a-reachable-support-channel": {
		"title": "Every site publishes a current accessibility statement with a reachable support channel."
		"scf":   []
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
									"component": "public-monorepo"
								},
							]
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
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
									"component": "private-monorepo"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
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
					"requirement": "everySitePublishesACurrentAccessibilityStatementWithAReachableSupportChannel"
					"todo":        "manual review with a dated work record | www/tests/site-files.test.mjs, … Test: proposed: extend www/tests/site-files.test.mjs to assert the accessibility page names a contact and an alternative accessible …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everySitePublishesACurrentAccessibilityStatementWithAReachableSupportChannel"
					"todo":        "manual review with a dated work record | www/tests/site-files.test.mjs, … Test: proposed: extend www/tests/site-files.test.mjs to assert the accessibility page names a contact and an alternative accessible …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everySitePublishesACurrentAccessibilityStatementWithAReachableSupportChannel"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-version-tag-is-signed-and-verifiable": {
		"title": "Every version tag is signed and verifiable."
		"scf":   []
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
			"requirement": "everyVersionTagIsSignedAndVerifiable"
			"todo":        "GitHub API | … Test: promotion step (shared/tests/test_promote.py covers promote) checking verification.verified on the new tag via the GitHub API; …"
		}
		"params": {}
	}
	"every-zone-is-dnssec-signed-and-restricts-certificate-issuance": {
		"title": "Every zone is dnssec signed and restricts certificate issuance."
		"scf":   []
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
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				},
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
					"planned":     "test"
					"requirement": "everyZoneIsDnssecSignedAndRestrictsCertificateIssuance"
					"todo":        "mise task; tofu test; internet.nl | … Test: proposed: mise task dns:mail-check (delv of every MX target)"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyZoneIsDnssecSignedAndRestrictsCertificateIssuance"
					"todo":        "mise task; tofu test; internet.nl | … Test: proposed: mise task dns:mail-check (delv of every MX target)"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyZoneIsDnssecSignedAndRestrictsCertificateIssuance"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"everyone-with-access-completes-a-security-awareness-refresh-each-year": {
		"title": "Everyone with access completes a security awareness refresh each year."
		"scf":   []
		"applies": {
			"component": "organization"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "everyoneWithAccessCompletesASecurityAwarenessRefreshEachYear"
			"todo":        "manual review with a dated work … Test: proposed: yearly deadlines.yaml entry 'security-awareness-refresh' scanned by due_scan.py (opens the record 30 and 7 days …"
		}
		"params": {}
	}
	"everything-needed-to-rebuild-is-in-version-control": {
		"title": "Everything needed to rebuild an environment is versioned and reaches main only by pull request"
		"scf":   []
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
					"planned":     "periodic"
					"requirement": "everythingNeededToRebuildIsInVersionControl"
					"todo":        "Add a quarterly inventory check that every deployed system (each client site, Cloudflare and OpenTofu config, WordPress export or config) has its source or config in one of the two monorepos; WordPress content itself is the known gap, so close it with a scheduled export of each retained WordPress site into the private monorepo or the encrypted R2 backup, then mark met. Verify: manual: once a quarter list every deployed system and confirm its source or config is in a monorepo; existing CI required job covers commit signing and PR …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everythingNeededToRebuildIsInVersionControl"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"failed-deployment-recovery-time-is-measured-against-the-rto": {
		"title": "Time to recover from a failed deployment is measured against the 24h recovery objective"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "failedDeploymentRecoveryTimeIsMeasuredAgainstTheRto"
			"todo":        "Take recovery time as failed deploy run (or the incident record opened by a-failed-scheduled-run-opens-or-updates-one-work-record) to the next green deploy of the same component, so it is tied to deployments; report it per week in series.csv and set the founder threshold aligned with the RTO of 24h. Verify: existing auto:metrics:report; proposed: fixture test with a failed then green deploy …"
		}
		"params": {}
	}
	"fixed-vulnerabilities-are-published-as-advisories-with-vex-and-credit": {
		"title": "Fixed vulnerabilities are published as advisories with vex and credit."
		"scf":   []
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
					"requirement": "fixedVulnerabilitiesArePublishedAsAdvisoriesWithVexAndCredit"
					"todo":        "mise task; Trivy; scheduled workflow; GitHub … Test: proposed: mise task 'release:sbom-and-vex-present' in the release drill; manual: review of the per-product security file at each …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "fixedVulnerabilitiesArePublishedAsAdvisoriesWithVexAndCredit"
					"todo":        "mise task; Trivy; scheduled workflow; GitHub … Test: proposed: mise task 'release:sbom-and-vex-present' in the release drill; manual: review of the per-product security file at each …"
				},
			]
		}
		"params": {}
	}
	"folder-served-by-its-index-page": {
		"title": "Folder served by its index page."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "private-monorepo"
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
					"requirement": "folderServedByItsIndexPage"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "folderServedByItsIndexPage"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"http-message-framing-is-never-built-by-hand": {
		"title": "Http message framing is never built by hand."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "by-hand"
					"requirement": "httpMessageFramingIsNeverBuiltByHand"
					"todo":        "vitest; ZAP | shared/mise-tasks/security/show-zap-targets, … Test: proposed: weekly scheduled probe of www and status targets listed by shared/mise-tasks/security/show-zap-targets."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "httpMessageFramingIsNeverBuiltByHand"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"inbound-mail-transport-security-is-enforced-by-mta-sts": {
		"title": "Inbound mail transport security is enforced by mta sts."
		"scf":   []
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
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				},
				{
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "receives-mail-on-own-domain"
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
					"planned":     "periodic"
					"requirement": "inboundMailTransportSecurityIsEnforcedByMtaSts"
					"todo":        "manual review with a dated work … Test: manual: follows the dane_exists exception review, …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "inboundMailTransportSecurityIsEnforcedByMtaSts"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"inbound-webhooks-authenticate-their-origin-with-a-secret": {
		"title": "Every inbound webhook authenticates its origin with a secret"
		"scf":   []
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
			"requirement": "inboundWebhooksAuthenticateTheirOriginWithASecret"
			"todo":        "Webhooks are repository settings, not files, so nothing in the repo proves the item. No webhook is defined in workflows or infrastructure code, and operating-model.md says OpenClaw hooks stay disabled with no inbound endpoint. Confirm once with the Scorecard result (not applicable counts as met) for both repos, and add a short requirement that any future webhook is created with a secret, managed with the github_repository_webhook resource in OpenTofu so a missing secret fails the plan. Verify: scorecard:Webhooks (weekly); manual: list repository and organization webhooks in GitHub settings each …"
		}
		"params": {}
	}
	"information-moves-only-over-named-encrypted-channels": {
		"title": "Information moves only over named encrypted channels."
		"scf":   []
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
					"planned":     "periodic"
					"requirement": "informationMovesOnlyOverNamedEncryptedChannels"
					"todo":        "manual review with a dated work … Test: manual: annual policy review; existing automated tests of the edge TLS requirement and the secret scan back the technical …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "informationMovesOnlyOverNamedEncryptedChannels"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"infrastructure-is-declared-as-code-and-drift-is-detected": {
		"title": "Infrastructure is declared as code and drift is detected."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "infrastructureIsDeclaredAsCodeAndDriftIsDetected"
			"todo":        "drift.yml Test: existing drift.yml daily plan; proposed readiness count of entries in …"
		}
		"params": {}
	}
	"internal-services-authenticate-each-other-with-mutual-tls": {
		"title": "Internal services authenticate each other with mutual tls."
		"scf":   []
		"applies": {
			"component": "product"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "internalServicesAuthenticateEachOtherWithMutualTls"
			"todo":        "manual review with a dated work … Test: manual: confirmed at the anima architecture review; later an anima integration test where a client without a certificate is …"
		}
		"params": {}
	}
	"keys-live-in-a-managed-key-service-with-a-documented-life-cycle": {
		"title": "Keys live in a managed key service with a documented life cycle."
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "keysLiveInAManagedKeyServiceWithADocumentedLifeCycle"
					"todo":        "mise task; Trivy; tofu test; OpenTofu | infrastructure/bootstrap/*.tf, … Test: automated: tofu test on zone settings (min_tls_version, always_use_https) plus the existing key-service and state-encryption …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "keysLiveInAManagedKeyServiceWithADocumentedLifeCycle"
					"todo":        "mise task; Trivy; tofu test; OpenTofu | infrastructure/bootstrap/*.tf, … Test: automated: tofu test on zone settings (min_tls_version, always_use_https) plus the existing key-service and state-encryption …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "keysLiveInAManagedKeyServiceWithADocumentedLifeCycle"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"known-vulnerabilities-are-patched-within-the-fixed-times": {
		"title": "Known vulnerabilities are patched within the fixed times."
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "knownVulnerabilitiesArePatchedWithinTheFixedTimes"
					"todo":        "mise task; OSV-Scanner; ZAP; Renovate | … Test: fitness-function: scheduled workflow comparing open OSV and Renovate findings against the patch times (proposed, extends the …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "knownVulnerabilitiesArePatchedWithinTheFixedTimes"
					"todo":        "mise task; OSV-Scanner; ZAP; Renovate | … Test: fitness-function: scheduled workflow comparing open OSV and Renovate findings against the patch times (proposed, extends the …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "knownVulnerabilitiesArePatchedWithinTheFixedTimes"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"launches-happen-only-in-the-response-window": {
		"title": "Launches happen only in the response window."
		"scf":   []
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
					"planned":     "test"
					"requirement": "launchesHappenOnlyInTheResponseWindow"
					"todo":        "manual review with a dated work record | … Test: proposed: unit test of the window guard script in shared/mise-tasks with a case that fails on a Friday; no manual …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "launchesHappenOnlyInTheResponseWindow"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"learnings-not-stale": {
		"title": "Every learning and every incident ends in a recorded rule, form or check, and none stays unreviewed"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "test"
					"requirement": "learningsNotStale"
				},
				{
					"kind":        "test"
					"requirement": "incidentIsRecordedBeforeAnyFixAndClosedWithAProtection"
				},
			]
		}
		"params": {}
	}
	"links-in-documents-resolve": {
		"title": "Links in documents resolve."
		"scf":   []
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
					"requirement": "linksInDocumentsResolve"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "linksInDocumentsResolve"
					"todo":        "mise task; ZAP; lychee; drift.yml | … Test: existing mise task links:check (lychee offline, ci.yml); proposed docs:freshness in …"
				},
			]
		}
		"params": {}
	}
	"logging-is-documented-in-one-inventory": {
		"title": "Logging is documented in one inventory."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "product"
				},
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "loggingIsDocumentedInOneInventory"
			"todo":        "mise … Test: proposed: mise task logging:destinations-check run in ci.yml, comparing declared sinks to the …"
		}
		"params": {}
	}
	"logout-is-visible-and-clears-authenticated-data-from-the-browser": {
		"title": "Logout is visible and clears authenticated data from the browser."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "logoutIsVisibleAndClearsAuthenticatedDataFromTheBrowser"
					"todo":        "Playwright Test: manual: confirm at the first authenticated screen of anima; then an end-to-end Playwright test (proposed)"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "logoutIsVisibleAndClearsAuthenticatedDataFromTheBrowser"
					"todo":        "Playwright Test: manual: confirm at the first authenticated screen of anima; then an end-to-end Playwright test (proposed)"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "logoutIsVisibleAndClearsAuthenticatedDataFromTheBrowser"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"logs-are-structured-correlatable-and-free-of-credentials-and-personal-data": {
		"title": "Logs are structured correlatable and free of credentials and personal data."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "logsAreStructuredCorrelatableAndFreeOfCredentialsAndPersonalData"
					"todo":        "vitest; Semgrep; ESLint | … Test: proposed: vitest in services/*/tests asserting logged JSON has ts, service, event, outcome and no …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "logsAreStructuredCorrelatableAndFreeOfCredentialsAndPersonalData"
					"todo":        "vitest; Semgrep; ESLint | … Test: proposed: vitest in services/*/tests asserting logged JSON has ts, service, event, outcome and no …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "logsAreStructuredCorrelatableAndFreeOfCredentialsAndPersonalData"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"lots-ready-not-merged-within-limit": {
		"title": "Work in process is capped and a launch is held above the cap"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "test"
			"requirement": "lotsReadyNotMergedWithinLimit"
		}
		"params": {}
	}
	"low-risk-changes-are-approved-by-automated-checks-and-the-merge-queue": {
		"title": "Change approval is automated by checks and a merge queue, with human approval only for high-risk changes"
		"scf":   []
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
							"requirement": "requiredChecksRunInTheMergeQueueAndAreNeverSkipped"
						},
						{
							"kind":        "test"
							"requirement": "autoMergeIsAllowedOnEveryRepository"
						},
						{
							"kind":        "pending"
							"planned":     "test"
							"requirement": "lowRiskChangesAreApprovedByAutomatedChecksAndTheMergeQueue"
							"todo":        "The same shown for the private monorepo and the client sites, whose checks the public monorepo cannot see: a check there with its failing companion, linked here by a private record."
						},
					]
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "lowRiskChangesAreApprovedByAutomatedChecksAndTheMergeQueue"
					"todo":        "Fast checks plus the GitHub native merge queue (ci.yml runs on merge_group) are the lightweight approval, right for one person. Keep; record in a requirement that no human approval gate is added for low-risk changes, while infrastructure applies keep explicit plan approval (apply.yml). Note the Scorecard Code-Review exception for queue-judged changes. Private monorepo status is not verified here. Verify: manual: evidence files exist; proposed check that the queue's required check is set in the branch ruleset, verified …"
				},
			]
		}
		"params": {}
	}
	"main-branch-protected": {
		"title": "Main branch protected."
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "mainBranchProtected"
					"todo":        "Scorecard; drift.yml | infrastructure/source-control/rules.tf, … Test: existing: plan of infrastructure/source-control/rules.tf (R49) shows non_fast_forward and deletion; manual: yearly that archived …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "mainBranchProtected"
					"todo":        "Scorecard; drift.yml | infrastructure/source-control/rules.tf, … Test: existing: plan of infrastructure/source-control/rules.tf (R49) shows non_fast_forward and deletion; manual: yearly that archived …"
				},
			]
		}
		"params": {}
	}
	"no-authentication-code-is-delivered-by-phone-or-sms": {
		"title": "No authentication in the organization or anima is delivered by phone or SMS"
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "organization"
				},
				{
					"component": "product"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "noAuthenticationCodeIsDeliveredByPhoneOrSms"
					"todo":        "No SMS or phone OTP is used by design (Google Workspace with passkeys is the only identity provider), but no rule or setting is verified. Make it a rule: disable SMS/phone as 2-step verification method in Google Workspace admin settings, and in anima keep Keycloak with SMS authenticators absent. Add a requirement with a realm-export check. Verify: manual: yearly review of the Workspace 2-step verification settings; for anima an automated check that the realm has no SMS …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "noAuthenticationCodeIsDeliveredByPhoneOrSms"
					"todo":        "No SMS or phone OTP is used by design (Google Workspace with passkeys is the only identity provider), but no rule or setting is verified. Make it a rule: disable SMS/phone as 2-step verification method in Google Workspace admin settings, and in anima keep Keycloak with SMS authenticators absent. Add a requirement with a realm-export check. Verify: manual: yearly review of the Workspace 2-step verification settings; for anima an automated check that the realm has no SMS …"
				},
			]
		}
		"params": {}
	}
	"no-binary-artifact-is-in-version-control": {
		"title": "No binary artifact is in version control."
		"scf":   []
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
			"requirement": "noBinaryArtifactIsInVersionControl"
			"todo":        "mise task; … Test: scorecard:Binary-Artifacts, plus a check that git ls-files outside third_party/ lists no executable or …"
		}
		"params": {}
	}
	"no-binary-executable-is-committed-outside-a-declared-allow-list": {
		"title": "No generated executable is committed to a repository we build from"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "by-hand"
			"requirement": "noBinaryExecutableIsCommittedOutsideADeclaredAllowList"
			"todo":        "The API read on 2026-12-09 scores 5 and lists four gradle-wrapper.jar files and one kustomize binary, all under third_party/ (pyroscope examples, terraform-provider-keycloak example, cnpg-plugin-pgbackrest). They are forks that must not be edited by hand, so do not delete them in place. Instead trim them at the source: drop the example folders of pyroscope and terraform-provider-keycloak from the import filter in copy.bara.sky (or the sparse import) so the jars never enter the tree, and add a requirement 'no binary outside third_party examples is committed' with a file-type check. If the founder accepts the residue, declare an exception on the item with this reason. Verify: scorecard:Binary-Artifacts (score 10 or declared exception); proposed extra check: a mise task that lists tracked files of binary type outside an …"
		}
		"params": {}
	}
	"no-code-disables-tls-certificate-verification": {
		"title": "No code disables tls certificate verification."
		"scf":   []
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
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "noCodeDisablesTlsCertificateVerification"
					"todo":        "Semgrep; … Test: Semgrep rule in the check task (to adopt) failing on disabled certificate …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "noCodeDisablesTlsCertificateVerification"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"no-component-runs-in-debug-mode-in-production": {
		"title": "No component runs in debug mode in production."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "private-monorepo"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "noComponentRunsInDebugModeInProduction"
					"todo":        "ZAP; … Test: proposed: conftest/rego rule on every wrangler.jsonc and WordPress wp-config (WP_DEBUG=false); ZAP baseline …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "noComponentRunsInDebugModeInProduction"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"no-feature-merges-while-a-blocker-is-open": {
		"title": "No feature merges while a blocker is open."
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "noFeatureMergesWhileABlockerIsOpen"
					"todo":        "manual review with a dated work record | … Test: manual: path exists on main (readiness report reads evidence paths); reviewed …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "noFeatureMergesWhileABlockerIsOpen"
					"todo":        "manual review with a dated work record | … Test: manual: path exists on main (readiness report reads evidence paths); reviewed …"
				},
			]
		}
		"params": {}
	}
	"no-secret-in-clear-in-repository": {
		"title": "No secret in clear in repository."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "private-monorepo"
				},
				{
					"component": "product"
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
					"kind": "parts"
					"parts": [
						{
							"kind":        "test"
							"requirement": "noSecretInClearInRepository"
						},
						{
							"kind":        "pending"
							"planned":     "test"
							"requirement": "noSecretInClearInRepository"
							"todo":        "A check that every encryption rule of the secrets names a key of the managed key service, and the same shown for the private monorepo, the products and the Workers."
						},
					]
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "noSecretInClearInRepository"
					"todo":        "gitleaks; … Test: gitleaks in CI plus a check that SOPS config uses a KMS key; manual: yearly review that unused secrets were …"
				},
			]
		}
		"params": {}
	}
	"no-service-trusts-a-client-settable-header": {
		"title": "No service trusts a client settable header."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "noServiceTrustsAClientSettableHeader"
					"todo":        "mise task | … Test: proposed: mise task grep that forbids x-forwarded-for in services/**; manual: at anima …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "noServiceTrustsAClientSettableHeader"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"no-unmanaged-compute-or-network-resource-exists": {
		"title": "No unmanaged compute or network resource exists."
		"scf":   []
		"applies": {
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
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "noUnmanagedComputeOrNetworkResourceExists"
					"todo":        "mise task; Trivy; tofu test; conftest | infrastructure/*.tf, … Test: proposed fitness function in infrastructure/tests: fail when a network-type resource is added without a requirement; existing …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "noUnmanagedComputeOrNetworkResourceExists"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"nobody-gets-access-without-a-recorded-screening-signed-terms-and-confidentiality": {
		"title": "Nobody gets access without a recorded screening signed terms and confidentiality."
		"scf":   []
		"applies": {
			"any": [
				{
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "has-staff"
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
					"requirement": "nobodyGetsAccessWithoutARecordedScreeningSignedTermsAndConfidentiality"
					"todo":        "mise task | … Test: proposed: access:check (shared with A.6.1) verifies each non-founder account has a signed terms file; manual: yearly review of …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "nobodyGetsAccessWithoutARecordedScreeningSignedTermsAndConfidentiality"
					"todo":        "mise task | … Test: proposed: access:check (shared with A.6.1) verifies each non-founder account has a signed terms file; manual: yearly review of …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "nobodyGetsAccessWithoutARecordedScreeningSignedTermsAndConfidentiality"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"one-time-codes-and-out-of-band-requests-expire-within-ten-minutes-and-totp-within-thirty": {
		"title": "Every out-of-band code and TOTP we issue has a defined short lifetime"
		"scf":   []
		"applies": {
			"component": "product"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "oneTimeCodesAndOutOfBandRequestsExpireWithinTenMinutesAndTotpWithinThirty"
			"todo":        "Today no component of ours issues OTPs or out-of-band codes (Google Workspace with passkeys is the only identity provider). For anima, set Keycloak's OTP policy to a 30 second TOTP period and a 10 minute maximum for email/action tokens, and put the numbers in a new anima requirement with a realm-export test. Until anima exists, mark as not applicable with a written exception. Verify: manual: at anima design review, check the exported Keycloak realm (otpPolicyPeriod=30, actionTokenGeneratedByUserLifespan<=600); later an automated realm-export check in …"
		}
		"params": {}
	}
	"one-time-passwords-are-validated-against-a-trusted-server-time": {
		"title": "One-time passwords are validated against a trusted server time source"
		"scf":   []
		"applies": {
			"component": "product"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "oneTimePasswordsAreValidatedAgainstATrustedServerTime"
			"todo":        "We validate no TOTP ourselves. In anima, rely on Keycloak validating TOTP server-side on hosts synchronised by chrony/NTP from a trusted source (cloud provider time service), and never accept client-supplied time; state this in the anima requirement and test the server clock sync. Not applicable to the organization before anima. Verify: manual: at anima design review, check Keycloak TOTP validation is server-side and the host runs a monitored time sync; later automated check of the time-sync …"
		}
		"params": {}
	}
	"only-published-vetted-cryptographic-algorithms-and-libraries-are-used": {
		"title": "Only published vetted cryptographic algorithms and libraries are used."
		"scf":   []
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
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "onlyPublishedVettedCryptographicAlgorithmsAndLibrariesAreUsed"
					"todo":        "mise task; CodeQL; Semgrep | … Test: proposed fitness function: Semgrep ruleset in CI failing on custom crypto or banned …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "onlyPublishedVettedCryptographicAlgorithmsAndLibrariesAreUsed"
					"todo":        "mise task; CodeQL; Semgrep | … Test: proposed fitness function: Semgrep ruleset in CI failing on custom crypto or banned …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "onlyPublishedVettedCryptographicAlgorithmsAndLibrariesAreUsed"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"only-reading-methods-answered": {
		"title": "Only reading methods answered."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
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
					"requirement": "onlyReadingMethodsAnswered"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "onlyReadingMethodsAnswered"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"outbound-calls-and-redirects-reach-only-allowlisted-destinations": {
		"title": "Outbound calls and redirects reach only allowlisted destinations."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "outboundCallsAndRedirectsReachOnlyAllowlistedDestinations"
					"todo":        "vitest | services/status/tests, … Test: existing: services/sites/tests/sites.test.js (308 test); proposed test for off-host …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "outboundCallsAndRedirectsReachOnlyAllowlistedDestinations"
					"todo":        "vitest | services/status/tests, … Test: existing: services/sites/tests/sites.test.js (308 test); proposed test for off-host …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "outboundCallsAndRedirectsReachOnlyAllowlistedDestinations"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"output-is-encoded-for-its-context-and-input-is-decoded-once": {
		"title": "Output is encoded for its context and input is decoded once."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "outputIsEncodedForItsContextAndInputIsDecodedOnce"
					"todo":        "vitest; CodeQL; Semgrep; ESLint | services/status/tests/status-properties.test.js, … Test: proposed: ESLint config in shared lint run by mise run lint; fails on …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "outputIsEncodedForItsContextAndInputIsDecodedOnce"
					"todo":        "vitest; CodeQL; Semgrep; ESLint | services/status/tests/status-properties.test.js, … Test: proposed: ESLint config in shared lint run by mise run lint; fails on …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "outputIsEncodedForItsContextAndInputIsDecodedOnce"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"passwords-are-never-stored-outside-the-identity-provider-and-then-only-with-a-slow": {
		"title": "Passwords are never stored outside the identity provider and then only with a slow approved hash."
		"scf":   []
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
					"requirement": "passwordsAreNeverStoredOutsideTheIdentityProviderAndThenOnlyWithASlow"
					"todo":        "CodeQL; Semgrep; Keycloak … Test: fitness-function (proposed): CI grep for password handling outside the keycloak folder; until anima exists, …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "passwordsAreNeverStoredOutsideTheIdentityProviderAndThenOnlyWithASlow"
					"todo":        "CodeQL; Semgrep; Keycloak … Test: fitness-function (proposed): CI grep for password handling outside the keycloak folder; until anima exists, …"
				},
			]
		}
		"params": {}
	}
	"physical-security-is-inherited-from-certified-providers-or-excluded-with-a-reason": {
		"title": "Physical security is inherited from certified providers or excluded with a reason."
		"scf":   []
		"applies": {
			"component": "organization"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":     "provider"
					"provider": "github"
				},
				{
					"kind":     "provider"
					"provider": "cloudflare"
				},
				{
					"kind":     "provider"
					"provider": "google-cloud"
				},
				{
					"kind":     "provider"
					"provider": "hostinger"
				},
				{
					"kind":        "attestation"
					"attestation": "no-premises-beyond-the-work-devices"
				},
			]
		}
		"params": {}
	}
	"platform-things-are-requested-from-the-platform": {
		"title": "Every component and client site is built and deployed only through the shared paved road"
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "platformThingsAreRequestedFromThePlatform"
					"todo":        "The platform charter and the rule that platform things are requested from the platform exist. Make the paved road measurable: add a fitness function that every component and client site is created from a paved template (mise tasks, shared reusable workflows, naming.toml) and that no site carries a hand-written deploy workflow. Reuse the existing site-workflow skill and requirements; build no portal. Verify: proposed: mise task platform:paved-road:check run in CI over both monorepos, failing on a deploy workflow that does not call the shared reusable …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "platformThingsAreRequestedFromThePlatform"
					"todo":        "The platform charter and the rule that platform things are requested from the platform exist. Make the paved road measurable: add a fitness function that every component and client site is created from a paved template (mise tasks, shared reusable workflows, naming.toml) and that no site carries a hand-written deploy workflow. Reuse the existing site-workflow skill and requirements; build no portal. Verify: proposed: mise task platform:paved-road:check run in CI over both monorepos, failing on a deploy workflow that does not call the shared reusable …"
				},
			]
		}
		"params": {}
	}
	"product-code-is-memory-safe-or-has-a-recorded-exception": {
		"title": "Product code is memory safe or has a recorded exception."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "product"
				},
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "productCodeIsMemorySafeOrHasARecordedException"
			"todo":        "manual review with a dated work … Test: proposed: CI script failing on new .c/.cc/.h or Rust 'unsafe' outside third_party/ without a decision id; manual: review of …"
		}
		"params": {}
	}
	"project-governance-roles-and-duties-are-documented-publicly": {
		"title": "Project governance roles and duties are documented publicly."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "projectGovernanceRolesAndDutiesAreDocumentedPublicly"
			"todo":        "mise … Test: manual: review of the roles table whenever CODEOWNERS or the founder team …"
		}
		"params": {}
	}
	"public-endpoints-are-scanned-dynamically": {
		"title": "Public endpoints are scanned dynamically."
		"scf":   []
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
					"requirement": "publicEndpointsAreScannedDynamically"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "publicEndpointsAreScannedDynamically"
					"todo":        "CodeQL; OSV-Scanner; Trivy; … Test: automated: zap.yml, fuzzing.yml, codeql.yml, trivy.yml, osv-scanner.yml results in the weekly readiness report; manual: yearly …"
				},
				{
					"kind": "parts"
					"parts": [
						{
							"kind":         "periodic"
							"workflow":     "zap.yml"
							"cadence_days": 8
						},
						{
							"kind":        "pending"
							"planned":     "periodic"
							"requirement": "publicEndpointsAreScannedDynamically"
							"todo":        "CodeQL; OSV-Scanner; Trivy; … Test: automated: zap.yml, fuzzing.yml, codeql.yml, trivy.yml, osv-scanner.yml results in the weekly readiness report; manual: yearly …"
						},
					]
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "publicEndpointsAreScannedDynamically"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"public-mirrors-start-from-green-or-release-tags": {
		"title": "Public mirrors start from green or release tags."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "test"
			"requirement": "publicMirrorsStartFromGreenOrReleaseTags"
		}
		"params": {}
	}
	"public-names-are-reachable-over-ipv6-and-rpki-covered-routes": {
		"title": "Public names are reachable over ipv6 and rpki covered routes."
		"scf":   []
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
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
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
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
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
							"fact": "receives-mail-on-own-domain"
						},
					]
				},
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
					"planned":     "test"
					"requirement": "publicNamesAreReachableOverIpv6AndRpkiCoveredRoutes"
					"todo":        "mise task; … Test: proposed: mise task dns:mail-check (dig MX, then AAAA of each target), …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "publicNamesAreReachableOverIpv6AndRpkiCoveredRoutes"
					"todo":        "mise task; … Test: proposed: mise task dns:mail-check (dig MX, then AAAA of each target), …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "publicNamesAreReachableOverIpv6AndRpkiCoveredRoutes"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"public-reports-get-a-response-within-fourteen-days": {
		"title": "Public reports get a response within fourteen days."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "publicReportsGetAResponseWithinFourteenDays"
			"todo":        "mise task | … Test: proposed: same mise task as BP-report_responses with the enhancement label; manual: monthly until it …"
		}
		"params": {}
	}
	"push-based-authentication-is-not-used-unless-rate-limited": {
		"title": "No push-based multi-factor authentication is offered unless rate limited with number matching"
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "organization"
				},
				{
					"component": "product"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "pushBasedAuthenticationIsNotUsedUnlessRateLimited"
			"todo":        "We use no push-based MFA by design (passkeys and security keys only). Write in the authentication policy that push approvals are not enabled, and in Workspace admin settings turn Google prompts off once passkeys are enrolled; for anima, do not enable push authenticators in Keycloak. If ever introduced, require number matching and rate limiting first. Verify: manual: yearly review of the Workspace 2-step verification methods and the Keycloak realm …"
		}
		"params": {}
	}
	"read-and-write-credentials-separated": {
		"title": "Read and write credentials separated."
		"scf":   []
		"applies": {
			"component": "worker"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "readAndWriteCredentialsSeparated"
			"todo":        "tofu test; conftest; SOPS | … Test: infrastructure/bootstrap/tests/bootstrap.tftest.hcl test_R16_1_pull_request_cannot_decrypt_write_secrets (tofu test on the …"
		}
		"params": {}
	}
	"release-builds-are-isolated-and-signing-is-out-of-reach-of-build-steps": {
		"title": "Release builds are isolated and signing is out of reach of build steps."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "releaseBuildsAreIsolatedAndSigningIsOutOfReachOfBuildSteps"
					"todo":        "gh attestation | … Test: fitness-function: proposed guard in shared/tests/test_workflow_guards.py that release and attest jobs use no cache input and no …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "releaseBuildsAreIsolatedAndSigningIsOutOfReachOfBuildSteps"
					"todo":        "gh attestation | … Test: fitness-function: proposed guard in shared/tests/test_workflow_guards.py that release and attest jobs use no cache input and no …"
				},
			]
		}
		"params": {}
	}
	"released-artefacts-are-referenced-by-digest": {
		"title": "Released artefacts are referenced by digest."
		"scf":   []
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
					"requirement": "releasedArtefactsAreReferencedByDigest"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "releasedArtefactsAreReferencedByDigest"
					"todo":        "manual review with a dated work … Test: auto: test of requirement released-artefacts-are-referenced-by-digest (extend to assert each release record lists every asset by …"
				},
			]
		}
		"params": {}
	}
	"repository-shows-continuous-maintenance-activity": {
		"title": "Repository shows continuous maintenance activity."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "repositoryShowsContinuousMaintenanceActivity"
			"todo":        "Scorecard Test: scorecard:Maintained, re-read weekly by readiness:report; exception expires …"
		}
		"params": {}
	}
	"repository-text-is-english": {
		"title": "Repository text is english."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "test"
			"requirement": "repositoryTextIsEnglish"
		}
		"params": {}
	}
	"request-path-resolved-or-refused": {
		"title": "Request path resolved or refused."
		"scf":   []
		"applies": {
			"all": [
				{
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				},
				{
					"detected": "file-upload"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "test"
					"requirement": "requestPathResolvedOrRefused"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "requestPathResolvedOrRefused"
					"todo":        "manual review with a dated work record | … Test: existing test_request_path_resolved_or_refused_for_any_text in services/sites/tests; proposed: publish test with hostile file …"
				},
			]
		}
		"params": {}
	}
	"required-checks-run-in-the-merge-queue-and-are-never-skipped": {
		"title": "Required checks run in the merge queue and are never skipped."
		"scf":   []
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
					"requirement": "requiredChecksRunInTheMergeQueueAndAreNeverSkipped"
				},
				{
					"kind": "parts"
					"parts": [
						{
							"kind":        "test"
							"requirement": "requiredChecksRunInTheMergeQueueAndAreNeverSkipped"
						},
						{
							"kind":        "pending"
							"planned":     "test"
							"requirement": "requiredChecksRunInTheMergeQueueAndAreNeverSkipped"
							"todo":        "The same shown for the private monorepo and the client sites, whose checks the public monorepo cannot see: a check there with its failing companion, linked here by a private record."
						},
					]
				},
			]
		}
		"params": {}
	}
	"rollback-restores-the-previous-digest": {
		"title": "Rollback restores the previous digest."
		"scf":   []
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
					"requirement": "rollbackRestoresThePreviousDigest"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "rollbackRestoresThePreviousDigest"
					"todo":        "manual review with a dated work … Test: proposed: workflow rollback drill on a staging Worker plus gradual-deployment config; existing: promote.yml and the rollback …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "rollbackRestoresThePreviousDigest"
					"todo":        "manual review with a dated work … Test: proposed: workflow rollback drill on a staging Worker plus gradual-deployment config; existing: promote.yml and the rollback …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "rollbackRestoresThePreviousDigest"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"scripts-never-carry-authorised-data": {
		"title": "Scripts never carry authorised data."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "product"
				},
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "scriptsNeverCarryAuthorisedData"
			"todo":        "manual review with a dated work … Test: manual: review at every new authenticated route (per change); later an anima contract test that script responses carry no …"
		}
		"params": {}
	}
	"secure-design-principles-and-vulnerability-classes-name-their-requirement-and-test": {
		"title": "Secure design principles and vulnerability classes name their requirement and test."
		"scf":   []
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
					"requirement": "secureDesignPrinciplesAndVulnerabilityClassesNameTheirRequirementAndTest"
					"todo":        "mise … Test: automated: check that each component model lists the ASVS items it claims and each has a test; unmet ASVS count tracked by the …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "secureDesignPrinciplesAndVulnerabilityClassesNameTheirRequirementAndTest"
					"todo":        "mise … Test: automated: check that each component model lists the ASVS items it claims and each has a test; unmet ASVS count tracked by the …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "secureDesignPrinciplesAndVulnerabilityClassesNameTheirRequirementAndTest"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"sensitive-data-never-travels-in-a-url": {
		"title": "Sensitive data never travels in a url."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "sensitiveDataNeverTravelsInAUrl"
					"todo":        "CodeQL; Semgrep; … Test: proposed: Semgrep rule run in the check task and in CodeQL workflow; ZAP baseline passive rule Information Disclosure - …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "sensitiveDataNeverTravelsInAUrl"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"sensitive-requests-carry-per-message-signatures": {
		"title": "Sensitive requests carry per message signatures."
		"scf":   []
		"applies": {
			"component": "product"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "sensitiveRequestsCarryPerMessageSignatures"
			"todo":        "manual review with a dated work … Test: manual: review at the start of anima's API design that the exception still holds."
		}
		"params": {}
	}
	"served-domains-pass-the-internet-nl-website-test": {
		"title": "Every served domain is tested weekly against internet.nl and the result is kept"
		"scf":   []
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
					"planned":     "test"
					"requirement": "servedDomainsPassTheInternetNlWebsiteTest"
					"todo":        "Zones are full Cloudflare zones (type = full in infrastructure/modules/cell/zones.tf), so the authoritative name servers are Cloudflare's, which should publish AAAA, but the repo does not prove it. Run the internet.nl test for www, status and each client domain by a scheduled mise task (mise run readiness:internet-nl). Use the internet.nl batch API only if access is granted (it needs a batch account, not assumed free); otherwise call the public per-domain test or self-host the open-source Internet.nl checker only if cost allows. Keep the result as evidence. Verify: proposed: weekly internet.nl check from mise task readiness:internet-nl over the zone list, failing on this …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "servedDomainsPassTheInternetNlWebsiteTest"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"session-lifetimes-are-documented-decided-and-match-configuration": {
		"title": "Session lifetimes are documented decided and match configuration."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "organization"
				},
				{
					"component": "product"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "sessionLifetimesAreDocumentedDecidedAndMatchConfiguration"
					"todo":        "mise task; conftest; … Test: automated check proposed: compare documented timeouts with the OpenTofu Access session_duration values in CI; manual review …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "sessionLifetimesAreDocumentedDecidedAndMatchConfiguration"
					"todo":        "mise task; conftest; … Test: automated check proposed: compare documented timeouts with the OpenTofu Access session_duration values in CI; manual review …"
				},
			]
		}
		"params": {}
	}
	"sessions-use-dynamically-issued-tokens-only": {
		"title": "Sessions use dynamically issued tokens only."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "organization"
				},
				{
					"component": "product"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "sessionsUseDynamicallyIssuedTokensOnly"
			"todo":        "Semgrep Test: proposed: Semgrep custom rule in the scanner set plus a review step in the Access-application checklist; manual: on each new …"
		}
		"params": {}
	}
	"shared-mutable-state-between-threads-is-forbidden-or-reviewed": {
		"title": "Shared mutable state between threads is forbidden or reviewed."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "product"
				},
				{
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "sharedMutableStateBetweenThreadsIsForbiddenOrReviewed"
			"todo":        "vitest Test: same guard test as V15.4.1; manual: at anima …"
		}
		"params": {}
	}
	"sites-use-only-supported-client-technology-and-document-unsupported-browser-behaviour": {
		"title": "Sites use only supported client technology and document unsupported browser behaviour."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "sitesUseOnlySupportedClientTechnologyAndDocumentUnsupportedBrowserBehaviour"
					"todo":        "OSV-Scanner | … Test: existing: CSP test in www/tests/delivery.test.mjs (object-src); proposed OSV-Scanner on front-end lockfiles; manual: per client …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "sitesUseOnlySupportedClientTechnologyAndDocumentUnsupportedBrowserBehaviour"
					"todo":        "OSV-Scanner | … Test: existing: CSP test in www/tests/delivery.test.mjs (object-src); proposed OSV-Scanner on front-end lockfiles; manual: per client …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "sitesUseOnlySupportedClientTechnologyAndDocumentUnsupportedBrowserBehaviour"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"spending-reported": {
		"title": "Spending reported."
		"scf":   []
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
					"requirement": "spendingReported"
					"todo":        "tofu test; scheduled workflow | infrastructure/bootstrap/spending.tf, … Test: fitness-function: the existing tofu test spending_is_reported_to_every_contact (R9) plus a tofu test asserting the threshold …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "spendingReported"
					"todo":        "tofu test; scheduled workflow | infrastructure/bootstrap/spending.tf, … Test: fitness-function: the existing tofu test spending_is_reported_to_every_contact (R9) plus a tofu test asserting the threshold …"
				},
			]
		}
		"params": {}
	}
	"statement-coverage-has-a-floor": {
		"title": "Statement coverage has a floor."
		"scf":   []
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
					"requirement": "statementCoverageHasAFloor"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "statementCoverageHasAFloor"
					"todo":        "vitest | … Test: existing: mise run test-coverage in coverage.yml; proposed: check that every floor attribute is at least …"
				},
			]
		}
		"params": {}
	}
	"stored-data-changes-are-atomic-and-resources-cannot-be-double-booked": {
		"title": "Stored data changes are atomic and resources cannot be double booked."
		"scf":   []
		"applies": {
			"any": [
				{
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "storedDataChangesAreAtomicAndResourcesCannotBeDoubleBooked"
					"todo":        "vitest | … Test: manual: at design review of any booking or quota feature, check for a uniqueness constraint and a concurrent-request …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "storedDataChangesAreAtomicAndResourcesCannotBeDoubleBooked"
					"todo":        "vitest | … Test: manual: at design review of any booking or quota feature, check for a uniqueness constraint and a concurrent-request …"
				},
			]
		}
		"params": {}
	}
	"technology-we-do-not-use-is-not-introduced-without-its-requirements": {
		"title": "Technology we do not use is not introduced without its requirements."
		"scf":   []
		"applies": {
			"any": [
				{
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "graphql"
						},
					]
				},
				{
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				},
				{
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "webrtc"
						},
					]
				},
				{
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "websocket"
						},
					]
				},
				{
					"component": "product"
				},
				{
					"component": "worker"
				},
				{
					"detected": "java-code"
				},
				{
					"detected": "mail-sender"
				},
				{
					"detected": "memcache"
				},
				{
					"detected": "mtls-client-auth"
				},
				{
					"detected": "webrtc"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "technologyWeDoNotUseIsNotIntroducedWithoutItsRequirements"
					"todo":        "vitest | services/*/src, … Test: manual: re-check when any code that sends mail is …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "technologyWeDoNotUseIsNotIntroducedWithoutItsRequirements"
					"todo":        "vitest | services/*/src, … Test: manual: re-check when any code that sends mail is …"
				},
			]
		}
		"params": {}
	}
	"tests-use-only-synthetic-data-and-never-production-personal-data": {
		"title": "Tests use only synthetic or anonymised data and never production personal data"
		"scf":   []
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
					"requirement": "testsUseOnlySyntheticDataAndNeverProductionPersonalData"
					"todo":        "No evidence found, so it is a gap. Write one short requirement: tests use only synthetic or anonymised data, never production or client personal data (GDPR processor duty, DPA), with fixtures committed beside each test. Enforce with gitleaks plus a simple lint that fixture folders hold no real email addresses; for anima, decide at start a synthetic-data generator (Faker) as the paved road. Official text: tests need realistic data (https://dora.dev/capabilities/test-data-management/). Verify: manual: add evidence path once the requirement exists; proposed check: fixtures lint in mise check, reviewed …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "testsUseOnlySyntheticDataAndNeverProductionPersonalData"
					"todo":        "No evidence found, so it is a gap. Write one short requirement: tests use only synthetic or anonymised data, never production or client personal data (GDPR processor duty, DPA), with fixtures committed beside each test. Enforce with gitleaks plus a simple lint that fixture folders hold no real email addresses; for anima, decide at start a synthetic-data generator (Faker) as the paved road. Official text: tests need realistic data (https://dora.dev/capabilities/test-data-management/). Verify: manual: add evidence path once the requirement exists; proposed check: fixtures lint in mise check, reviewed …"
				},
			]
		}
		"params": {}
	}
	"tests-use-synthetic-data-and-never-production-or-personal-data": {
		"title": "Tests use synthetic data and never production or personal data."
		"scf":   []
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
					"requirement": "testsUseSyntheticDataAndNeverProductionOrPersonalData"
					"todo":        "mise task; … Test: auto (proposed): gitleaks custom rule and a mise task 'fixtures:check' that fails on dump-like files in tests/; manual: the …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "testsUseSyntheticDataAndNeverProductionOrPersonalData"
					"todo":        "mise task; … Test: auto (proposed): gitleaks custom rule and a mise task 'fixtures:check' that fails on dump-like files in tests/; manual: the …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "testsUseSyntheticDataAndNeverProductionOrPersonalData"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"the-architecture-sketch-lists-every-service-and-its-request-paths": {
		"title": "The architecture sketch lists every service and its request paths."
		"scf":   []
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
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "theArchitectureSketchListsEveryServiceAndItsRequestPaths"
			"todo":        "mise … Test: proposed check: a mise task comparing the services in the SysML model with the services/ folders; manual: quarterly …"
		}
		"params": {}
	}
	"the-contribution-process-is-documented-and-enforced-by-named-checks": {
		"title": "The contribution process is documented and enforced by named checks."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "theContributionProcessIsDocumentedAndEnforcedByNamedChecks"
					"todo":        "mise task; Renovate | shared/requirements/links-in-documents-resolve.sysml, … Test: automated: proposed check that CONTRIBUTING.md exists at root and README.md links to it; manual: reread at each process …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "theContributionProcessIsDocumentedAndEnforcedByNamedChecks"
					"todo":        "mise task; Renovate | shared/requirements/links-in-documents-resolve.sysml, … Test: automated: proposed check that CONTRIBUTING.md exists at root and README.md links to it; manual: reread at each process …"
				},
			]
		}
		"params": {}
	}
	"the-cost-policy-states-the-rules-risks-and-joined-disciplines": {
		"title": "The one person who spends knows the cost rules and the exception is written"
		"scf":   []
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
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "theCostPolicyStatesTheRulesRisksAndJoinedDisciplines"
			"todo":        "Not applicable as a training programme for a one-person house: record the exception (reason: the only person who spends is the founder, who reads the cost view and the cost rules), add a short 'how cost works here' section to the cost policy under shared/policy/ and make the agent-readable cost rules a skill under shared/skills/. Mark the item exception-with-reason in finops-framework.toml. Verify: manual: yearly, founder re-reads the cost section and confirms the exception reason still …"
		}
		"params": {}
	}
	"the-cost-practice-is-reviewed-every-quarter": {
		"title": "Cost practice is reviewed every quarter against the checklist"
		"scf":   []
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
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "theCostPracticeIsReviewedEveryQuarter"
			"todo":        "This checklist itself is the assessment: let the weekly readiness report count unmet finops-framework.toml items, and add a recurring quarterly work record that reviews cost per work item and monthly spend against the EUR 50 budget. No external maturity assessment. Verify: manual: quarterly work record exists with the review; mise run readiness:report counts the unmet …"
		}
		"params": {}
	}
	"the-environmental-footprint-of-a-product-is-considered-in-its-design": {
		"title": "The environmental footprint of a product is considered in its design."
		"scf":   []
		"applies": {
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
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "theEnvironmentalFootprintOfAProductIsConsideredInItsDesign"
					"todo":        "manual review with a dated work … Test: manual: founder confirms yearly that ADRs of new products state the carbon …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "theEnvironmentalFootprintOfAProductIsConsideredInItsDesign"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"the-monorepo-builds-from-source-with-one-command": {
		"title": "The monorepo builds from source with one command."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "theMonorepoBuildsFromSourceWithOneCommand"
					"todo":        "mise task | … Test: existing: .github/workflows/ci.yml affected:test job (Bazel builds and tests affected targets on every pull request); mise run …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "theMonorepoBuildsFromSourceWithOneCommand"
					"todo":        "mise task | … Test: existing: .github/workflows/ci.yml affected:test job (Bazel builds and tests affected targets on every pull request); mise run …"
				},
			]
		}
		"params": {}
	}
	"the-project-continues-within-a-week-if-the-founder-is-lost": {
		"title": "The project continues within a week if the founder is lost."
		"scf":   []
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
			"kind":        "attestation"
			"attestation": "the-continuity-plan-is-written"
		}
		"params": {}
	}
	"the-project-repository-is-public-at-one-stable-address-in-a-distributed-vcs": {
		"title": "The project repository is public at one stable address in a distributed vcs."
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "theProjectRepositoryIsPublicAtOneStableAddressInADistributedVcs"
					"todo":        "drift.yml Test: manual: once a year confirm both monorepos are still git repositories on GitHub (gh repo view, read only)"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "theProjectRepositoryIsPublicAtOneStableAddressInADistributedVcs"
					"todo":        "drift.yml Test: manual: once a year confirm both monorepos are still git repositories on GitHub (gh repo view, read only)"
				},
			]
		}
		"params": {}
	}
	"the-public-monorepo-holds-the-openssf-best-practices-badge": {
		"title": "The public project holds an OpenSSF Best Practices badge"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "thePublicMonorepoHoldsTheOpenssfBestPracticesBadge"
			"todo":        "Score is 0 (no badge). The open work record 2026-12-04-register-the-openssf-best-practices-badge exists; do it: register the repository at bestpractices.dev, fill the passing-level answers from src-best-practices-badge.toml, put the badge link in README.md. Aim at passing now and gold later, as the founder asked for the right shape from day 0. Verify: scorecard:CII-Best-Practices (passing badge present); manual: yearly re-answer of the badge …"
		}
		"params": {}
	}
	"the-scope-decisions-of-the-regulations-are-recorded-and-reviewed-yearly": {
		"title": "The scope decisions of the regulations are recorded and reviewed yearly."
		"scf":   []
		"applies": {
			"any": [
				{
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "is-essential-or-important-entity"
						},
					]
				},
				{
					"all": [
						{
							"component": "organization"
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
					]
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "theScopeDecisionsOfTheRegulationsAreRecordedAndReviewedYearly"
			"todo":        "manual review with a dated work … Test: manual: yearly check that headcount (fewer than 10) and turnover (up to 2 million EUR) still qualify, recorded in a work …"
		}
		"params": {}
	}
	"the-security-system-is-reviewed-by-an-independent-party-each-year": {
		"title": "The security system is reviewed by an independent party each year."
		"scf":   []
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
			"planned":     "periodic"
			"requirement": "theSecuritySystemIsReviewedByAnIndependentPartyEachYear"
			"todo":        "manual review with a dated work record | … Test: proposed: yearly entry 'independent-security-review' in infrastructure/deadlines.yaml scanned by due_scan.py; manual: founder …"
		}
		"params": {}
	}
	"the-stance-on-ai-is-written-and-reviewed-every-year": {
		"title": "The use of AI by the organization and its agents is stated in one short policy, enforced by agent requirements and tests"
		"scf":   []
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "theStanceOnAiIsWrittenAndReviewedEveryYear"
					"todo":        "Write one short English policy file, architecture/strategy/ai-stance.md (the ISO 27001 theme policy for AI use), in the three DORA buckets: prohibited (personal data of client sites or customers sent to any provider not admitted in allowed-providers.md; secrets in prompts), permitted with guardrails (agent jobs under the existing requirements: no credential, own branch and pull request, kill switch, time and turn limits, Authored-By commit trailer per commit-carries-authored-by-trailer.sysml), allowed (boilerplate, drafting, review). Point each bucket to the existing agent requirements and tests, name the approved tools and model class (every-agent-runs-on-one-class-of-model.sysml; allowed-providers.md lists third-party providers only, so add the model provider there if it is not a listed platform), state the review date (yearly), and set the item's evidence to this file. Add a requirement that the file carries a review date not older than 12 months, checked by a mise task. Verify: proposed automatic: mise task 'readiness:ai-stance-fresh' failing when architecture/strategy/ai-stance.md is missing or its review date is older than 12 months; plus manual yearly review by the …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "theStanceOnAiIsWrittenAndReviewedEveryYear"
					"todo":        "Write one short English policy file, architecture/strategy/ai-stance.md (the ISO 27001 theme policy for AI use), in the three DORA buckets: prohibited (personal data of client sites or customers sent to any provider not admitted in allowed-providers.md; secrets in prompts), permitted with guardrails (agent jobs under the existing requirements: no credential, own branch and pull request, kill switch, time and turn limits, Authored-By commit trailer per commit-carries-authored-by-trailer.sysml), allowed (boilerplate, drafting, review). Point each bucket to the existing agent requirements and tests, name the approved tools and model class (every-agent-runs-on-one-class-of-model.sysml; allowed-providers.md lists third-party providers only, so add the model provider there if it is not a listed platform), state the review date (yearly), and set the item's evidence to this file. Add a requirement that the file carries a review date not older than 12 months, checked by a mise task. Verify: proposed automatic: mise task 'readiness:ai-stance-fresh' failing when architecture/strategy/ai-stance.md is missing or its review date is older than 12 months; plus manual yearly review by the …"
				},
			]
		}
		"params": {}
	}
	"the-status-site-shows-each-measure-of-the-way-of-working-by-week": {
		"title": "The state of the work and of the way of working is visible by week on one status page without asking"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "theStatusSiteShowsEachMeasureOfTheWayOfWorkingByWeek"
			"todo":        "The requirement for weekly measures on the status site exists but is still status proposed. Move it to accepted once the status service renders the weekly series, then set the item evidence to that requirement and verify to the site's own test. No physical or board tool is needed for a one-person team. Verify: requirement theStatusSiteShowsEachMeasureOfTheWayOfWorkingByWeek (trigger review); proposed: auto check that the status site build contains each measure of the …"
		}
		"params": {}
	}
	"the-vision-and-principles-are-reviewed-once-a-year": {
		"title": "The direction of the organization is written, current and communicated to everyone who works in it"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "attestation"
			"attestation": "the-vision-and-principles-were-reread-in-2026"
		}
		"params": {}
	}
	"third-party-components-are-vetted-at-adoption-and-kept-current": {
		"title": "Third party components are vetted at adoption and kept current."
		"scf":   []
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
					"component": "product"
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "thirdPartyComponentsAreVettedAtAdoptionAndKeptCurrent"
					"todo":        "mise task; OSV-Scanner; Trivy; Scorecard | … Test: proposed: actions/dependency-review-action in ci.yml plus mise task 'deps:adoption-recorded'; existing osv-scanner.yml and …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "thirdPartyComponentsAreVettedAtAdoptionAndKeptCurrent"
					"todo":        "mise task; OSV-Scanner; Trivy; Scorecard | … Test: proposed: actions/dependency-review-action in ci.yml plus mise task 'deps:adoption-recorded'; existing osv-scanner.yml and …"
				},
			]
		}
		"params": {}
	}
	"tokens-we-issue-name-their-audience-and-reach-only-components-that-need-them": {
		"title": "Tokens we issue name their audience and reach only components that need them."
		"scf":   []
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
									"component": "worker"
								},
							]
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				},
				{
					"all": [
						{
							"component": "worker"
						},
						{
							"detected": "self-contained-tokens"
						},
					]
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "attestation"
			"requirement": "tokensWeIssueNameTheirAudienceAndReachOnlyComponentsThatNeedThem"
			"todo":        "manual review with a dated work record | … Test: manual: review each token we mint when a new issuer is added; per …"
		}
		"params": {}
	}
	"unattainable-badge-criteria-are-declared-exceptions": {
		"title": "Unattainable badge criteria are declared exceptions."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "unattainableBadgeCriteriaAreDeclaredExceptions"
			"todo":        "manual review with a dated work … Test: manual: yearly check of git shortlog for unaffiliated significant …"
		}
		"params": {}
	}
	"unguessable-values-come-from-a-secure-random-generator-with-128-bits": {
		"title": "Unguessable values come from a secure random generator with 128 bits."
		"scf":   []
		"applies": {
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
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "unguessableValuesComeFromASecureRandomGeneratorWith128Bits"
					"todo":        "mise task; CodeQL; Semgrep; … Test: proposed: CodeQL insecure-randomness query as a required check in anima CI; manual until anima exists: not applicable …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "unguessableValuesComeFromASecureRandomGeneratorWith128Bits"
					"todo":        "mise task; CodeQL; Semgrep; … Test: proposed: CodeQL insecure-randomness query as a required check in anima CI; manual until anima exists: not applicable …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "unguessableValuesComeFromASecureRandomGeneratorWith128Bits"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"untrusted-input-reaches-an-interpreter-only-as-bound-data": {
		"title": "Untrusted input reaches an interpreter only as bound data."
		"scf":   []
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
					"component": "worker"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "untrustedInputReachesAnInterpreterOnlyAsBoundData"
					"todo":        "mise task; CodeQL; Semgrep; ESLint | services/*/src, … Test: proposed: ESLint plus semgrep rule in mise run …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "untrustedInputReachesAnInterpreterOnlyAsBoundData"
					"todo":        "mise task; CodeQL; Semgrep; ESLint | services/*/src, … Test: proposed: ESLint plus semgrep rule in mise run …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "untrustedInputReachesAnInterpreterOnlyAsBoundData"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"user-facing-text-is-localizable-or-declared-not-applicable": {
		"title": "User facing text is localizable or declared not applicable."
		"scf":   []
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
					"requirement": "userFacingTextIsLocalizableOrDeclaredNotApplicable"
					"todo":        "manual review with a dated work … Test: manual: at each release of a user-facing product, a human checks that strings are in a catalogue; for sites, pa11y/axe check of …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "userFacingTextIsLocalizableOrDeclaredNotApplicable"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"users-and-authorities-are-told-before-operations-cease": {
		"title": "Users and authorities are told before operations cease."
		"scf":   []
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
			"planned":     "periodic"
			"requirement": "usersAndAuthoritiesAreToldBeforeOperationsCease"
			"todo":        "manual review with a dated work … Test: manual: yearly review that the end-of-operations notice template and distribution list exist; automated existence check of the …"
		}
		"params": {}
	}
	"users-are-told-of-suspicious-sign-ins-and-credential-changes": {
		"title": "Users are told of suspicious sign ins and credential changes."
		"scf":   []
		"applies": {
			"component": "product"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "usersAreToldOfSuspiciousSignInsAndCredentialChanges"
			"todo":        "manual review with a dated work … Test: proposed: anima integration test per credential-change event asserting a notification is …"
		}
		"params": {}
	}
	"wordpress-client-databases-are-isolated-least-privileged-and-use-a-non-default-prefix": {
		"title": "Wordpress client databases are isolated least privileged and use a non default prefix."
		"scf":   []
		"applies": {
			"all": [
				{
					"component": "client-site"
				},
				{
					"fact": "runs-wordpress"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "wordpressClientDatabasesAreIsolatedLeastPrivilegedAndUseANonDefaultPrefix"
			"todo":        "manual review with a dated work … Test: manual: founder checks that remote MySQL access is disabled in the host panel, yearly and at …"
		}
		"params": {}
	}
	"work-branches-are-short-lived": {
		"title": "Work branches stay short-lived and few, merged to main through the queue"
		"scf":   []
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
			"requirement": "workBranchesAreShortLived"
			"todo":        "Work branches are limited to 2 days (maxDaysWorkBranch = 2 in work-branches-are-short-lived.sysml), above DORA's hours; lower the limit once weekly branch reports show it is met, add a count of active branches per week to metrics:report (DORA: three or fewer), and note that the readiness freeze is stabilisation, not an integration freeze. Apply the same branch-age check (branches:check-age, run by weekly.yml) to cocreiamo-private. Verify: existing workBranchesAreShortLived via mise run branches:check-age (weekly.yml); proposed: active-branch count in …"
		}
		"params": {}
	}
	"work-index-equals-generator-output": {
		"title": "Every unit of work is a record in git and the flow of the records can be read at any time"
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "test"
			"requirement": "workIndexEqualsGeneratorOutput"
		}
		"params": {}
	}
	"workflow-shell-holds-no-expression": {
		"title": "Workflow shell holds no expression."
		"scf":   []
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
					"requirement": "workflowShellHoldsNoExpression"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "workflowShellHoldsNoExpression"
					"todo":        "manual review with a dated work record | … Test: auto:workflows:check, to be extended in …"
				},
			]
		}
		"params": {}
	}
	"workflows-declare-minimal-permissions": {
		"title": "Workflows declare minimal permissions."
		"scf":   []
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
					"requirement": "workflowsDeclareMinimalPermissions"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "workflowsDeclareMinimalPermissions"
					"todo":        "manual review with a dated work … Test: auto:workflows:check, to be extended in …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "workflowsDeclareMinimalPermissions"
					"todo":        "manual review with a dated work … Test: auto:workflows:check, to be extended in …"
				},
			]
		}
		"params": {}
	}
	"workflows-never-run-on-pull-request-target": {
		"title": "No workflow runs untrusted code with privilege or injects script"
		"scf":   []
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
			"requirement": "workflowsNeverRunOnPullRequestTarget"
		}
		"params": {}
	}
	"workflows-run-on-standard-hosted-runners": {
		"title": "Workflows run on standard hosted runners."
		"scf":   []
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind":        "test"
			"requirement": "workflowsRunOnStandardHostedRunners"
		}
		"params": {}
	}
	"workflows-secure": {
		"title": "Workflows secure."
		"scf": [
			"OPS-04",
			"OPS-05",
			"TDA-02",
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
							"requirement": "workflowsSecure"
						},
						{
							"kind":        "pending"
							"planned":     "test"
							"requirement": "workflowsSecure"
							"todo":        "The same shown for the private monorepo and the client sites, whose checks the public monorepo cannot see: a check there with its failing companion, linked here by a private record."
						},
					]
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "workflowsSecure"
					"todo":        "Renovate; zizmor; … Test: zizmor in CI plus scorecard:Pinned-Dependencies; Renovate pinDigests keeps hashes …"
				},
			]
		}
		"params": {}
	}
}
