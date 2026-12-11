// The controls of the Secure Controls Framework domain IAC (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"a-dormant-account-is-disabled-after-45-days": {
		"title": "An account idle for 45 days is disabled automatically or through a work record."
		"scf": [
			"IAC-08.4"
		]
		"applies": {
			"any": [
				{
					"component": "client-site"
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
					"requirement": "aDormantAccountIsDisabledAfter45Days"
					"todo":        "Scheduled workflow over last-activity APIs; failure opens a work record. Test: Scheduled workflow reads last-activity data (Workspace Reports, GitHub, Cloudflare where available) and opens a work record for any account idle over 45 days."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aDormantAccountIsDisabledAfter45Days"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"access-is-revoked-the-same-day-it-is-no-longer-needed": {
		"title": "Access ends the same day it is no longer needed, by one written offboarding process."
		"scf": [
			"IAC-04"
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
					"requirement": "accessIsRevokedTheSameDayItIsNoLongerNeeded"
					"todo":        "Written offboarding runbook, yearly tabletop, and an inventory check after removal. Test: Yearly tabletop of the offboarding steps, plus a check that removing a member in Terraform leaves no token in the inventory."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "accessIsRevokedTheSameDayItIsNoLongerNeeded"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"access-rights-are-declared-in-code-and-reviewed-quarterly": {
		"title": "Every access right (organization members, teams, Access policies, IAM bindings) is granted through one recorded process, declared in code and reviewed quarterly."
		"scf": [
			"IAC-04",
			"IAC-07",
			"IAC-17",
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
					"requirement": "accessRightsAreDeclaredInCodeAndReviewedQuarterly"
					"todo":        "Daily drift workflow plus the access:review task; one quarterly sign-off record. Test: The daily drift check (access:review) diffs the live members, teams, Access policies and IAM bindings against the declared Terraform state and fails on any difference; quarterly founder sign-off recorded as a work record."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "accessRightsAreDeclaredInCodeAndReviewedQuarterly"
					"todo":        "Daily drift workflow plus the access:review task; one quarterly sign-off record. Test: The daily drift check (access:review) diffs the live members, teams, Access policies and IAM bindings against the declared Terraform state and fails on any difference; quarterly founder sign-off recorded as a work record."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "accessRightsAreDeclaredInCodeAndReviewedQuarterly"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"accounts-are-inventoried-with-an-owner": {
		"title": "Every human and machine account on every platform is in one inventory with an owner and a purpose, validated quarterly."
		"scf": [
			"IAC-10",
			"IAC-10.1",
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
					"planned":     "periodic"
					"requirement": "accountsAreInventoriedWithAnOwner"
					"todo":        "Quarterly scheduled workflow 'accounts-inventory'; a difference opens one work record. Test: Scheduled workflow accounts-inventory diffs the inventory against provider APIs each quarter."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "accountsAreInventoriedWithAnOwner"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"administrator-rights-sit-only-on-dedicated-accounts": {
		"title": "Administrator rights exist only on dedicated administrator identities, never on the daily-use identity."
		"scf": [
			"IAC-10",
			"IAC-30",
			"IAC-30.3",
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
			"requirement": "administratorRightsSitOnlyOnDedicatedAccounts"
			"todo":        "Script comparing admin and owner lists with the inventory (replaces the manual quarterly check). Test: Script compares Workspace admin roles and GitHub organization owners with the inventory and fails on an administrator right held by a non-dedicated identity; quarterly founder check meanwhile."
		}
		"params": {}
	}
	"every-credential-is-unique-strong-and-rotated-on-a-date": {
		"title": "Every account and credential has a named owner and is a passkey, a manager-generated unique secret or a KMS-held secret, with a rotation date."
		"scf": [
			"IAC-06",
			"IAC-10",
			"IAC-14",
			"IAC-15",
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
					"requirement": "everyCredentialIsUniqueStrongAndRotatedOnADate"
					"todo":        "Weekly mise task identity:check in the weekly workflow plus the existing gitleaks scan; quarterly password-manager health review until the check covers it. Test: Weekly mise task identity:check reads Workspace 2-Step Verification enrolment and Access settings read-only and fails on a non-passkey/non-KMS credential or an overdue rotation; gitleaks stays as the secret scan."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyCredentialIsUniqueStrongAndRotatedOnADate"
					"todo":        "Weekly mise task identity:check in the weekly workflow plus the existing gitleaks scan; quarterly password-manager health review until the check covers it. Test: Weekly mise task identity:check reads Workspace 2-Step Verification enrolment and Access settings read-only and fails on a non-passkey/non-KMS credential or an overdue rotation; gitleaks stays as the secret scan."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyCredentialIsUniqueStrongAndRotatedOnADate"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"externally-exposed-applications-require-multi-factor-sign-in": {
		"title": "Every externally exposed application and every remote access path is reachable only after multi-factor sign-in, checked on a schedule."
		"scf": [
			"IAC-37",
			"IAC-37.6",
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
					"requirement": "externallyExposedApplicationsRequireMultiFactorSignIn"
					"todo":        "Weekly access:check plus the Terraform grep fitness function; until then the founder confirms the Workspace 2SV report monthly. Test: Weekly mise task access:check reads Cloudflare Access applications and Workspace 2SV enforcement; a grep-based fitness function over infrastructure/*.tf fails on a tunnel or ingress resource with no access policy."
				},
				{
					"kind":        "attestation"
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
	"privileged-accounts-use-more-than-one-factor": {
		"title": "Every administrative account on every platform requires multi-factor sign-in, read back weekly."
		"scf": [
			"IAC-37.5",
			"IAC-37.7",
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
					"requirement": "privilegedAccountsUseMoreThanOneFactor"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "privilegedAccountsUseMoreThanOneFactor"
					"todo":        "Weekly admin-mfa:check task; failure opens a work record. Test: Weekly mise task admin-mfa:check calls the GitHub API (two_factor_requirement_enabled) and the Workspace Admin SDK (is_enrolled_in_2sv); a failing run opens a work record."
				},
			]
		}
		"params": {}
	}
	"stored-passwords-are-salted-and-stretched": {
		"title": "No end-user password is stored by the organization, and any future store is salted and stretched."
		"scf": [
			"CRY-01",
			"IAC-10",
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
			"requirement": "storedPasswordsAreSaltedAndStretched"
			"todo":        "Quarterly manual check now (a work record per quarter); an automated realm policy check when anima has one. Test: Quarterly manual check that no repository adds a user table; for anima, an automated check of the identity realm hashing policy once it exists."
		}
		"params": {}
	}
}
