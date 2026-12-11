// The controls of the Secure Controls Framework domain CFG (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"administrative-interfaces-are-reached-only-over-encrypted-protocols": {
		"title": "Every administrative interface is reached only over an encrypted protocol, and configuration changes only as code."
		"scf": [
			"CFG-03",
			"CFG-04",
			"CFG-04.7",
			"MNT-12",
			"NET-04",
			"TDA-11.2",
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
			"requirement": "administrativeInterfacesAreReachedOnlyOverEncryptedProtocols"
			"todo":        "Custom rules in the already adopted Trivy config scan over infrastructure/**/*.tf (no second scanner); by-hand changes tracked in configured-by-hand.yaml. Test: CI fails on a plaintext admin endpoint or protocol in infrastructure code; quarterly review of configured-by-hand.yaml."
		}
		"params": {}
	}
	"administrator-access-requires-a-supported-up-to-date-browser": {
		"title": "Administrators reach every console only with a current, vendor-supported browser and mail client."
		"scf": [
			"CFG-12",
			"CFG-15",
		]
		"applies": {
			"component": "organization"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "administratorAccessRequiresASupportedUpToDateBrowser"
			"todo":        "Chrome Browser Cloud Management in the Google Workspace admin console, with Cloudflare Access device posture where available. Test: Quarterly check of the browser version report, recorded in a work record."
		}
		"params": {}
	}
	"default-accounts-are-disabled-or-unusable": {
		"title": "No default or vendor account stays usable on any platform of the organization."
		"scf": [
			"CFG-04",
			"IAC-02",
			"IAC-14.4",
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
					"requirement": "defaultAccountsAreDisabledOrUnusable"
					"todo":        "mise task accounts:defaults (WP-CLI user list on client sites, gitleaks rule for vendor global keys) run on a schedule. Test: The task fails when a default account or key is found; quarterly manual review for platforms without an API."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "defaultAccountsAreDisabledOrUnusable"
					"todo":        "mise task accounts:defaults (WP-CLI user list on client sites, gitleaks rule for vendor global keys) run on a schedule. Test: The task fails when a default account or key is found; quarterly manual review for platforms without an API."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "defaultAccountsAreDisabledOrUnusable"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"environments-are-hardened-to-a-baseline": {
		"title": "Every asset class and platform has one written secure baseline, applied as code by default, and any deviation from it is detected as drift."
		"scf": [
			"CFG-02",
			"CFG-04",
			"CFG-07",
			"TDA-03.2",
			"TDA-11.1",
			"TDA-13.1",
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
					"requirement": "environmentsAreHardenedToABaseline"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "environmentsAreHardenedToABaseline"
					"todo":        "OpenTofu modules and site templates carry the baseline; the scheduled drift workflow (drift.yml) plus Trivy config in code:check report deviations; configured-by-hand.yaml lists what is not yet code. Test: Fitness function: drift run and Trivy config fail on any difference from the declared OpenTofu settings; fails if a configured-by-hand.yaml entry is not tracked by a work record. Manual: yearly read of the baseline document."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "environmentsAreHardenedToABaseline"
					"todo":        "OpenTofu modules and site templates carry the baseline; the scheduled drift workflow (drift.yml) plus Trivy config in code:check report deviations; configured-by-hand.yaml lists what is not yet code. Test: Fitness function: drift run and Trivy config fail on any difference from the declared OpenTofu settings; fails if a configured-by-hand.yaml entry is not tracked by a work record. Manual: yearly read of the baseline document."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "environmentsAreHardenedToABaseline"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-zone-carries-the-hardened-edge-baseline": {
		"title": "Every Cloudflare zone is created from one hardened template and its settings are asserted by a test."
		"scf": [
			"CFG-02",
			"CFG-04",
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
					"requirement": "everyZoneCarriesTheHardenedEdgeBaseline"
					"todo":        "One OpenTofu zone module; assertions in cell.tftest.hcl; scheduled Internet.nl and Observatory run per zone. Test: tofu test fails if a zone setting departs from the template; the scheduled scan fails below the declared grade."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "everyZoneCarriesTheHardenedEdgeBaseline"
					"todo":        "One OpenTofu zone module; assertions in cell.tftest.hcl; scheduled Internet.nl and Observatory run per zone. Test: tofu test fails if a zone setting departs from the template; the scheduled scan fails below the declared grade."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyZoneCarriesTheHardenedEdgeBaseline"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"generated-files-equal-the-generators-output": {
		"title": "Every configuration is declared in code, valid against its schema, and equal to what its generator produces."
		"scf": [
			"CFG-01",
			"CFG-02",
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
			"kind":        "test"
			"requirement": "generatedFilesEqualTheGeneratorsOutput"
		}
		"params": {}
	}
	"infrastructure-code-is-scanned-for-misconfiguration": {
		"title": "No server exists without a default-deny firewall; serverless services rely on the provider edge, and an open rule is refused before apply."
		"scf": [
			"CFG-04",
			"END-07",
			"NET-34",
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
			"kind": "parts"
			"parts": [
				{
					"kind":        "test"
					"requirement": "infrastructureCodeIsScannedForMisconfiguration"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "infrastructureCodeIsScannedForMisconfiguration"
					"todo":        "Trivy config on every commit (existing), with a check that infrastructure/ declares no compute resource. Test: Trivy config fails on an open firewall rule; a grep test fails if a VM resource appears in infrastructure/."
				},
			]
		}
		"params": {}
	}
	"work-devices-follow-one-security-baseline": {
		"title": "Every device that holds company data follows one security baseline: encrypted disk, default-deny host firewall, automatic idle lock, no autorun of removable media, current OS patches."
		"scf": [
			"CFG-03.2",
			"CFG-04",
			"CFG-04.3",
			"CFG-05",
			"END-03",
			"END-07",
		]
		"applies": {
			"component": "organization"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "workDevicesFollowOneSecurityBaseline"
			"todo":        "One device checklist enforced through Google Workspace endpoint management (device policy and session control); one quarterly attestation. Test: Manual: quarterly attestation with firewall status, lock timeout, autorun setting, disk encryption and patch level, recorded in a work record; Workspace endpoint report as evidence."
		}
		"params": {}
	}
}
