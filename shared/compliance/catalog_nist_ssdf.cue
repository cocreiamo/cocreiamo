// The catalog NIST Secure Software Development Framework (SP 800-218): its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"nist-ssdf": {
		"name":    "NIST Secure Software Development Framework (SP 800-218)"
		"version": "Version 1.1 (2022-02)"
		"read":    "2026-12-09"
		"items": {
			"PO.1.1": {
				"title":   "Security requirements for the development infrastructure and process are documented and maintained"
				"level":   "po-prepare-the-organization"
				"control": "development-infrastructure-security-requirements-are-documented-and-tested"
			}
			"PO.1.2": {
				"title":   "Security requirements for software we write are documented and maintained"
				"level":   "po-prepare-the-organization"
				"control": "software-security-requirements-are-documented-per-product-and-tested"
			}
			"PO.1.3": {
				"title":   "Security requirements are passed to third parties supplying components"
				"level":   "po-prepare-the-organization"
				"control": "source-of-each-component-is-evaluated-before-trust"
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
			"PO.2.1": {
				"title":   "Roles and responsibilities cover every part of the software life cycle"
				"level":   "po-prepare-the-organization"
				"control": "each-team-has-one-named-person-responsible-for-security"
			}
			"PO.2.2": {
				"title":   "Role-based training is given to everyone with a secure development role"
				"level":   "po-prepare-the-organization"
				"control": "security-training-is-given-on-a-regular-cadence"
			}
			"PO.2.3": {
				"title":   "Management commitment to secure development is stated and conveyed"
				"level":   "po-prepare-the-organization"
				"control": "the-founders-commitment-to-secure-development-is-recorded-and-reviewed-yearly"
			}
			"PO.3.1": {
				"title":   "The tools or tool types of each toolchain are specified and how they connect"
				"level":   "po-prepare-the-organization"
				"control": "every-build-input-is-pinned"
			}
			"PO.3.2": {
				"title":   "Tools and toolchains are deployed, operated and maintained securely"
				"level":   "po-prepare-the-organization"
				"control": "workflows-secure"
			}
			"PO.3.3": {
				"title":   "Tools produce records that show secure development practice"
				"level":   "po-prepare-the-organization"
				"control": "every-security-tool-leaves-a-retained-record"
			}
			"PO.4.1": {
				"title":   "Criteria for software security checks are defined and tracked"
				"level":   "po-prepare-the-organization"
				"control": "security-check-criteria-are-defined-and-tracked"
			}
			"PO.4.2": {
				"title":   "The information supporting the criteria is gathered and safeguarded"
				"level":   "po-prepare-the-organization"
				"control": "security-evidence-is-retained-for-the-support-period"
			}
			"PO.5.1": {
				"title":   "Each development environment is separated and protected"
				"level":   "po-prepare-the-organization"
				"control": "a-workflow-that-checks-a-pull-request-holds-no-secret"
			}
			"PO.5.2": {
				"title":   "Development endpoints are secured and hardened on a risk basis"
				"level":   "po-prepare-the-organization"
				"control": "work-devices-follow-one-security-baseline"
			}
			"PS.1.1": {
				"title":   "All code is stored under least privilege"
				"level":   "ps-protect-the-software"
				"control": "pushed-branch-is-never-rewritten"
			}
			"PS.2.1": {
				"title":   "Integrity verification information is available to acquirers"
				"level":   "ps-protect-the-software"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"PS.3.1": {
				"title":   "Files and data of each release are archived securely"
				"level":   "ps-protect-the-software"
				"control": "releases-are-archived-read-only-for-the-support-period"
			}
			"PS.3.2": {
				"title":   "Provenance data of every component of a release is kept and shared, for example as an SBOM"
				"level":   "ps-protect-the-software"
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
			"PW.1.1": {
				"title":   "Risk modelling such as threat modelling assesses the security risk of the software"
				"level":   "pw-produce-well-secured-software"
				"control": "technical-threat-model-is-done-for-new-or-changed-functions"
			}
			"PW.1.2": {
				"title":   "Security requirements, risks and design decisions are tracked and maintained"
				"level":   "pw-produce-well-secured-software"
				"control": "traceability"
			}
			"PW.1.3": {
				"title":   "Standardised security features and services are used where appropriate"
				"level":   "pw-produce-well-secured-software"
				"control": "security-features-use-standard-services-and-never-home-made-code"
			}
			"PW.2.1": {
				"title":   "The design is reviewed by someone not involved in it, or by automated process"
				"level":   "pw-produce-well-secured-software"
				"control": "high-risk-code-is-reviewed-for-security"
			}
			"PW.4.1": {
				"title":   "Well-secured third-party components are acquired and maintained"
				"level":   "pw-produce-well-secured-software"
				"control": "source-of-each-component-is-evaluated-before-trust"
			}
			"PW.4.2": {
				"title":   "Well-secured components are built in-house where third-party ones do not fit"
				"level":   "pw-produce-well-secured-software"
				"control": "a-component-is-built-in-house-only-with-a-recorded-reason"
			}
			"PW.4.4": {
				"title":   "Third-party components are verified against our requirements through their life"
				"level":   "pw-produce-well-secured-software"
				"control": "artefacts-and-dependencies-are-scanned-for-known-vulnerabilities"
			}
			"PW.5.1": {
				"title":   "Secure coding practices fitting the language and environment are followed"
				"level":   "pw-produce-well-secured-software"
				"control": "secure-coding-rules-exist-per-language-and-framework"
			}
			"PW.6.1": {
				"title":   "Compilers, interpreters and build tools that improve executable security are used"
				"level":   "pw-produce-well-secured-software"
				"control": "build-tools-run-with-their-security-features-on"
			}
			"PW.6.2": {
				"title":   "The security features of those tools are chosen, configured and used as approved"
				"level":   "pw-produce-well-secured-software"
				"control": "build-tools-run-with-their-security-features-on"
			}
			"PW.7.1": {
				"title":   "It is decided whether code review or code analysis is needed, and which"
				"level":   "pw-produce-well-secured-software"
				"control": "code-scanning-runs-on-every-change-and-weekly"
			}
			"PW.7.2": {
				"title":   "Review and analysis follow secure coding standards and findings are triaged"
				"level":   "pw-produce-well-secured-software"
				"control": "a-code-scanning-alert-past-its-patch-time-becomes-a-work-record"
			}
			"PW.8.1": {
				"title":   "It is decided whether executable code testing is needed, and which types"
				"level":   "pw-produce-well-secured-software"
				"control": "the-security-test-types-per-component-type-are-decided-and-written"
			}
			"PW.8.2": {
				"title":   "Tests are scoped, run and documented, and findings are triaged"
				"level":   "pw-produce-well-secured-software"
				"control": "parsers-are-fuzzed-on-change-and-weekly"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"PW.9.1": {
				"title":   "A secure baseline is defined so default settings are secure"
				"level":   "pw-produce-well-secured-software"
				"control": "environments-are-hardened-to-a-baseline"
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
			"PW.9.2": {
				"title":   "The default settings are implemented and documented for administrators"
				"level":   "pw-produce-well-secured-software"
				"control": "every-product-setting-has-a-secure-default-and-is-documented"
			}
			"RV.1.1": {
				"title":   "Information on vulnerabilities is gathered from acquirers, users and public sources and credible reports are investigated"
				"level":   "rv-respond-to-vulnerabilities"
				"control": "artefacts-and-dependencies-are-scanned-for-known-vulnerabilities"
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
			"RV.1.2": {
				"title":   "Code is reviewed, analysed or tested to find undetected vulnerabilities"
				"level":   "rv-respond-to-vulnerabilities"
				"control": "code-scanning-runs-on-every-change-and-weekly"
			}
			"RV.1.3": {
				"title":   "A policy covers vulnerability disclosure and remediation, with roles and processes"
				"level":   "rv-respond-to-vulnerabilities"
				"control": "every-security-policy-names-private-reporting"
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
			"RV.2.1": {
				"title":   "Each vulnerability is analysed to gather what is needed to plan the response"
				"level":   "rv-respond-to-vulnerabilities"
				"control": "every-vulnerability-is-analysed-for-severity-and-exploitability-before-its-response"
			}
			"RV.2.2": {
				"title":   "A risk response is planned and implemented for each vulnerability"
				"level":   "rv-respond-to-vulnerabilities"
				"control": "a-vulnerability-is-fixed-or-mitigated-within-the-time-of-its-severity"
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
			"RV.3.1": {
				"title":   "The root cause of each vulnerability is analysed"
				"level":   "rv-respond-to-vulnerabilities"
				"control": "every-closed-vulnerability-states-its-root-cause"
			}
			"RV.3.2": {
				"title":   "Root causes are analysed over time to find patterns"
				"level":   "rv-respond-to-vulnerabilities"
				"control": "recurring-vulnerability-root-causes-are-reviewed-each-quarter"
			}
			"RV.3.3": {
				"title":   "The software is searched for similar vulnerabilities to remove a class of them"
				"level":   "rv-respond-to-vulnerabilities"
				"control": "a-fixed-vulnerability-is-searched-for-in-all-code-and-gets-a-scanner-rule"
			}
			"RV.3.4": {
				"title":   "The development process is reviewed and updated so a root cause does not recur"
				"level":   "rv-respond-to-vulnerabilities"
				"control": "incident-is-recorded-before-any-fix-and-closed-with-a-protection"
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
		}
	}
}
