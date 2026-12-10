// The catalog OpenSSF Best Practices Badge: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"best-practices-badge": {
		"name":    "OpenSSF Best Practices Badge"
		"version": "criteria pages 0, 1 and 2 of 2026-12-09"
		"read":    "2026-12-09"
		"items": {
			"BP-description_good": {
				"title":   "Project says what it does, for whom"
				"level":   "passing"
				"control": "every-distributed-component-documents-what-it-is-how-to-install-and-use-it-and-its-actors"
			}
			"BP-interact": {
				"title":   "How to obtain, give feedback and contribute is stated"
				"level":   "passing"
				"control": "the-contribution-process-is-documented-and-enforced-by-named-checks"
			}
			"BP-contribution": {
				"title":   "The process for contributions is explained"
				"level":   "passing"
				"control": "the-contribution-process-is-documented-and-enforced-by-named-checks"
			}
			"BP-contribution_requirements": {
				"title":   "What a contribution must meet is stated"
				"level":   "passing"
				"control": "the-contribution-process-is-documented-and-enforced-by-named-checks"
			}
			"BP-floss_license": {
				"title":   "The software is under an open licence"
				"level":   "passing"
				"control": "every-file-licensed"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-floss_license_osi": {
				"title":   "The licence is OSI-approved"
				"level":   "passing"
				"control": "every-file-licensed"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-license_location": {
				"title":   "The licence is in a standard place"
				"level":   "passing"
				"control": "every-file-licensed"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-documentation_basics": {
				"title":   "Basic documentation exists"
				"level":   "passing"
				"control": "every-distributed-component-documents-what-it-is-how-to-install-and-use-it-and-its-actors"
			}
			"BP-documentation_interface": {
				"title":   "Documentation covers the external interface"
				"level":   "passing"
				"control": "every-boundary-between-components-is-declared-and-has-a-contract-test"
			}
			"BP-sites_https": {
				"title":   "Project sites use encrypted transport"
				"level":   "passing"
				"control": "links-in-documents-resolve"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-discussion": {
				"title":   "A searchable discussion channel exists"
				"level":   "passing"
				"control": "a-public-repository-has-a-public-channel-for-issues-and-proposed-changes"
			}
			"BP-english": {
				"title":   "Documentation and reports can be handled in English"
				"level":   "passing"
				"control": "repository-text-is-english"
			}
			"BP-maintained": {
				"title":   "The project is maintained"
				"level":   "passing"
				"control": "every-released-product-declares-a-support-period-of-five-years-and-an-upgrade-path"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-repo_public": {
				"title":   "The source repository is public"
				"level":   "passing"
				"control": "the-project-repository-is-public-at-one-stable-address-in-a-distributed-vcs"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-repo_track": {
				"title":   "The repository tracks who changed what and when"
				"level":   "passing"
				"control": "main-branch-protected"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-repo_interim": {
				"title":   "Interim versions are visible, not only releases"
				"level":   "passing"
				"control": "public-mirrors-start-from-green-or-release-tags"
			}
			"BP-repo_distributed": {
				"title":   "A distributed version control tool is used"
				"level":   "passing"
				"control": "the-project-repository-is-public-at-one-stable-address-in-a-distributed-vcs"
			}
			"BP-version_unique": {
				"title":   "Each release has a unique version"
				"level":   "passing"
				"control": "components-are-versioned-independently"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-version_semver": {
				"title":   "Versions follow a common scheme"
				"level":   "passing"
				"control": "components-are-versioned-independently"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-version_tags": {
				"title":   "Releases are tagged"
				"level":   "passing"
				"control": "components-are-versioned-independently"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-release_notes": {
				"title":   "Each release has notes"
				"level":   "passing"
				"control": "every-release-carries-a-changelog-of-functional-and-security-changes"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-release_notes_vulns": {
				"title":   "Notes name the fixed vulnerabilities"
				"level":   "passing"
				"control": "fixed-vulnerabilities-are-published-as-advisories-with-vex-and-credit"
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
			"BP-report_process": {
				"title":   "A process for bug reports exists"
				"level":   "passing"
				"control": "a-public-repository-has-a-public-channel-for-issues-and-proposed-changes"
			}
			"BP-report_tracker": {
				"title":   "A tracker for reports exists"
				"level":   "passing"
				"control": "a-public-repository-has-a-public-channel-for-issues-and-proposed-changes"
			}
			"BP-report_responses": {
				"title":   "Bug reports get a response"
				"level":   "passing"
				"control": "public-reports-get-a-response-within-fourteen-days"
			}
			"BP-enhancement_responses": {
				"title":   "Enhancement requests get a response"
				"level":   "passing"
				"control": "public-reports-get-a-response-within-fourteen-days"
			}
			"BP-report_archive": {
				"title":   "Reports are kept in a searchable archive"
				"level":   "passing"
				"control": "a-public-repository-has-a-public-channel-for-issues-and-proposed-changes"
			}
			"BP-vulnerability_report_process": {
				"title":   "A way to report vulnerabilities is published"
				"level":   "passing"
				"control": "every-security-policy-names-private-reporting"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-vulnerability_report_private": {
				"title":   "Private reports are possible"
				"level":   "passing"
				"control": "every-security-policy-names-private-reporting"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-vulnerability_report_response": {
				"title":   "A report gets an initial answer in time"
				"level":   "passing"
				"control": "every-security-policy-names-private-reporting"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-build": {
				"title":   "A working build system exists"
				"level":   "passing"
				"control": "the-monorepo-builds-from-source-with-one-command"
			}
			"BP-build_common_tools": {
				"title":   "The build uses common tools"
				"level":   "passing"
				"control": "the-monorepo-builds-from-source-with-one-command"
			}
			"BP-build_floss_tools": {
				"title":   "The build can use open tools"
				"level":   "passing"
				"control": "the-monorepo-builds-from-source-with-one-command"
			}
			"BP-test": {
				"title":   "An automated test suite exists"
				"level":   "passing"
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
			"BP-test_invocation": {
				"title":   "Tests run in a standard way"
				"level":   "passing"
				"control": "a-new-developer-builds-and-tests-from-a-fresh-clone-with-the-documented-commands"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-test_most": {
				"title":   "Tests cover most of the code or functions"
				"level":   "passing"
				"control": "statement-coverage-has-a-floor"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-test_continuous_integration": {
				"title":   "Tests run in continuous integration"
				"level":   "passing"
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
			"BP-test_policy": {
				"title":   "A policy asks for tests with new functions"
				"level":   "passing"
				"control": "a-change-that-alters-behaviour-adds-or-updates-an-automated-test"
			}
			"BP-tests_are_added": {
				"title":   "Recent functions came with tests"
				"level":   "passing"
				"control": "a-change-that-alters-behaviour-adds-or-updates-an-automated-test"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-tests_documented_added": {
				"title":   "The test policy is documented"
				"level":   "passing"
				"control": "a-change-that-alters-behaviour-adds-or-updates-an-automated-test"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-warnings": {
				"title":   "Compiler or linter warnings are enabled"
				"level":   "passing"
				"control": "code-linted"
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
			"BP-warnings_fixed": {
				"title":   "Warnings are fixed"
				"level":   "passing"
				"control": "code-linted"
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
			"BP-warnings_strict": {
				"title":   "Strict warnings are used where practical"
				"level":   "passing"
				"control": "code-linted"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-know_secure_design": {
				"title":   "A developer knows secure design"
				"level":   "passing"
				"control": "secure-design-principles-and-vulnerability-classes-name-their-requirement-and-test"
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
			"BP-know_common_errors": {
				"title":   "A developer knows common errors"
				"level":   "passing"
				"control": "secure-design-principles-and-vulnerability-classes-name-their-requirement-and-test"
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
			"BP-crypto_published": {
				"title":   "Only published cryptography is used"
				"level":   "passing"
				"control": "only-published-vetted-cryptographic-algorithms-and-libraries-are-used"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-crypto_call": {
				"title":   "Cryptography is called, not rewritten"
				"level":   "passing"
				"control": "only-published-vetted-cryptographic-algorithms-and-libraries-are-used"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-crypto_floss": {
				"title":   "Cryptography can be done with open software"
				"level":   "passing"
				"control": "only-published-vetted-cryptographic-algorithms-and-libraries-are-used"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-crypto_keylength": {
				"title":   "Key lengths meet current minimums"
				"level":   "passing"
				"control": "cryptographic-defaults-meet-nist-minimums-through-2030"
			}
			"BP-crypto_working": {
				"title":   "No broken algorithm is the default"
				"level":   "passing"
				"control": "no-broken-or-weak-cryptographic-algorithm-is-a-default"
			}
			"BP-crypto_weaknesses": {
				"title":   "No algorithm with known serious weakness is relied on"
				"level":   "passing"
				"control": "no-broken-or-weak-cryptographic-algorithm-is-a-default"
			}
			"BP-crypto_pfs": {
				"title":   "Forward secrecy is offered for key agreement"
				"level":   "passing"
				"control": "every-tls-endpoint-offers-forward-secrecy"
			}
			"BP-crypto_password_storage": {
				"title":   "Stored passwords are salted and stretched"
				"level":   "passing"
				"control": "stored-passwords-are-salted-and-stretched"
			}
			"BP-crypto_random": {
				"title":   "Keys come from a secure random source"
				"level":   "passing"
				"control": "keys-and-nonces-come-from-a-secure-random-source"
			}
			"BP-delivery_mitm": {
				"title":   "Delivery resists a man in the middle"
				"level":   "passing"
				"control": "every-delivery-channel-resists-a-man-in-the-middle"
			}
			"BP-delivery_unsigned": {
				"title":   "No hash is fetched over an unprotected channel"
				"level":   "passing"
				"control": "every-delivery-channel-resists-a-man-in-the-middle"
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
			"BP-vulnerabilities_fixed_60_days": {
				"title":   "Medium vulnerabilities are fixed within 60 days"
				"level":   "passing"
				"control": "known-vulnerabilities-are-patched-within-the-fixed-times"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-vulnerabilities_critical_fixed": {
				"title":   "Critical vulnerabilities are fixed quickly"
				"level":   "passing"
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
			"BP-no_leaked_credentials": {
				"title":   "No valid private credential is public"
				"level":   "passing"
				"control": "check-task-scans-history-for-committed-secrets"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-static_analysis": {
				"title":   "A static code analysis tool runs"
				"level":   "passing"
				"control": "code-scanning-runs-on-every-change-and-weekly"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-static_analysis_common_vulnerabilities": {
				"title":   "Analysis looks for common vulnerabilities"
				"level":   "passing"
				"control": "code-scanning-runs-on-every-change-and-weekly"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-static_analysis_fixed": {
				"title":   "Findings of analysis are fixed"
				"level":   "passing"
				"control": "known-vulnerabilities-are-patched-within-the-fixed-times"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-static_analysis_often": {
				"title":   "Analysis runs on every release at least"
				"level":   "passing"
				"control": "code-scanning-runs-on-every-change-and-weekly"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-dynamic_analysis": {
				"title":   "A dynamic analysis tool runs"
				"level":   "passing"
				"control": "parsers-are-fuzzed-on-change-and-weekly"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-dynamic_analysis_unsafe": {
				"title":   "Memory-unsafe code is also analysed with a memory tool"
				"level":   "passing"
				"control": "parsers-are-fuzzed-on-change-and-weekly"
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
			"BP-dynamic_analysis_enable_assertions": {
				"title":   "Assertions are enabled in dynamic analysis"
				"level":   "passing"
				"control": "parsers-are-fuzzed-on-change-and-weekly"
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
			"BP-dynamic_analysis_fixed": {
				"title":   "Findings of dynamic analysis are fixed"
				"level":   "passing"
				"control": "known-vulnerabilities-are-patched-within-the-fixed-times"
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
			"BP-dco": {
				"title":   "Contributors assert their right to contribute"
				"level":   "silver"
				"control": "every-contribution-carries-a-signed-cla-by-a-required-check"
			}
			"BP-governance": {
				"title":   "Governance is documented"
				"level":   "silver"
				"control": "project-governance-roles-and-duties-are-documented-publicly"
			}
			"BP-code_of_conduct": {
				"title":   "A code of conduct exists"
				"level":   "silver"
				"control": "a-code-of-conduct-with-a-reachable-contact-is-published"
			}
			"BP-roles_responsibilities": {
				"title":   "Roles and duties are documented"
				"level":   "silver"
				"control": "project-governance-roles-and-duties-are-documented-publicly"
			}
			"BP-access_continuity": {
				"title":   "The project survives the loss of one key person"
				"level":   "silver"
				"control": "the-project-continues-within-a-week-if-the-founder-is-lost"
			}
			"BP-bus_factor": {
				"title":   "At least two people could continue the project"
				"level":   "silver"
				"control": "the-project-continues-within-a-week-if-the-founder-is-lost"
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
			"BP-documentation_roadmap": {
				"title":   "A roadmap is published"
				"level":   "silver"
				"control": "a-roadmap-of-the-next-year-is-published-and-current"
			}
			"BP-documentation_architecture": {
				"title":   "The architecture is documented"
				"level":   "silver"
				"control": "links-in-documents-resolve"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-documentation_security": {
				"title":   "Security expectations are documented"
				"level":   "silver"
				"control": "every-released-product-declares-a-support-period-of-five-years-and-an-upgrade-path"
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
			"BP-documentation_quick_start": {
				"title":   "A quick start exists"
				"level":   "silver"
				"control": "a-new-developer-builds-and-tests-from-a-fresh-clone-with-the-documented-commands"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-documentation_current": {
				"title":   "Documentation is current"
				"level":   "silver"
				"control": "links-in-documents-resolve"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-documentation_achievements": {
				"title":   "The badge is shown in the documentation"
				"level":   "silver"
				"control": "earned-achievements-are-linked-from-the-readme"
			}
			"BP-accessibility_best_practices": {
				"title":   "Accessibility practices are followed"
				"level":   "silver"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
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
			"BP-internationalization": {
				"title":   "Internationalisation practices are followed"
				"level":   "silver"
				"control": "user-facing-text-is-localizable-or-declared-not-applicable"
			}
			"BP-sites_password_security": {
				"title":   "Sites store passwords safely"
				"level":   "silver"
				"control": "passwords-are-never-stored-outside-the-identity-provider-and-then-only-with-a-slow"
			}
			"BP-maintenance_or_update": {
				"title":   "An end-of-support notice or maintenance is stated"
				"level":   "silver"
				"control": "every-released-product-declares-a-support-period-of-five-years-and-an-upgrade-path"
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
			"BP-vulnerability_report_credit": {
				"title":   "Reporters of vulnerabilities are credited"
				"level":   "silver"
				"control": "fixed-vulnerabilities-are-published-as-advisories-with-vex-and-credit"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-vulnerability_response_process": {
				"title":   "A process answers vulnerability reports"
				"level":   "silver"
				"control": "a-reportable-vulnerability-or-incident-is-notified-within-its-legal-clock"
				"narrows": {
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
			}
			"BP-coding_standards": {
				"title":   "Coding standards are stated"
				"level":   "silver"
				"control": "every-language-in-the-repositories-has-a-named-style-guide"
			}
			"BP-coding_standards_enforced": {
				"title":   "Coding standards are enforced automatically"
				"level":   "silver"
				"control": "code-linted"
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
			"BP-build_standard_variables": {
				"title":   "The build honours standard variables"
				"level":   "silver"
				"control": "a-compiled-product-follows-the-standard-build-and-install-conventions"
			}
			"BP-build_preserve_debug": {
				"title":   "The build can keep debug information"
				"level":   "silver"
				"control": "a-compiled-product-follows-the-standard-build-and-install-conventions"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-build_non_recursive": {
				"title":   "The build is not recursive in a harmful way"
				"level":   "silver"
				"control": "the-monorepo-builds-from-source-with-one-command"
			}
			"BP-build_repeatable": {
				"title":   "The build is repeatable"
				"level":   "silver"
				"control": "a-released-artifact-rebuilds-bit-for-bit"
			}
			"BP-installation_common": {
				"title":   "Installation uses a common way"
				"level":   "silver"
				"control": "a-compiled-product-follows-the-standard-build-and-install-conventions"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-installation_standard_variables": {
				"title":   "Installation honours standard variables"
				"level":   "silver"
				"control": "a-compiled-product-follows-the-standard-build-and-install-conventions"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-installation_development_quick": {
				"title":   "A quick development setup exists"
				"level":   "silver"
				"control": "a-new-developer-builds-and-tests-from-a-fresh-clone-with-the-documented-commands"
			}
			"BP-external_dependencies": {
				"title":   "External dependencies are listed"
				"level":   "silver"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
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
			"BP-dependency_monitoring": {
				"title":   "Dependencies are watched for known vulnerabilities"
				"level":   "silver"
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
			"BP-updateable_reused_components": {
				"title":   "Reused components can be updated"
				"level":   "silver"
				"control": "dependency-updates-are-proposed-automatically"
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
			"BP-interfaces_current": {
				"title":   "Interface documentation is current"
				"level":   "silver"
				"control": "code-linted"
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
			"BP-automated_integration_testing": {
				"title":   "Integration tests run automatically"
				"level":   "silver"
				"control": "required-checks-run-in-the-merge-queue-and-are-never-skipped"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-regression_tests_added50": {
				"title":   "Half of the fixed defects got a regression test"
				"level":   "silver"
				"control": "a-change-that-alters-behaviour-adds-or-updates-an-automated-test"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-test_statement_coverage80": {
				"title":   "Statement coverage reaches 80 percent"
				"level":   "silver"
				"control": "statement-coverage-has-a-floor"
			}
			"BP-test_policy_mandated": {
				"title":   "The test policy is mandatory"
				"level":   "silver"
				"control": "a-change-that-alters-behaviour-adds-or-updates-an-automated-test"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-implement_secure_design": {
				"title":   "Secure design principles are applied"
				"level":   "silver"
				"control": "secure-design-principles-and-vulnerability-classes-name-their-requirement-and-test"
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
			"BP-crypto_algorithm_agility": {
				"title":   "Algorithms can be changed"
				"level":   "silver"
				"control": "a-cryptographic-inventory-is-generated-checked-and-algorithms-are-replaceable"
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
			"BP-crypto_credential_agility": {
				"title":   "Credentials can be changed without a rebuild"
				"level":   "silver"
				"control": "credentials-rotate"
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
			"BP-crypto_used_network": {
				"title":   "Network use of cryptography is current"
				"level":   "silver"
				"control": "every-served-zone-enforces-https-hsts-and-modern-tls-from-code"
				"narrows": {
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
			}
			"BP-crypto_tls12": {
				"title":   "Transport security is at least version 1.2"
				"level":   "silver"
				"control": "every-served-zone-enforces-https-hsts-and-modern-tls-from-code"
				"narrows": {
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
			}
			"BP-crypto_certificate_verification": {
				"title":   "Certificates are verified"
				"level":   "silver"
				"control": "no-code-disables-tls-certificate-verification"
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
			"BP-crypto_verification_private": {
				"title":   "Private verification data stays private"
				"level":   "silver"
				"control": "no-code-disables-tls-certificate-verification"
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
			"BP-signed_releases": {
				"title":   "Releases are signed"
				"level":   "silver"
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
			"BP-version_tags_signed": {
				"title":   "Version tags are signed"
				"level":   "silver"
				"control": "every-version-tag-is-signed-and-verifiable"
			}
			"BP-input_validation": {
				"title":   "Input is validated against an allow list"
				"level":   "silver"
				"control": "every-input-of-a-service-is-validated-against-its-declared-allowlist-schema"
				"narrows": {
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
			}
			"BP-hardening": {
				"title":   "Hardening mechanisms are used"
				"level":   "silver"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-assurance_case": {
				"title":   "An assurance case is written"
				"level":   "silver"
				"control": "secure-design-principles-and-vulnerability-classes-name-their-requirement-and-test"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-contributors_unassociated": {
				"title":   "Two or more significant contributors are unassociated"
				"level":   "gold"
				"control": "unattainable-badge-criteria-are-declared-exceptions"
			}
			"BP-copyright_per_file": {
				"title":   "Each file states its copyright"
				"level":   "gold"
				"control": "every-file-licensed"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-license_per_file": {
				"title":   "Each file states its licence"
				"level":   "gold"
				"control": "every-file-licensed"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-small_tasks": {
				"title":   "Small tasks are tagged for newcomers"
				"level":   "gold"
				"control": "the-contribution-process-is-documented-and-enforced-by-named-checks"
			}
			"BP-require_2FA": {
				"title":   "Two-factor sign-in is required of developers"
				"level":   "gold"
				"control": "every-administrator-signs-in-with-a-passkey-through-the-single-identity-provider-and-every"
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
			"BP-secure_2FA": {
				"title":   "Two-factor sign-in is resistant to impersonation"
				"level":   "gold"
				"control": "every-administrator-signs-in-with-a-passkey-through-the-single-identity-provider-and-every"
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
			"BP-code_review_standards": {
				"title":   "Code review standards are documented"
				"level":   "gold"
				"control": "the-contribution-process-is-documented-and-enforced-by-named-checks"
			}
			"BP-two_person_review": {
				"title":   "Another person reviews each change"
				"level":   "gold"
				"control": "every-change-is-reviewed-by-an-independent-reviewer-before-merge"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-build_reproducible": {
				"title":   "The build is reproducible"
				"level":   "gold"
				"control": "a-released-artifact-rebuilds-bit-for-bit"
			}
			"BP-test_statement_coverage90": {
				"title":   "Statement coverage reaches 90 percent"
				"level":   "gold"
				"control": "statement-coverage-has-a-floor"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-test_branch_coverage80": {
				"title":   "Branch coverage reaches 80 percent"
				"level":   "gold"
				"control": "statement-coverage-has-a-floor"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-hardened_site": {
				"title":   "The project site sets hardening headers"
				"level":   "gold"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"BP-security_review": {
				"title":   "A security review of the code was done"
				"level":   "gold"
				"control": "every-released-component-has-a-dated-security-assessment-and-threat-model"
				"narrows": {
					"component": "public-monorepo"
				}
			}
		}
	}
}
