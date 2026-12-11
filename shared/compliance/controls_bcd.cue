// The controls of the Secure Controls Framework domain BCD (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"each-night-the-last-backup-is-restored-into-a-throwaway-database": {
		"title": "Every datastore can be restored from its latest backup within RPO 24h and RTO 24h, proven each night by a timed restore."
		"scf": [
			"BCD-02",
			"BCD-11",
			"BCD-11.1",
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
					"component": "product"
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
					"requirement": "eachNightTheLastBackupIsRestoredIntoAThrowawayDatabase"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "eachNightTheLastBackupIsRestoredIntoAThrowawayDatabase"
					"todo":        "Nightly GitHub Actions restore workflow (extends the existing requirement) restoring into a throwaway target, recording backup age and duration, failing above 24h, alerting via Healthchecks; yearly manual drill … Test: Nightly restore workflow itself: fails if backup age > 24h or restore duration > 24h; the existing requirement …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "eachNightTheLastBackupIsRestoredIntoAThrowawayDatabase"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-datastore-is-backed-up-each-night": {
		"title": "Every datastore declared in the infrastructure model has an automatic nightly backup job, so none is missing."
		"scf": [
			"BCD-24"
		]
		"applies": {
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
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyDatastoreIsBackedUpEachNight"
					"todo":        "mise task comparing datastore-tagged nodes in infrastructure/architecture.toml with the backup jobs, run in CI, plus the last-scheduled-run-of-backup readiness … Test: mise coverage task fails on any datastore without a backup job; last backup run …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyDatastoreIsBackedUpEachNight"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"one-backup-copy-is-isolated-from-the-production-account": {
		"title": "One encrypted backup copy is outside the production account's reach and cannot be deleted by it."
		"scf": [
			"BCD-19"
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
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "oneBackupCopyIsIsolatedFromTheProductionAccount"
			"todo":        "Second copy in a separate account/bucket with a retention (lock) rule, declared in … Test: tofu/tftest check that the lock rule and second copy exist; quarterly manual read of the second …"
		}
		"params": {}
	}
	"recovery-data-is-encrypted-and-its-key-is-held-apart": {
		"title": "Backups are encrypted and the key and access to them are held apart from the runner that produces them."
		"scf": [
			"BCD-18",
			"BCD-24.3",
			"BCD-31",
			"BCD-32",
			"DCH-02",
		]
		"applies": {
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
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "recoveryDataIsEncryptedAndItsKeyIsHeldApart"
					"todo":        "Encrypted nightly backup to R2 (EU), key in SOPS with Google Cloud KMS, decrypt permission not granted to the backup … Test: Nightly restore drill decrypts a sample with the held key and the runner identity is checked to lack decrypt rights; quarterly manual key-custody …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "recoveryDataIsEncryptedAndItsKeyIsHeldApart"
					"todo":        "Encrypted nightly backup to R2 (EU), key in SOPS with Google Cloud KMS, decrypt permission not granted to the backup … Test: Nightly restore drill decrypts a sample with the held key and the runner identity is checked to lack decrypt rights; quarterly manual key-custody …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "recoveryDataIsEncryptedAndItsKeyIsHeldApart"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"releases-are-archived-read-only-for-the-support-period": {
		"title": "Every release and its integrity data is archived read-only for the support period of at least five years."
		"scf": [
			"BCD-28",
			"TDA-16.3",
			"TDA-16.4",
		]
		"applies": {
			"component": "public-monorepo"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "releasesAreArchivedReadOnlyForTheSupportPeriod"
					"todo":        "Protected release tags in GitHub, release artefacts and provenance included in the encrypted backup, retention set in … Test: tftest/API check that release tags are protected and backup covers release artefacts; restore drill in the backup …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "releasesAreArchivedReadOnlyForTheSupportPeriod"
					"todo":        "Protected release tags in GitHub, release artefacts and provenance included in the encrypted backup, retention set in … Test: tftest/API check that release tags are protected and backup covers release artefacts; restore drill in the backup …"
				},
			]
		}
		"params": {}
	}
	"security-controls-stay-in-force-during-a-disruption": {
		"title": "Security controls remain in force during a disruption, set by a short written continuity policy that is rehearsed."
		"scf": [
			"BCD-01.4"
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
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "securityControlsStayInForceDuringADisruption"
			"todo":        "One short English continuity policy under shared/, pointing to the enforcing requirements; drill recorded as a work … Test: Manual: yearly policy review plus a disruption drill (loss of the founder's laptop) recorded in …"
		}
		"params": {}
	}
	"security-of-processing-measures-are-listed-and-each-has-a-test": {
		"title": "The GDPR Art. 32 measures for personal-data stores (encryption, backup, restore test, access control) are listed and each points to a tested requirement."
		"scf": [
			"BCD-02",
			"CPL-07",
			"CPL-07.2",
			"CRY-02",
			"HRS-03",
			"HRS-04",
			"IAC-06",
			"PRI-10",
			"RSK-02",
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
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "securityOfProcessingMeasuresAreListedAndEachHasATest"
					"todo":        "Listing in architecture/model/compliance plus mise task requirements:art32-coverage, run in … Test: mise task requirements:art32-coverage fails if a listed measure has no …"
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "securityOfProcessingMeasuresAreListedAndEachHasATest"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
}
