// The controls of the Secure Controls Framework domain DCH (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"every-class-of-data-has-an-owner-a-retention-and-a-disposal-rule": {
		"title": "Every class of data has a stated owner, handling, retention and disposal, each enforced by a test"
		"scf": [
			"DCH-01",
			"DCH-02",
			"DCH-04",
			"DCH-06",
			"DCH-06.1",
			"DCH-07",
			"DCH-07.1",
			"DCH-08.2",
			"DCH-17",
			"DCH-18",
			"DCH-27",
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
					"requirement": "everyClassOfDataHasAnOwnerARetentionAndADisposalRule"
					"todo":        "Retention, erasure and EU residency are decided piecemeal. Write one short English policy for the ISO 27001 theme 'information classification and handling' that names data classes (public, internal, client personal data, secrets), owner, handling, retention (90-day client rule, 400-day audit logs, state versions), disposal (erasure.md) and EU-only storage (R2/D1 EU jurisdiction), each line pointing to its requirement and test. Add a requirement that every stored data class has a retention and a disposal rule. Verify: proposed: check that every class in the data inventory (CIS-3.2) carries owner, retention and disposal fields; manual: yearly review of the …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyClassOfDataHasAnOwnerARetentionAndADisposalRule"
					"todo":        "Retention, erasure and EU residency are decided piecemeal. Write one short English policy for the ISO 27001 theme 'information classification and handling' that names data classes (public, internal, client personal data, secrets), owner, handling, retention (90-day client rule, 400-day audit logs, state versions), disposal (erasure.md) and EU-only storage (R2/D1 EU jurisdiction), each line pointing to its requirement and test. Add a requirement that every stored data class has a retention and a disposal rule. Verify: proposed: check that every class in the data inventory (CIS-3.2) carries owner, retention and disposal fields; manual: yearly review of the …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyClassOfDataHasAnOwnerARetentionAndADisposalRule"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-data-class-has-a-declared-retention-period-enforced-by-expiry": {
		"title": "Every data class has a declared minimum and maximum retention, enforced by an expiry rule or a procedure; data, backups included, is deleted when retention ends or a client leaves."
		"scf": [
			"DCH-08",
			"DCH-21",
			"DCH-27",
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
					"requirement": "everyDataClassHasADeclaredRetentionPeriodEnforcedByExpiry"
					"todo":        "One retention schedule held in the Art. 30(2) record; R2 lifecycle expiry rules declared in infrastructure/ (OpenTofu); a written client-exit erasure step in the DPA that includes backups. Test: mise task that fails when an R2 bucket under infrastructure/ has no lifecycle expiry rule, or when a datastore in the record lacks retention and erasure fields; manual yearly check that the schedule covers every data class."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyDataClassHasADeclaredRetentionPeriodEnforcedByExpiry"
					"todo":        "One retention schedule held in the Art. 30(2) record; R2 lifecycle expiry rules declared in infrastructure/ (OpenTofu); a written client-exit erasure step in the DPA that includes backups. Test: mise task that fails when an R2 bucket under infrastructure/ has no lifecycle expiry rule, or when a datastore in the record lacks retention and erasure fields; manual yearly check that the schedule covers every data class."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyDataClassHasADeclaredRetentionPeriodEnforcedByExpiry"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-datastore-is-in-the-data-inventory": {
		"title": "Every datastore appears in one data inventory with class, owner, location and retention"
		"scf": [
			"DCH-05",
			"DCH-05.1",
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
					"requirement": "everyDatastoreIsInTheDataInventory"
					"todo":        "The Art. 30 record lists eight processing activities of the infrastructure and states it excludes client-hosted data; the baseline note lists what is kept. Merge these into one machine-readable data inventory (TOML next to architecture.toml: store, data class, sensitivity, owner, location EU, retention, backup) with a generator check, and add the Art. 30(2) processor record per client in the private monorepo. Cover R2, D1 (status database), git history, Workspace mail, backups. Verify: proposed: generator refusing a store in architecture.toml (bucket, D1, repository) that has no entry in the data …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyDatastoreIsInTheDataInventory"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-transfer-of-personal-data-outside-the-eea-has-a-recorded-legal-basis": {
		"title": "No personal data leaves the EEA without a recorded legal basis, and new data is stored in the EU."
		"scf": [
			"DCH-32"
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
							"component": "product"
						},
					]
				},
				{
					"fact": "processes-personal-data"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "everyTransferOfPersonalDataOutsideTheEeaHasARecordedLegalBasis"
					"todo":        "Conftest policy over infrastructure/*.tf (R2 and D1 EU jurisdiction) plus the transfer register in the Art. 30(2) record. Test: Conftest policy in the mise test suite fails on a non-EU jurisdiction; check that each transfer register row has a non-empty basis; manual quarterly review of the sub-processor list."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyTransferOfPersonalDataOutsideTheEeaHasARecordedLegalBasis"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"no-datastore-is-readable-by-anyone-outside-its-named-readers": {
		"title": "Each datastore allows only the identities named in the data inventory and none is public unless declared public"
		"scf": [
			"DCH-02",
			"DCH-06.1",
			"DCH-07.1",
			"DCH-08.1",
			"DCH-08.2",
			"DCH-09",
			"DCH-22.1",
			"DCH-26",
			"IAC-06",
			"NET-04",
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
					"requirement": "noDatastoreIsReadableByAnyoneOutsideItsNamedReaders"
					"todo":        "Access to stores is limited by code (non-public state store, per-site bucket token, client cell without platform permission). Gaps: no requirement covers Workspace Drive/mail sharing and the status D1 database. Add a requirement that every entry of the data inventory (CIS-3.2) names who may read it and that no bucket or Drive folder of non-public class is public, tested by a scheduled read-only check (R2 bucket public-access listing, Workspace Drive external-sharing policy set to off for the domain); admin access stays behind Cloudflare Access with Google. Verify: proposed: scheduled check listing R2 buckets and custom domains/public access flags against the data inventory, plus a Workspace sharing-policy export reviewed quarterly (manual)"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "noDatastoreIsReadableByAnyoneOutsideItsNamedReaders"
					"todo":        "Access to stores is limited by code (non-public state store, per-site bucket token, client cell without platform permission). Gaps: no requirement covers Workspace Drive/mail sharing and the status D1 database. Add a requirement that every entry of the data inventory (CIS-3.2) names who may read it and that no bucket or Drive folder of non-public class is public, tested by a scheduled read-only check (R2 bucket public-access listing, Workspace Drive external-sharing policy set to off for the domain); admin access stays behind Cloudflare Access with Google. Verify: proposed: scheduled check listing R2 buckets and custom domains/public access flags against the data inventory, plus a Workspace sharing-policy export reviewed quarterly (manual)"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "noDatastoreIsReadableByAnyoneOutsideItsNamedReaders"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"the-secret-scan-uses-the-whole-default-rule-set": {
		"title": "Secrets and personal data cannot leave through the repository, mail or shared documents. The existing requirement covers the repository scan; the Workspace sharing review is a manual extension to add to its test."
		"scf": [
			"DCH-03",
			"DCH-13",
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
					"requirement": "theSecretScanUsesTheWholeDefaultRuleSet"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "theSecretScanUsesTheWholeDefaultRuleSet"
					"todo":        "gitleaks check task with .gitleaks.toml (whole default rule set); Google Workspace external-sharing restriction reviewed quarterly. Test: auto: gitleaks check task; manual: quarterly review of Workspace external-sharing settings."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "theSecretScanUsesTheWholeDefaultRuleSet"
					"todo":        "gitleaks check task with .gitleaks.toml (whole default rule set); Google Workspace external-sharing restriction reviewed quarterly. Test: auto: gitleaks check task; manual: quarterly review of Workspace external-sharing settings."
				},
			]
		}
		"params": {}
	}
}
