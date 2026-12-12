// The catalog CIS Critical Security Controls v8.1, Implementation Group 1: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"cis-controls-v8-ig1": {
		"name":    "CIS Critical Security Controls v8.1, Implementation Group 1"
		"version": "v8.1 (2024-08), IG1"
		"read":    "2026-12-09"
		"items": {
			"CIS-1.1": {
				"title":   "Keep a detailed inventory of enterprise assets"
				"level":   "ig1"
				"control": "inventory-of-production-is-generated"
			}
			"CIS-1.2": {
				"title":   "Have a weekly process to address unauthorised assets"
				"level":   "ig1"
				"control": "an-asset-outside-the-inventory-is-found-within-a-week"
			}
			"CIS-2.1": {
				"title":   "Keep a software inventory"
				"level":   "ig1"
				"control": "every-piece-of-software-in-use-is-listed-with-its-version"
			}
			"CIS-2.2": {
				"title":   "Make sure authorised software is still supported"
				"level":   "ig1"
				"control": "no-software-in-use-is-past-its-suppliers-end-of-support"
			}
			"CIS-2.3": {
				"title":   "Address unauthorised software"
				"level":   "ig1"
				"control": "unauthorised-software-is-removed-or-approved-within-a-week"
			}
			"CIS-3.1": {
				"title":   "Have a data management process"
				"level":   "ig1"
				"control": "every-class-of-data-has-an-owner-a-retention-and-a-disposal-rule"
			}
			"CIS-3.2": {
				"title":   "Keep a data inventory"
				"level":   "ig1"
				"control": "every-datastore-is-in-the-data-inventory"
			}
			"CIS-3.3": {
				"title":   "Set access control lists on data"
				"level":   "ig1"
				"control": "no-datastore-is-readable-by-anyone-outside-its-named-readers"
			}
			"CIS-3.4": {
				"title":   "Enforce data retention"
				"level":   "ig1"
				"control": "every-data-class-has-a-declared-retention-period-enforced-by-expiry"
			}
			"CIS-3.5": {
				"title":   "Dispose of data securely"
				"level":   "ig1"
				"control": "a-clients-data-is-erased-when-asked"
				"narrows": {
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
			}
			"CIS-3.6": {
				"title":   "Encrypt data on end-user devices"
				"level":   "ig1"
				"control": "every-device-with-company-data-is-disk-encrypted"
			}
			"CIS-4.1": {
				"title":   "Have a secure configuration process for assets and software"
				"level":   "ig1"
				"control": "environments-are-hardened-to-a-baseline"
			}
			"CIS-4.2": {
				"title":   "Have a secure configuration process for network infrastructure"
				"level":   "ig1"
				"control": "every-zone-carries-the-hardened-edge-baseline"
			}
			"CIS-4.3": {
				"title":   "Lock sessions automatically"
				"level":   "ig1"
				"control": "work-devices-follow-one-security-baseline"
			}
			"CIS-4.4": {
				"title":   "Run a firewall on servers"
				"level":   "ig1"
				"control": "infrastructure-code-is-scanned-for-misconfiguration"
			}
			"CIS-4.5": {
				"title":   "Run a firewall on end-user devices"
				"level":   "ig1"
				"control": "work-devices-follow-one-security-baseline"
			}
			"CIS-4.6": {
				"title":   "Manage assets and software over secure protocols"
				"level":   "ig1"
				"control": "administrative-interfaces-are-reached-only-over-encrypted-protocols"
			}
			"CIS-4.7": {
				"title":   "Manage default accounts"
				"level":   "ig1"
				"control": "default-accounts-are-disabled-or-unusable"
			}
			"CIS-5.1": {
				"title":   "Keep an inventory of accounts"
				"level":   "ig1"
				"control": "accounts-are-inventoried-with-an-owner"
			}
			"CIS-5.2": {
				"title":   "Use unique passwords"
				"level":   "ig1"
				"control": "every-credential-is-unique-strong-and-rotated-on-a-date"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "organization"
						},
					]
				}
			}
			"CIS-5.3": {
				"title":   "Disable dormant accounts"
				"level":   "ig1"
				"control": "a-dormant-account-is-disabled-after-45-days"
			}
			"CIS-5.4": {
				"title":   "Keep administrator rights on dedicated accounts"
				"level":   "ig1"
				"control": "administrator-rights-sit-only-on-dedicated-accounts"
			}
			"CIS-6.1": {
				"title":   "Have a process to grant access"
				"level":   "ig1"
				"control": "access-rights-are-declared-in-code-and-reviewed-quarterly"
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
			"CIS-6.2": {
				"title":   "Have a process to revoke access"
				"level":   "ig1"
				"control": "access-is-revoked-the-same-day-it-is-no-longer-needed"
			}
			"CIS-6.3": {
				"title":   "Require MFA on externally exposed applications"
				"level":   "ig1"
				"control": "externally-exposed-applications-require-multi-factor-sign-in"
			}
			"CIS-6.4": {
				"title":   "Require MFA for remote network access"
				"level":   "ig1"
				"control": "externally-exposed-applications-require-multi-factor-sign-in"
				"narrows": {
					"component": "organization"
				}
			}
			"CIS-6.5": {
				"title":   "Require MFA for administrative access"
				"level":   "ig1"
				"control": "privileged-accounts-use-more-than-one-factor"
			}
			"CIS-7.1": {
				"title":   "Have a vulnerability management process"
				"level":   "ig1"
				"control": "vulnerability-management-policy-names-scanners-scope-and-cadence"
			}
			"CIS-7.2": {
				"title":   "Have a remediation process"
				"level":   "ig1"
				"control": "a-known-vulnerability-is-patched-within-its-severity-time"
			}
			"CIS-7.3": {
				"title":   "Patch operating systems automatically"
				"level":   "ig1"
				"control": "operating-systems-in-use-update-themselves-or-are-declared-out-of-scope"
			}
			"CIS-7.4": {
				"title":   "Patch applications automatically"
				"level":   "ig1"
				"control": "dependency-updates-are-proposed-automatically"
			}
			"CIS-8.1": {
				"title":   "Have an audit log management process"
				"level":   "ig1"
				"control": "every-platform-audit-log-is-collected-and-kept-in-europe"
			}
			"CIS-8.2": {
				"title":   "Collect audit logs"
				"level":   "ig1"
				"control": "every-platform-audit-log-is-collected-and-kept-in-europe"
			}
			"CIS-8.3": {
				"title":   "Keep enough storage for audit logs"
				"level":   "ig1"
				"control": "audit-log-storage-has-room-for-the-full-retention"
			}
			"CIS-9.1": {
				"title":   "Use only fully supported browsers and email clients"
				"level":   "ig1"
				"control": "administrator-access-requires-a-supported-up-to-date-browser"
			}
			"CIS-9.2": {
				"title":   "Use DNS filtering services"
				"level":   "ig1"
				"control": "work-devices-resolve-names-through-a-filtering-resolver"
			}
			"CIS-10.1": {
				"title":   "Run anti-malware software"
				"level":   "ig1"
				"control": "every-work-device-runs-maintained-anti-malware"
			}
			"CIS-10.2": {
				"title":   "Update anti-malware signatures automatically"
				"level":   "ig1"
				"control": "every-work-device-runs-maintained-anti-malware"
			}
			"CIS-10.3": {
				"title":   "Disable autorun and autoplay for removable media"
				"level":   "ig1"
				"control": "work-devices-follow-one-security-baseline"
			}
			"CIS-11.1": {
				"title":   "Have a data recovery process"
				"level":   "ig1"
				"control": "each-night-the-last-backup-is-restored-into-a-throwaway-database"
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
			"CIS-11.2": {
				"title":   "Back up automatically"
				"level":   "ig1"
				"control": "every-datastore-is-backed-up-each-night"
			}
			"CIS-11.3": {
				"title":   "Protect recovery data"
				"level":   "ig1"
				"control": "recovery-data-is-encrypted-and-its-key-is-held-apart"
			}
			"CIS-11.4": {
				"title":   "Keep an isolated copy of recovery data"
				"level":   "ig1"
				"control": "one-backup-copy-is-isolated-from-the-production-account"
			}
			"CIS-12.1": {
				"title":   "Keep network infrastructure up to date"
				"level":   "ig1"
				"control": "network-infrastructure-is-supported-and-patched"
			}
			"CIS-14.1": {
				"title":   "Run a security awareness programme"
				"level":   "ig1"
				"control": "the-founder-gets-security-training-every-three-months"
				"narrows": {
					"component": "organization"
				}
			}
			"CIS-14.2": {
				"title":   "Train staff to recognise social engineering"
				"level":   "ig1"
				"control": "the-founders-training-covers-every-awareness-topic-each-year"
				"narrows": {
					"component": "organization"
				}
			}
			"CIS-14.3": {
				"title":   "Train staff on authentication practice"
				"level":   "ig1"
				"control": "the-founders-training-covers-every-awareness-topic-each-year"
				"narrows": {
					"component": "organization"
				}
			}
			"CIS-14.4": {
				"title":   "Train staff on data handling"
				"level":   "ig1"
				"control": "the-founders-training-covers-every-awareness-topic-each-year"
			}
			"CIS-14.5": {
				"title":   "Train staff on causes of unintended data exposure"
				"level":   "ig1"
				"control": "the-founder-gets-security-training-every-three-months"
				"narrows": {
					"component": "organization"
				}
			}
			"CIS-14.6": {
				"title":   "Train staff to recognise and report incidents"
				"level":   "ig1"
				"control": "the-founder-gets-security-training-every-three-months"
				"narrows": {
					"component": "organization"
				}
			}
			"CIS-14.7": {
				"title":   "Train staff to spot and report missing security updates"
				"level":   "ig1"
				"control": "the-founders-training-covers-every-awareness-topic-each-year"
				"narrows": {
					"component": "organization"
				}
			}
			"CIS-14.8": {
				"title":   "Train staff on the dangers of insecure networks"
				"level":   "ig1"
				"control": "the-founders-training-covers-every-awareness-topic-each-year"
				"narrows": {
					"component": "organization"
				}
			}
			"CIS-15.1": {
				"title":   "Keep an inventory of service providers"
				"level":   "ig1"
				"control": "a-supplier-is-used-only-with-a-register-line-and-security-assessment"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "organization"
						},
					]
				}
			}
			"CIS-17.1": {
				"title":   "Designate staff to manage incident handling"
				"level":   "ig1"
				"control": "a-named-role-manages-every-incident-and-has-a-backup"
			}
			"CIS-17.2": {
				"title":   "Keep contact information for reporting incidents"
				"level":   "ig1"
				"control": "incident-reporting-contacts-are-published-and-reviewed-yearly"
			}
			"CIS-17.3": {
				"title":   "Have a process for staff to report incidents"
				"level":   "ig1"
				"control": "a-written-procedure-notifies-authorities-and-clients-within-the-legal-clocks"
				"narrows": {
					"component": "organization"
				}
			}
		}
	}
}
