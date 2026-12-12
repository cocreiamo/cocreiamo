// The catalog WordPress official hardening guide (client sites only): its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"wordpress-hardening": {
		"name":    "WordPress official hardening guide (client sites only)"
		"version": "developer.wordpress.org Hardening WordPress, as read"
		"read":    "2026-12-09"
		"items": {
			"WPH-host": {
				"title":   "The host offers security features, current software and reliable backup and recovery"
				"level":   "hardening"
				"control": "a-client-site-host-is-assessed-for-security-and-recovery"
			}
			"WPH-trusted-sources": {
				"title":   "Plugins and themes come only from WordPress.org or well-known vendors"
				"level":   "hardening"
				"control": "a-client-site-admits-only-reviewed-plugins-from-trusted-sources"
			}
			"WPH-admin-workstation": {
				"title":   "The computers that administer the site are free of malware and kept updated"
				"level":   "hardening"
				"control": "every-device-used-for-work-is-encrypted-locked-updated-and-wiped-on-disposal"
				"narrows": {
					"all": [
						{
							"component": "client-site"
						},
						{
							"fact": "runs-wordpress"
						},
					]
				}
			}
			"WPH-core-updates": {
				"title":   "WordPress is kept on the latest version"
				"level":   "hardening"
				"control": "every-client-wordpress-core-plugin-and-theme-is-current-within-the-patch-time"
			}
			"WPH-auto-updates": {
				"title":   "Automatic updates are on, or update notices are acted on"
				"level":   "hardening"
				"control": "every-client-wordpress-core-plugin-and-theme-is-current-within-the-patch-time"
			}
			"WPH-server-software": {
				"title":   "The web server software is secure and maintained, or the host maintains it"
				"level":   "hardening"
				"control": "a-client-site-host-is-assessed-for-security-and-recovery"
			}
			"WPH-shared-host": {
				"title":   "On a shared server the host's isolation measures are known"
				"level":   "hardening"
				"control": "a-client-site-host-is-assessed-for-security-and-recovery"
			}
			"WPH-passwords": {
				"title":   "Passwords are strong and random"
				"level":   "hardening"
				"control": "client-wordpress-administrators-have-personal-names-generated-passwords-and-two-step-sign"
			}
			"WPH-two-step": {
				"title":   "Two-step authentication is enabled for administrators"
				"level":   "hardening"
				"control": "client-wordpress-administrators-have-personal-names-generated-passwords-and-two-step-sign"
			}
			"WPH-sftp": {
				"title":   "Files are transferred by SFTP, not plain FTP"
				"level":   "hardening"
				"control": "client-site-files-are-transferred-only-over-encrypted-channels"
			}
			"WPH-permissions-least": {
				"title":   "File permissions are locked down and loosened only where writing is needed"
				"level":   "hardening"
				"control": "client-wordpress-file-permissions-follow-the-least-write-scheme"
			}
			"WPH-permissions-root": {
				"title":   "Root directory files are writable only by the owner account"
				"level":   "hardening"
				"control": "client-wordpress-file-permissions-follow-the-least-write-scheme"
			}
			"WPH-permissions-admin": {
				"title":   "wp-admin files are writable only by the owner account"
				"level":   "hardening"
				"control": "client-wordpress-file-permissions-follow-the-least-write-scheme"
			}
			"WPH-permissions-includes": {
				"title":   "wp-includes files are writable only by the owner account"
				"level":   "hardening"
				"control": "client-wordpress-file-permissions-follow-the-least-write-scheme"
			}
			"WPH-permissions-content": {
				"title":   "wp-content is writable only for user content"
				"level":   "hardening"
				"control": "client-wordpress-file-permissions-follow-the-least-write-scheme"
			}
			"WPH-permissions-themes": {
				"title":   "Theme files are writable by the web server only if the built-in editor is used"
				"level":   "hardening"
				"control": "client-wordpress-file-permissions-follow-the-least-write-scheme"
			}
			"WPH-permissions-plugins": {
				"title":   "Plugin files are writable only by the owner account"
				"level":   "hardening"
				"control": "client-wordpress-file-permissions-follow-the-least-write-scheme"
			}
			"WPH-permissions-modes": {
				"title":   "Directories are 755 and files 644"
				"level":   "hardening"
				"control": "client-wordpress-file-permissions-follow-the-least-write-scheme"
			}
			"WPH-db-separate": {
				"title":   "Each site has its own database and database user"
				"level":   "hardening"
				"control": "wordpress-client-databases-are-isolated-least-privileged-and-use-a-non-default-prefix"
			}
			"WPH-db-features": {
				"title":   "Unneeded database features such as remote TCP connections are disabled"
				"level":   "hardening"
				"control": "wordpress-client-databases-are-isolated-least-privileged-and-use-a-non-default-prefix"
			}
			"WPH-db-privileges": {
				"title":   "The database user has only the privileges it needs"
				"level":   "hardening"
				"control": "wordpress-client-databases-are-isolated-least-privileged-and-use-a-non-default-prefix"
			}
			"WPH-wp-admin-auth": {
				"title":   "A server-side password protects /wp-admin/"
				"level":   "hardening"
				"control": "a-client-wordpress-site-exposes-only-the-intended-urls-over-https"
			}
			"WPH-admin-https": {
				"title":   "Administration requires HTTPS"
				"level":   "hardening"
				"control": "a-client-wordpress-site-exposes-only-the-intended-urls-over-https"
			}
			"WPH-wp-includes-block": {
				"title":   "Direct access to include-only scripts is blocked"
				"level":   "hardening"
				"control": "a-client-wordpress-site-exposes-only-the-intended-urls-over-https"
			}
			"WPH-wp-config-location": {
				"title":   "wp-config.php sits above the web root where possible"
				"level":   "hardening"
				"control": "a-client-wordpress-site-keeps-its-configuration-and-secrets-out-of-the-repository-and-the"
			}
			"WPH-wp-config-readonly": {
				"title":   "wp-config.php is read-only for the owner and the web server"
				"level":   "hardening"
				"control": "a-client-wordpress-site-keeps-its-configuration-and-secrets-out-of-the-repository-and-the"
			}
			"WPH-wp-config-deny": {
				"title":   "Web access to wp-config.php is denied"
				"level":   "hardening"
				"control": "a-client-wordpress-site-exposes-only-the-intended-urls-over-https"
			}
			"WPH-disallow-file-edit": {
				"title":   "DISALLOW_FILE_EDIT is set so code cannot be edited from the dashboard"
				"level":   "hardening"
				"control": "client-wordpress-file-permissions-follow-the-least-write-scheme"
			}
			"WPH-plugins-updated": {
				"title":   "Plugins are updated and unused ones deleted"
				"level":   "hardening"
				"control": "every-client-wordpress-core-plugin-and-theme-is-current-within-the-patch-time"
			}
			"WPH-firewall-plugin": {
				"title":   "A firewall plugin is in use"
				"level":   "hardening"
				"control": "a-client-wordpress-site-is-behind-a-web-application-firewall"
			}
			"WPH-waf": {
				"title":   "A web application firewall protects the server or a reverse-proxy service sits in front"
				"level":   "hardening"
				"control": "a-client-wordpress-site-is-behind-a-web-application-firewall"
			}
			"WPH-plugin-write-review": {
				"title":   "Plugins needing write access are reviewed before use"
				"level":   "hardening"
				"control": "a-client-site-admits-only-reviewed-plugins-from-trusted-sources"
			}
			"WPH-no-code-exec-plugins": {
				"title":   "Plugins that run arbitrary code from the database are avoided"
				"level":   "hardening"
				"control": "a-client-site-admits-only-reviewed-plugins-from-trusted-sources"
			}
			"WPH-admin-rename": {
				"title":   "The default administrator account name is not used"
				"level":   "hardening"
				"control": "client-wordpress-administrators-have-personal-names-generated-passwords-and-two-step-sign"
			}
			"WPH-table-prefix": {
				"title":   "The database table prefix is not the default"
				"level":   "hardening"
				"control": "wordpress-client-databases-are-isolated-least-privileged-and-use-a-non-default-prefix"
			}
			"WPH-backups": {
				"title":   "Backups of files and database are made regularly"
				"level":   "hardening"
				"control": "every-client-site-has-an-encrypted-hash-checked-backup-within-24-hours-and-a-tested"
			}
			"WPH-backup-integrity": {
				"title":   "Backup integrity is protected (encryption, hashes or read-only media)"
				"level":   "hardening"
				"control": "every-client-site-has-an-encrypted-hash-checked-backup-within-24-hours-and-a-tested"
			}
			"WPH-backup-snapshots": {
				"title":   "Dated snapshots of the whole installation are kept in a trusted place"
				"level":   "hardening"
				"control": "every-client-site-has-an-encrypted-hash-checked-backup-within-24-hours-and-a-tested"
			}
			"WPH-logs": {
				"title":   "Access and error logs are kept and analysed"
				"level":   "hardening"
				"control": "client-site-logs-and-administrative-actions-are-recorded-and-reviewed"
			}
			"WPH-audit-log": {
				"title":   "Administrative actions are audit-logged"
				"level":   "hardening"
				"control": "client-site-logs-and-administrative-actions-are-recorded-and-reviewed"
			}
			"WPH-file-monitoring": {
				"title":   "Changes to files are monitored"
				"level":   "hardening"
				"control": "client-wordpress-sites-are-monitored-for-file-changes-defacement-and-malware"
			}
			"WPH-external-monitoring": {
				"title":   "An external integrity monitor watches for defacement and malware"
				"level":   "hardening"
				"control": "client-wordpress-sites-are-monitored-for-file-changes-defacement-and-malware"
			}
		}
	}
}
