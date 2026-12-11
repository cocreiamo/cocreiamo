// The controls of the Secure Controls Framework domain AST (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"a-clients-data-is-erased-when-asked": {
		"title": "Every erasure of data and every retirement of a device follows a written method and leaves a dated disposal record."
		"scf": [
			"AST-22",
			"DCH-17",
			"DCH-18",
			"PRI-30",
			"PRI-39.1",
			"PRI-40",
		]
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
									"component": "private-monorepo"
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
					"requirement": "aClientsDataIsErasedWhenAsked"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "aClientsDataIsErasedWhenAsked"
					"todo":        "One written disposal runbook (erasure and device retirement) in the public monorepo; one dated disposal record per event in the monthly review record; runbook reviewed yearly. Test: Manual: after each client exit or device retirement, check that a dated disposal record exists; review the runbook yearly."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aClientsDataIsErasedWhenAsked"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"an-asset-outside-the-inventory-is-found-within-a-week": {
		"title": "An asset outside the inventory is found within a week and adopted or removed"
		"scf": [
			"AST-11",
			"NET-43",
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
			"planned":     "test"
			"requirement": "anAssetOutsideTheInventoryIsFoundWithinAWeek"
			"todo":        "Drift check (drift.yml, daily) already reports cloud resources that differ from code. Add a weekly step to the same workflow that lists the accounts, Workers, buckets and GitHub repositories of the organization and fails when one is absent from architecture.toml/repositories.json, opening one issue with the owner to adopt or remove it (decommissioning.md). For founder devices, Workspace endpoint management flags unknown devices; read it in the same weekly work record. Verify: proposed: scheduled weekly workflow comparing live listings (Cloudflare, GCP, GitHub APIs, read-only) with the generated inventory, red on any extra …"
		}
		"params": {}
	}
	"every-piece-of-software-in-use-is-listed-with-its-version": {
		"title": "Every piece of software we run or ship is listed with its version in a generated inventory and SBOM"
		"scf": [
			"AST-02",
			"AST-04",
			"AST-08.1",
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
					"requirement": "everyPieceOfSoftwareInUseIsListedWithItsVersion"
					"todo":        "Software in use is pinned (mise.lock, uv.lock, pnpm-lock.yaml) but there is no inventory to read. Add a generated software inventory to inventory:show built from mise.lock and the lock files, and make the release build emit an SBOM (CycloneDX via syft) as a SLSA 3 attestation, as the DSOMM requirement already says. For client WordPress sites, list core, theme and plugin versions per site in the private monorepo, generated from wp-cli output. Verify: proposed: mise task failing when a lock file or tool pin is missing from the generated software inventory; SBOM presence checked in the release …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyPieceOfSoftwareInUseIsListedWithItsVersion"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"inventory-of-production-is-generated": {
		"title": "Every enterprise asset, cloud and end-user device, is in one generated inventory with an owner"
		"scf": [
			"AST-04",
			"AST-08",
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
			"planned":     "by-hand"
			"requirement": "inventoryOfProductionIsGenerated"
			"todo":        "Extend the generated inventory (mise run //infrastructure:inventory:show, fed by infrastructure/architecture.toml) with a person-owned hardware section: the founder's laptop and phone, serial, owner, disk encryption on, passkey registered. Source the device list from the Google Workspace endpoint management export (Admin console, free tier) so it is not hand-typed, and add it to the requirement inventoryOfProductionIsGenerated so the generator refuses an empty device list. Verify: existing fitness function behind inventoryOfProductionIsGenerated (commit trigger), extended to refuse a declaration with no end-user device; plus manual: founder confirms the device list against Workspace each …"
		}
		"params": {}
	}
	"network-infrastructure-is-supported-and-patched": {
		"title": "Network infrastructure in use is vendor-supported and reviewed monthly."
		"scf": [
			"AST-37.1",
			"NET-02",
			"VPM-06.2",
			"VPM-08",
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
					"planned":     "attestation"
					"requirement": "networkInfrastructureIsSupportedAndPatched"
					"todo":        "Monthly review of the asset inventory for network devices and their firmware support status, recorded in the monthly review record. Test: Manual: each month the review record lists every network device with its support status."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "networkInfrastructureIsSupportedAndPatched"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"no-software-in-use-is-past-its-suppliers-end-of-support": {
		"title": "No pinned software is past its supplier's end of support"
		"scf": [
			"AST-02",
			"AST-04",
			"AST-13",
			"AST-39",
			"RSK-18",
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
					"requirement": "noSoftwareInUseIsPastItsSuppliersEndOfSupport"
					"todo":        "Renovate, OSV and Trivy keep versions current but nothing states a support end date. Add an end-of-life check (endoflife.date API) over the tools in mise.toml, runtimes and the WordPress/PHP versions of client sites, failing the weekly run when a version is within 90 days of end of life or past it; generalise the single proposed assistant-runtime requirement to every pinned runtime. This also serves the CRA five-year support period. Verify: proposed: scheduled mise task querying endoflife.date for each pinned product, red on EOL within 90 …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "noSoftwareInUseIsPastItsSuppliersEndOfSupport"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"unauthorised-software-is-removed-or-approved-within-a-week": {
		"title": "Software outside the inventory is removed or approved within a week"
		"scf": [
			"AST-11",
			"CFG-08.1",
			"CFG-08.2",
			"CFG-14.1",
			"CHG-12",
			"END-09",
			"IRO-06",
			"MON-21",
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
			"planned":     "attestation"
			"requirement": "unauthorisedSoftwareIsRemovedOrApprovedWithinAWeek"
			"todo":        "Server side is covered by apply-only-from-main and by CI that allows only pinned tools, but no process finds software outside the inventory. Once the software inventory exists (CIS-2.1), add a weekly comparison of installed Workspace-managed apps and browser extensions on the founder device (Workspace endpoint policy with an allowlist, blocking others) and of GitHub Apps/Cloudflare tokens against the declared lists; record the response (remove or add to inventory) in the weekly work record. Verify: manual: founder reviews the Workspace app and extension report weekly; automated part via the weekly asset comparison of …"
		}
		"params": {}
	}
}
