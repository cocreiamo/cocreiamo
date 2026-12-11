// The controls of the Secure Controls Framework domain VPM (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"a-known-vulnerability-is-patched-within-its-severity-time": {
		"title": "Every known vulnerability is fixed within the time set for its severity, and a late one is flagged automatically."
		"scf": [
			"VPM-06"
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
					"requirement": "aKnownVulnerabilityIsPatchedWithinItsSeverityTime"
					"todo":        "mise task vulnerabilities:overdue reading open Dependabot/OSV/CodeQL alerts via the repository API, run daily in the readiness workflow; opens one work record per late alert. Test: The task fails on any open alert older than its severity limit (fixture with one late and one in-time alert)."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aKnownVulnerabilityIsPatchedWithinItsSeverityTime"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"dependency-updates-are-proposed-automatically": {
		"title": "Every application, dependency, tool, action and image is proposed for update by an automated pull request when a fix or newer version exists, in every repository, and WordPress auto-updates are on."
		"scf": [
			"VPM-06.1",
			"VPM-08",
			"VPM-08.1",
			"VPM-08.3",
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
					"kind":        "test"
					"requirement": "dependencyUpdatesAreProposedAutomatically"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "dependencyUpdatesAreProposedAutomatically"
					"todo":        "Renovate with the shared preset including the vulnerability-alert rule, in every repository; WordPress auto-updates enabled per client site. Test: Existing test_dependency_updates_are_proposed_automatically, extended with a check that each repository's renovate config extends the shared preset; monthly manual check of WordPress auto-updates."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "dependencyUpdatesAreProposedAutomatically"
					"todo":        "Renovate with the shared preset including the vulnerability-alert rule, in every repository; WordPress auto-updates enabled per client site. Test: Existing test_dependency_updates_are_proposed_automatically, extended with a check that each repository's renovate config extends the shared preset; monthly manual check of WordPress auto-updates."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "dependencyUpdatesAreProposedAutomatically"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"operating-systems-in-use-update-themselves-or-are-declared-out-of-scope": {
		"title": "Every operating system the organization uses or relies on applies security updates automatically, or is declared out of scope in writing."
		"scf": [
			"VPM-08"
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
					"kind":        "attestation"
					"attestation": "work-devices-are-encrypted-locked-and-updated"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "operatingSystemsInUseUpdateThemselvesOrAreDeclaredOutOfScope"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"the-vulnerability-scan-fails-on-a-finding": {
		"title": "Known vulnerabilities in dependencies are found on every change, and the change fails when one is found."
		"scf": [
			"VPM-01",
			"VPM-05",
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
					"requirement": "theVulnerabilityScanFailsOnAFinding"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "theVulnerabilityScanFailsOnAFinding"
					"todo":        "mise task vulnerabilities:scan (OSV, Trivy) run in ci.yml of both monorepos and on a schedule. Test: Existing automated check the-vulnerability-scan-fails-on-a-finding; extend to the private monorepo ci.yml."
				},
			]
		}
		"params": {}
	}
	"vulnerability-management-policy-names-scanners-scope-and-cadence": {
		"title": "One short written vulnerability management policy, one of the ISO 27001 theme policies, names the scanners, the scope (every repository and client sites), the owner, the fixed patch times and the review cadence, and points to the requirements and tests that enforce it."
		"scf": [
			"VPM-01",
			"VPM-02",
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
					"requirement": "vulnerabilityManagementPolicyNamesScannersScopeAndCadence"
					"todo":        "A short English policy file in shared/ whose frontmatter lists the requirements it points to; a scheduled yearly review work record opened by the existing scheduled-run workflow. Test: A check that the policy file exists, names every scanner of the toolchain and links to existing requirement files; plus the yearly review record (manual)."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "vulnerabilityManagementPolicyNamesScannersScopeAndCadence"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
}
