// The controls of the Secure Controls Framework domain END (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"every-work-device-runs-maintained-anti-malware": {
		"title": "Every work device runs anti-malware software that is enabled and updates its signatures by itself."
		"scf": [
			"END-03.2",
			"END-04",
		]
		"applies": {
			"component": "organization"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "everyWorkDeviceRunsMaintainedAntiMalware"
			"todo":        "The operating system's built-in anti-malware, enforced by the device policy; one quarterly device report in the private monorepo records status and signature age per device. Test: Manual: quarterly check of the device report (anti-malware on, signature age within 7 days) for every device; a failing device opens a work record."
		}
		"params": {}
	}
	"malicious-code-is-detected-in-dependencies-uploads-and-devices": {
		"title": "Malicious code is detected in dependencies and in the pipeline before it reaches a release or a site."
		"scf": [
			"END-04"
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
					"requirement": "maliciousCodeIsDetectedInDependenciesUploadsAndDevices"
					"todo":        "The existing scanners (OSV malicious-package advisories, Trivy, CodeQL, gitleaks) run in CI; the device part of A.8.7 is satisfied by the device control and is not a second implementation. Test: Automated: trivy.yml and osv-scanner.yml fail the change on a finding; manual quarterly review that the scanners ran."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "maliciousCodeIsDetectedInDependenciesUploadsAndDevices"
					"todo":        "The existing scanners (OSV malicious-package advisories, Trivy, CodeQL, gitleaks) run in CI; the device part of A.8.7 is satisfied by the device control and is not a second implementation. Test: Automated: trivy.yml and osv-scanner.yml fail the change on a finding; manual quarterly review that the scanners ran."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "maliciousCodeIsDetectedInDependenciesUploadsAndDevices"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
}
