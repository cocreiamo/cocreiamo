// The controls of the Secure Controls Framework domain IAO (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"a-vulnerability-is-fixed-within-its-severity-time-by-a-security-only-update": {
		"title": "Every known vulnerability in a distributed product is fixed within the fixed time of its severity, by a security-only update, throughout a support period of at least five years that SECURITY.md states."
		"scf": [
			"IAO-10",
			"TDA-06",
			"TDA-06.3",
			"VPM-06",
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
					"requirement": "aVulnerabilityIsFixedWithinItsSeverityTimeByASecurityOnlyUpdate"
					"todo":        "Weekly mise task under shared/mise-tasks that reads open findings from the scanners already adopted (Renovate, CodeQL, OSV, Trivy), compares finding age with the severity limits, writes the result to the readiness report and opens a work record on a breach; the support period is a stated value in SECURITY.md. Builds on existing requirements artefacts-and-dependencies-are-scanned-for-known-vulnerabilities, the-vulnerability-scan-fails-on-a-finding and a-fix-of-a-release-is-written-first-on-the-main-line, which stay as parts. Test: Weekly mise check: no open finding is older than its severity limit and SECURITY.md states a support period of at least five years; fails otherwise. Plus its violation test (a finding past its limit). Manual: yearly review of the support period."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "aVulnerabilityIsFixedWithinItsSeverityTimeByASecurityOnlyUpdate"
					"todo":        "Weekly mise task under shared/mise-tasks that reads open findings from the scanners already adopted (Renovate, CodeQL, OSV, Trivy), compares finding age with the severity limits, writes the result to the readiness report and opens a work record on a breach; the support period is a stated value in SECURITY.md. Builds on existing requirements artefacts-and-dependencies-are-scanned-for-known-vulnerabilities, the-vulnerability-scan-fails-on-a-finding and a-fix-of-a-release-is-written-first-on-the-main-line, which stay as parts. Test: Weekly mise check: no open finding is older than its severity limit and SECURITY.md states a support period of at least five years; fails otherwise. Plus its violation test (a finding past its limit). Manual: yearly review of the support period."
				},
			]
		}
		"params": {}
	}
	"every-distributed-product-is-security-tested-on-every-change-and-weekly": {
		"title": "Every distributed product is security-tested (code scanning, dependency and image scanning, fuzzing, dynamic scanning) on every change and once a week, and each weekly run is recent and green."
		"scf": [
			"IAO-02",
			"IAO-05",
			"IAO-10",
			"TDA-06.3",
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
			"planned":     "periodic"
			"requirement": "everyDistributedProductIsSecurityTestedOnEveryChangeAndWeekly"
			"todo":        "Mise task under shared/mise-tasks that reads, through gh api (read only), that the CodeQL, OSV, Trivy, fuzzing and ZAP workflows exist and that the last scheduled run of each is under 8 days old and green. Builds on existing requirements code-scanning-runs-on-every-change-and-weekly, parsers-are-fuzzed-on-change-and-weekly and artefacts-and-dependencies-are-scanned-for-known-vulnerabilities, which stay as parts. Test: Mise check: each listed workflow exists and its last scheduled run is under 8 days old and green; fails otherwise. Plus its violation test (a stale run). Manual: a yearly review record exists."
		}
		"params": {}
	}
}
