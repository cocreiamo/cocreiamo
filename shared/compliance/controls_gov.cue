// The controls of the Secure Controls Framework domain GOV (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"a-security-incident-is-notified-within-24-and-72-hours": {
		"title": "Every security incident is recorded with its detection time and notified to the authorities within 24 hours (early warning) and 72 hours (notification), for CRA and GDPR alike."
		"scf": [
			"GOV-02",
			"GOV-04",
			"GOV-11",
			"GOV-11.1",
			"GOV-11.2",
			"IRO-02",
			"IRO-06",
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aSecurityIncidentIsNotifiedWithin24And72Hours"
					"todo":        "Incident record template with detection time and deadline fields, plus the written notification … Test: Requirement test: a dry-run incident record must carry detection time and both deadlines; records:check; quarterly drill (manual)"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "aSecurityIncidentIsNotifiedWithin24And72Hours"
					"todo":        "Incident record template with detection time and deadline fields, plus the written notification … Test: Requirement test: a dry-run incident record must carry detection time and both deadlines; records:check; quarterly drill (manual)"
				},
			]
		}
		"params": {}
	}
	"cryptography-is-used-by-a-written-rule-with-a-test": {
		"title": "Data at rest, in transit and in backup is encrypted under keys with a defined rotation."
		"scf": [
			"CRY-02",
			"GOV-02",
			"GOV-04",
			"GOV-11",
			"GOV-11.1",
			"GOV-11.2",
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
					"fact": "is-essential-or-important-entity"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "cryptographyIsUsedByAWrittenRuleWithATest"
					"todo":        "SOPS with Google Cloud KMS keys, rotation declared in OpenTofu, mise task … Test: Fitness function: sops rules cover every encrypted file and key rotation is declared; scheduled internet.nl/Observatory …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "cryptographyIsUsedByAWrittenRuleWithATest"
					"todo":        "SOPS with Google Cloud KMS keys, rotation declared in OpenTofu, mise task … Test: Fitness function: sops rules cover every encrypted file and key rotation is declared; scheduled internet.nl/Observatory …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "cryptographyIsUsedByAWrittenRuleWithATest"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"cybersecurity-training-is-completed-and-recorded-every-year": {
		"title": "The founder completes cybersecurity training each year and the date is recorded."
		"scf": [
			"GOV-02",
			"GOV-04",
			"GOV-11",
			"GOV-11.1",
			"GOV-11.2",
			"SAT-02",
		]
		"applies": {
			"all": [
				{
					"component": "organization"
				},
				{
					"fact": "is-essential-or-important-entity"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "cybersecurityTrainingIsCompletedAndRecordedEveryYear"
			"todo":        "Yearly deadlines recurrence that opens a work … Test: Manual: founder confirms the training with its date in the …"
		}
		"params": {}
	}
	"every-asset-is-inventoried-and-every-access-is-reviewed": {
		"title": "Every asset has an owner in an inventory, and every access is granted, reviewed and revoked by a written rule."
		"scf": [
			"AST-01",
			"AST-02",
			"AST-04",
			"GOV-02",
			"GOV-04",
			"GOV-11",
			"GOV-11.1",
			"GOV-11.2",
			"HRS-01",
			"HRS-02",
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyAssetIsInventoriedAndEveryAccessIsReviewed"
					"todo":        "Asset inventory file compared by a mise task with the OpenTofu state and the GitHub organization members; quarterly access review work … Test: Fitness function: fails when the inventory differs from the state or the members; manual quarterly review …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyAssetIsInventoriedAndEveryAccessIsReviewed"
					"todo":        "Asset inventory file compared by a mise task with the OpenTofu state and the GitHub organization members; quarterly access review work … Test: Fitness function: fails when the inventory differs from the state or the members; manual quarterly review …"
				},
			]
		}
		"params": {}
	}
	"every-datastore-has-an-encrypted-backup-and-a-tested-restore-within-24-hours": {
		"title": "Every datastore has an encrypted backup no older than 24 hours and a restore that completes within 24 hours, with a written crisis procedure."
		"scf": [
			"BCD-02",
			"BCD-18",
			"BCD-24",
			"GOV-02",
			"GOV-04",
			"GOV-11",
			"GOV-11.1",
			"GOV-11.2",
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
					"fact": "is-essential-or-important-entity"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyDatastoreHasAnEncryptedBackupAndATestedRestoreWithin24Hours"
					"todo":        "backup.yml nightly encrypted backup to R2 (EU); the nightly restore into a throwaway database (existing requirement each-night-the-last-backup-is-restored-into-a-throwaway-database) supplies the measured … Test: Test fails when the last restore is older than 24h or its duration exceeds 24h; yearly drill (manual)"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyDatastoreHasAnEncryptedBackupAndATestedRestoreWithin24Hours"
					"todo":        "backup.yml nightly encrypted backup to R2 (EU); the nightly restore into a throwaway database (existing requirement each-night-the-last-backup-is-restored-into-a-throwaway-database) supplies the measured … Test: Test fails when the last restore is older than 24h or its duration exceeds 24h; yearly drill (manual)"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyDatastoreHasAnEncryptedBackupAndATestedRestoreWithin24Hours"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-path-that-governs-the-platform-has-a-founder-owner": {
		"title": "Every security duty and every governing path has a named owner (the founder, in role form)."
		"scf": [
			"GOV-04",
			"HRS-03",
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
					"requirement": "everyPathThatGovernsThePlatformHasAFounderOwner"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyPathThatGovernsThePlatformHasAFounderOwner"
					"todo":        "CODEOWNERS plus shared/roles, already in … Test: Existing check that governing paths have a founder code owner; extend it to fail when a role in shared/roles lacks an owner; yearly manual confirmation of the role …"
				},
			]
		}
		"params": {}
	}
	"every-provider-in-use-is-registered-and-reviewed-each-year": {
		"title": "Every supplier in use is registered with data, location and terms, and reviewed each year."
		"scf": [
			"GOV-02",
			"GOV-04",
			"GOV-11",
			"GOV-11.1",
			"GOV-11.2",
			"RSK-02",
			"RSK-20",
			"TPM-02",
			"TPM-04",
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
					"fact": "is-essential-or-important-entity"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyProviderInUseIsRegisteredAndReviewedEachYear"
					"todo":        "allowed-providers.md register checked by a mise task providers:check, run in … Test: Fitness function: every provider in infrastructure/*.tf appears in the register with a review date under 13 …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyProviderInUseIsRegisteredAndReviewedEachYear"
					"todo":        "allowed-providers.md register checked by a mise task providers:check, run in … Test: Fitness function: every provider in infrastructure/*.tf appears in the register with a review date under 13 …"
				},
			]
		}
		"params": {}
	}
	"every-security-policy-names-the-requirements-and-tests-that-enforce-it": {
		"title": "Every security policy is short, approved, one per ISO 27001 theme, and points to requirements that exist and have tests; data-protection measures are one of these policies."
		"scf": [
			"GOV-02",
			"GOV-04",
			"GOV-11",
			"GOV-11.1",
			"GOV-11.2",
			"PRI-10",
			"RSK-02",
		]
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
					"requirement": "everySecurityPolicyNamesTheRequirementsAndTestsThatEnforceIt"
					"todo":        "One mise task policy:check (pytest in shared/) over the policy files in shared/policies, run in the check task and in … Test: pytest: every policy line cites a requirement id that exists in shared/requirements or architecture/model/compliance and that has a verification; fails on a policy with no …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everySecurityPolicyNamesTheRequirementsAndTestsThatEnforceIt"
					"todo":        "One mise task policy:check (pytest in shared/) over the policy files in shared/policies, run in the check task and in … Test: pytest: every policy line cites a requirement id that exists in shared/requirements or architecture/model/compliance and that has a verification; fails on a policy with no …"
				},
			]
		}
		"params": {}
	}
	"every-security-requirement-names-the-risk-it-treats": {
		"title": "Every security requirement names the risk it treats and the standard it follows, and every risk is treated by at least one requirement."
		"scf": [
			"CPL-02",
			"CPL-05",
			"CPL-05.1",
			"GOV-02",
			"GOV-04",
			"GOV-11",
			"GOV-11.1",
			"GOV-11.2",
			"RSK-02",
			"RSK-13",
			"SEA-05",
		]
		"applies": {
			"all": [
				{
					"component": "organization"
				},
				{
					"fact": "is-essential-or-important-entity"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "everySecurityRequirementNamesTheRiskItTreats"
			"todo":        "requirements:trace --require-attributes in the check task, over … Test: Fitness function: fails when a security requirement has no risk link or a risk in architecture/risks has no requirement naming …"
		}
		"params": {}
	}
	"every-sign-in-to-an-organization-system-needs-multi-factor-authentication": {
		"title": "Every human sign-in to the organization's systems requires a passkey or another multi-factor method."
		"scf": [
			"GOV-02",
			"GOV-04",
			"GOV-11",
			"GOV-11.1",
			"GOV-11.2",
			"IAC-02",
			"IAC-37",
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
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everySignInToAnOrganizationSystemNeedsMultiFactorAuthentication"
					"todo":        "Google Workspace as sole identity provider with passkeys, Cloudflare Access with Google, GitHub organization 2FA … Test: Scheduled check of the GitHub organization 2FA flag plus drift.yml for Cloudflare Access; manual yearly check that Workspace enforces …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everySignInToAnOrganizationSystemNeedsMultiFactorAuthentication"
					"todo":        "Google Workspace as sole identity provider with passkeys, Cloudflare Access with Google, GitHub organization 2FA … Test: Scheduled check of the GitHub organization 2FA flag plus drift.yml for Cloudflare Access; manual yearly check that Workspace enforces …"
				},
			]
		}
		"params": {}
	}
	"the-authorities-to-notify-are-named-with-the-procedure-for-each": {
		"title": "The authorities and bodies to notify (CSIRT, supervisory authority, CRA reporting point) are named with trigger, deadline and procedure."
		"scf": [
			"GOV-06",
			"IRO-09",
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
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "theAuthoritiesToNotifyAreNamedWithTheProcedureForEach"
			"todo":        "One register file in shared/policies, reviewed through the yearly due.toml … Test: lychee link check on the contact URLs in the register; manual: yearly contact check by the …"
		}
		"params": {}
	}
	"the-effectiveness-of-the-measures-is-measured-weekly": {
		"title": "The effectiveness of every measure is measured every week and a worsening count is reported (the yearly review is covered by the yearly approval control)."
		"scf": [
			"GOV-02",
			"GOV-04",
			"GOV-09",
			"GOV-11",
			"GOV-11.1",
			"GOV-11.2",
			"GOV-12",
			"RSK-02",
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
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "theEffectivenessOfTheMeasuresIsMeasuredWeekly"
			"todo":        "Scheduled readiness report workflow writing the metrics … Test: Fitness function: the scheduled workflow fails when a count …"
		}
		"params": {}
	}
	"the-founder-approves-the-security-policies-and-risks-each-year": {
		"title": "Each year the founder reviews and approves the security policies, the security measures and the risk register, and the approval is recorded."
		"scf": [
			"GOV-01",
			"GOV-03",
			"GOV-04",
		]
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
					"component": "organization"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "theFounderApprovesTheSecurityPoliciesAndRisksEachYear"
					"todo":        "Decision record (ADR) in architecture/decisions per year, plus a due.toml recurrence that opens the work … Test: records:check fails when the latest approval decision is older than 13 months; manual: founder confirms the summary in …"
				},
				{
					"kind":        "attestation"
					"attestation": "the-security-policies-and-risks-are-approved"
				},
			]
		}
		"params": {}
	}
	"the-founders-commitment-to-secure-development-is-recorded-and-reviewed-yearly": {
		"title": "The founder's commitment to secure development is written, dated and reachable by every contributor and agent"
		"scf": [
			"GOV-05",
			"GOV-05.1",
		]
		"applies": {
			"component": "organization"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "theFoundersCommitmentToSecureDevelopmentIsRecordedAndReviewedYearly"
			"todo":        "In a one-person organization the leader is the founder: write a short signed commitment in the secure development policy (ISO 27001 clause 5.2 policy, CRA Art. 13) stating the founder owns secure development and releases, and link it from README/CONTRIBUTING so contributors and agents read it. Record it as a founder decision (decisions are immutable) and review yearly. Verify: manual: founder confirms the commitment text yearly (decision record dated); automatic check that the policy is linked from …"
		}
		"params": {}
	}
	"the-organization-follows-a-named-list-of-security-advisories": {
		"title": "A named list of security groups and advisory feeds is followed and reviewed each year."
		"scf": [
			"GOV-07",
			"THR-03",
		]
		"applies": {
			"component": "organization"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "theOrganizationFollowsANamedListOfSecurityAdvisories"
			"todo":        "List kept in shared/policies; feeds delivered by GitHub advisories, Renovate and … Test: manual: founder confirms the subscription list yearly (due.toml reminder); automated check that the list file exists and each entry has a review …"
		}
		"params": {}
	}
	"vulnerabilities-are-handled-and-disclosed-by-a-written-procedure": {
		"title": "Systems are built, scanned and patched on fixed times, and vulnerabilities are taken privately and disclosed through a written procedure published in SECURITY.md."
		"scf": [
			"GOV-02",
			"GOV-04",
			"GOV-11",
			"GOV-11.1",
			"GOV-11.2",
			"MNT-02",
			"NET-02",
			"TDA-02",
			"TPM-02",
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
					"fact": "is-essential-or-important-entity"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "vulnerabilitiesAreHandledAndDisclosedByAWrittenProcedure"
					"todo":        "SECURITY.md with the alias, the 24h/72h text and the support period; scanners Renovate, CodeQL, Scorecard, OSV, Trivy, ZAP, gitleaks (existing vulnerability-report-is-taken-privately-and-acknowledged covers the intake) Test: Mise task that fails when SECURITY.md lacks the alias, the 24h/72h text or the support period; scanner workflows …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "vulnerabilitiesAreHandledAndDisclosedByAWrittenProcedure"
					"todo":        "SECURITY.md with the alias, the 24h/72h text and the support period; scanners Renovate, CodeQL, Scorecard, OSV, Trivy, ZAP, gitleaks (existing vulnerability-report-is-taken-privately-and-acknowledged covers the intake) Test: Mise task that fails when SECURITY.md lacks the alias, the 24h/72h text or the support period; scanner workflows …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "vulnerabilitiesAreHandledAndDisclosedByAWrittenProcedure"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
}
