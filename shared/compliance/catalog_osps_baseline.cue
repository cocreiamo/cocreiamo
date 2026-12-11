// The catalog OpenSSF OSPS Baseline: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"osps-baseline": {
		"name":    "OpenSSF OSPS Baseline"
		"version": "v2026.08.28"
		"read":    "2026-12-09"
		"items": {
			"OSPS-AC-01.01": {
				"title":   "Multi-factor sign-in for access to sensitive resources"
				"level":   "level-1"
				"control": "every-administrator-signs-in-with-a-passkey-through-the-single-identity-provider-and-every"
				"narrows": {
					"component": "organization"
				}
			}
			"OSPS-AC-02.01": {
				"title":   "New collaborators get the lowest permission by default"
				"level":   "level-1"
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
			"OSPS-AC-03.01": {
				"title":   "No direct commit to the primary branch"
				"level":   "level-1"
				"control": "main-branch-protected"
			}
			"OSPS-AC-03.02": {
				"title":   "The primary branch cannot be deleted without confirmation"
				"level":   "level-1"
				"control": "main-branch-protected"
			}
			"OSPS-AC-04.01": {
				"title":   "Pipeline tasks get the lowest permission by default"
				"level":   "level-2"
				"control": "workflows-declare-minimal-permissions"
			}
			"OSPS-AC-04.02": {
				"title":   "Each pipeline job holds only the permissions it needs"
				"level":   "level-3"
				"control": "workflows-declare-minimal-permissions"
			}
			"OSPS-BR-01.01": {
				"title":   "Untrusted pipeline metadata is cleaned before use"
				"level":   "level-1"
				"control": "workflow-shell-holds-no-expression"
			}
			"OSPS-BR-01.03": {
				"title":   "Untrusted code never meets privileged credentials"
				"level":   "level-1"
				"control": "a-workflow-that-checks-a-pull-request-holds-no-secret"
			}
			"OSPS-BR-01.04": {
				"title":   "Inputs of trusted collaborators are cleaned too"
				"level":   "level-3"
				"control": "workflow-shell-holds-no-expression"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-BR-02.01": {
				"title":   "Each release has a unique identifier"
				"level":   "level-2"
				"control": "components-are-versioned-independently"
			}
			"OSPS-BR-02.02": {
				"title":   "Every release asset is tied to that identifier"
				"level":   "level-3"
				"control": "released-artefacts-are-referenced-by-digest"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"OSPS-BR-03.01": {
				"title":   "Official addresses are served over encrypted channels"
				"level":   "level-1"
				"control": "links-in-documents-resolve"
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
			"OSPS-BR-03.02": {
				"title":   "Distribution channels are protected from tampering"
				"level":   "level-1"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"OSPS-BR-04.01": {
				"title":   "A changelog is published with each release"
				"level":   "level-2"
				"control": "every-release-carries-a-changelog-of-functional-and-security-changes"
			}
			"OSPS-BR-05.01": {
				"title":   "Dependencies are handled by standard tooling"
				"level":   "level-2"
				"control": "every-dependency-pinned"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-BR-06.01": {
				"title":   "Releases are signed or listed in a signed manifest"
				"level":   "level-2"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"OSPS-BR-07.01": {
				"title":   "No unencrypted secret is in version control"
				"level":   "level-1"
				"control": "check-task-scans-history-for-committed-secrets"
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
			"OSPS-BR-07.02": {
				"title":   "A policy of secrets management is written"
				"level":   "level-3"
				"control": "secrets-have-a-written-policy-with-rotation"
			}
			"OSPS-DO-01.01": {
				"title":   "User guides describe the basic functions"
				"level":   "level-1"
				"control": "a-release-ships-a-user-guide"
			}
			"OSPS-DO-02.01": {
				"title":   "A guide says how to report a defect"
				"level":   "level-1"
				"control": "a-guide-tells-how-to-report-a-defect"
			}
			"OSPS-DO-03.01": {
				"title":   "Instructions show how to verify the integrity of a release"
				"level":   "level-3"
				"control": "a-release-documents-how-to-verify-it"
			}
			"OSPS-DO-03.02": {
				"title":   "Instructions show who made a release"
				"level":   "level-3"
				"control": "a-release-documents-how-to-verify-it"
			}
			"OSPS-DO-04.01": {
				"title":   "The scope and duration of support are stated"
				"level":   "level-3"
				"control": "each-release-states-scope-and-five-year-support"
			}
			"OSPS-DO-05.01": {
				"title":   "The end of security updates is announced"
				"level":   "level-3"
				"control": "each-release-states-scope-and-five-year-support"
			}
			"OSPS-DO-06.01": {
				"title":   "The choice and tracking of dependencies are described"
				"level":   "level-2"
				"control": "the-contribution-process-is-documented-and-enforced-by-named-checks"
			}
			"OSPS-DO-07.01": {
				"title":   "Instructions say how to build from source"
				"level":   "level-2"
				"control": "a-new-developer-builds-and-tests-from-a-fresh-clone-with-the-documented-commands"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-GV-01.01": {
				"title":   "The members with access to sensitive resources are listed"
				"level":   "level-2"
				"control": "access-is-granted-by-declared-role-with-least-privilege-and-reviewed-against-live-state"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-GV-01.02": {
				"title":   "The roles and duties of members are described"
				"level":   "level-2"
				"control": "project-governance-roles-and-duties-are-documented-publicly"
			}
			"OSPS-GV-02.01": {
				"title":   "A public place for discussion exists"
				"level":   "level-1"
				"control": "a-public-repository-has-a-public-channel-for-issues-and-proposed-changes"
			}
			"OSPS-GV-03.01": {
				"title":   "The way to contribute is explained"
				"level":   "level-1"
				"control": "the-contribution-process-is-documented-and-enforced-by-named-checks"
			}
			"OSPS-GV-03.02": {
				"title":   "A contributor guide states what is acceptable"
				"level":   "level-2"
				"control": "the-contribution-process-is-documented-and-enforced-by-named-checks"
			}
			"OSPS-GV-04.01": {
				"title":   "A policy reviews collaborators before higher access"
				"level":   "level-3"
				"control": "nobody-gets-access-without-a-recorded-screening-signed-terms-and-confidentiality"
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
			"OSPS-LE-01.01": {
				"title":   "Contributors assert their right to contribute"
				"level":   "level-2"
				"control": "every-contribution-carries-a-signed-cla-by-a-required-check"
			}
			"OSPS-LE-02.01": {
				"title":   "The source licence is an open one"
				"level":   "level-1"
				"control": "every-file-licensed"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-LE-02.02": {
				"title":   "The licence of released assets is an open one"
				"level":   "level-1"
				"control": "every-released-asset-carries-its-open-licence-text"
			}
			"OSPS-LE-03.01": {
				"title":   "The source licence sits in a standard licence file"
				"level":   "level-1"
				"control": "every-file-licensed"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-LE-03.02": {
				"title":   "The licence travels with released assets"
				"level":   "level-1"
				"control": "every-released-asset-carries-its-open-licence-text"
			}
			"OSPS-QA-01.01": {
				"title":   "The repository is public at a stable address"
				"level":   "level-1"
				"control": "the-project-repository-is-public-at-one-stable-address-in-a-distributed-vcs"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-QA-01.02": {
				"title":   "The history of changes is public"
				"level":   "level-1"
				"control": "main-branch-protected"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-QA-02.01": {
				"title":   "The direct dependencies are listed in the repository"
				"level":   "level-1"
				"control": "every-dependency-pinned"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-QA-02.02": {
				"title":   "A bill of materials ships with compiled assets"
				"level":   "level-3"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-QA-03.01": {
				"title":   "Checks pass or are explicitly bypassed before the primary branch changes"
				"level":   "level-2"
				"control": "required-checks-run-in-the-merge-queue-and-are-never-skipped"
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
			"OSPS-QA-04.01": {
				"title":   "The codebases of the project are listed"
				"level":   "level-1"
				"control": "every-codebase-is-listed-and-enforces-requirements-as-strict-as-the-primary"
			}
			"OSPS-QA-04.02": {
				"title":   "Subprojects meet requirements at least as strict"
				"level":   "level-3"
				"control": "every-codebase-is-listed-and-enforces-requirements-as-strict-as-the-primary"
			}
			"OSPS-QA-05.01": {
				"title":   "No generated executable is in version control"
				"level":   "level-1"
				"control": "no-binary-artifact-is-in-version-control"
			}
			"OSPS-QA-05.02": {
				"title":   "No binary that cannot be reviewed is in version control"
				"level":   "level-1"
				"control": "no-binary-artifact-is-in-version-control"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-QA-06.01": {
				"title":   "The automated tests run before a change is accepted"
				"level":   "level-2"
				"control": "required-checks-run-in-the-merge-queue-and-are-never-skipped"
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
			"OSPS-QA-06.02": {
				"title":   "It is documented when and how tests run"
				"level":   "level-3"
				"control": "a-new-developer-builds-and-tests-from-a-fresh-clone-with-the-documented-commands"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-QA-06.03": {
				"title":   "A policy asks for tests with major changes"
				"level":   "level-3"
				"control": "a-change-that-alters-behaviour-adds-or-updates-an-automated-test"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-QA-07.01": {
				"title":   "A person other than the author approves before the merge"
				"level":   "level-3"
				"control": "every-change-is-reviewed-by-an-independent-reviewer-before-merge"
			}
			"OSPS-SA-01.01": {
				"title":   "Design documents show the actors and actions"
				"level":   "level-2"
				"control": "every-distributed-component-documents-what-it-is-how-to-install-and-use-it-and-its-actors"
			}
			"OSPS-SA-02.01": {
				"title":   "The external interfaces are described"
				"level":   "level-2"
				"control": "every-boundary-between-components-is-declared-and-has-a-contract-test"
			}
			"OSPS-SA-03.01": {
				"title":   "A security assessment is done"
				"level":   "level-2"
				"control": "every-released-component-has-a-dated-security-assessment-and-threat-model"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-SA-03.02": {
				"title":   "Threats and the attack surface are analysed"
				"level":   "level-3"
				"control": "every-released-component-has-a-dated-security-assessment-and-threat-model"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-VM-01.01": {
				"title":   "A disclosure policy with a time frame exists"
				"level":   "level-2"
				"control": "every-security-policy-names-private-reporting"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-VM-02.01": {
				"title":   "Security contacts are published"
				"level":   "level-1"
				"control": "every-security-policy-names-private-reporting"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-VM-03.01": {
				"title":   "A private channel for vulnerability reports exists"
				"level":   "level-2"
				"control": "every-security-policy-names-private-reporting"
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
			"OSPS-VM-04.01": {
				"title":   "Discovered vulnerabilities are published"
				"level":   "level-2"
				"control": "fixed-vulnerabilities-are-published-as-advisories-with-vex-and-credit"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-VM-04.02": {
				"title":   "A statement says which vulnerabilities do not affect us"
				"level":   "level-3"
				"control": "fixed-vulnerabilities-are-published-as-advisories-with-vex-and-credit"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-VM-05.01": {
				"title":   "A policy sets the limits to fix dependency findings"
				"level":   "level-3"
				"control": "known-vulnerabilities-are-patched-within-the-fixed-times"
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
			"OSPS-VM-05.02": {
				"title":   "A policy fixes dependency violations before a release"
				"level":   "level-3"
				"control": "artefacts-and-dependencies-are-scanned-for-known-vulnerabilities"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OSPS-VM-05.03": {
				"title":   "Automatic dependency checks block violations"
				"level":   "level-3"
				"control": "artefacts-and-dependencies-are-scanned-for-known-vulnerabilities"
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
			"OSPS-VM-06.01": {
				"title":   "A policy sets the limits to fix static-analysis findings"
				"level":   "level-3"
				"control": "known-vulnerabilities-are-patched-within-the-fixed-times"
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
			"OSPS-VM-06.02": {
				"title":   "Automatic static analysis blocks violations"
				"level":   "level-3"
				"control": "code-scanning-runs-on-every-change-and-weekly"
			}
		}
	}
}
