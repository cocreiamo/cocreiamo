// The catalog Google SRE production readiness review and launch checklist, operational part: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"sre-readiness": {
		"name":    "Google SRE production readiness review and launch checklist, operational part"
		"version": "SRE book chapters, no version"
		"read":    "2026-12-09"
		"items": {
			"PRR-ARCH-1": {
				"title":   "The architecture is sketched: parts, requests and dependencies"
				"level":   "must"
				"control": "the-architecture-sketch-lists-every-service-and-its-request-paths"
			}
			"PRR-ARCH-2": {
				"title":   "Every dependency is known and its failure is planned for"
				"level":   "should"
				"control": "every-external-service-is-registered-with-its-limits-failure-plan-and-exit-route"
				"narrows": {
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
			}
			"PRR-OBS-1": {
				"title":   "Internal state and end-to-end behaviour are watched, and the watching is watched"
				"level":   "must"
				"control": "cost-and-status-alerts-become-work-records"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"PRR-OBS-2": {
				"title":   "A failed scheduled run opens a work record that names what failed"
				"level":   "must"
				"control": "a-failed-scheduled-run-opens-or-updates-one-work-record"
			}
			"PRR-OBS-3": {
				"title":   "Events that matter for money are logged and alerted"
				"level":   "should"
				"control": "cost-and-status-alerts-become-work-records"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"PRR-INC-1": {
				"title":   "An incident has a written way of working and a place for its postmortem"
				"level":   "must"
				"control": "incident-is-recorded-before-any-fix-and-closed-with-a-protection"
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
			"PRR-INC-2": {
				"title":   "A reported vulnerability has a private channel and a written way of working"
				"level":   "must"
				"control": "every-security-policy-names-private-reporting"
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
			"PRR-INC-3": {
				"title":   "Runbooks exist for the operations done by hand"
				"level":   "should"
				"control": "every-operated-component-has-a-tested-runbook"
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
			"PRR-CAP-1": {
				"title":   "The load of a launch and its growth are estimated and the limits of the plan known"
				"level":   "must"
				"control": "every-deployed-component-declares-its-expected-load-and-is-load-tested"
			}
			"PRR-CAP-2": {
				"title":   "Load tests show the capacity at the worst accepted latency"
				"level":   "should"
				"control": "every-deployed-component-declares-its-expected-load-and-is-load-tested"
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
			"PRR-FAIL-1": {
				"title":   "What happens when a part, a zone or the network fails is written down"
				"level":   "must"
				"control": "every-operated-component-has-a-tested-runbook"
				"narrows": {
					"any": [
						{
							"component": "client-site"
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
			"PRR-FAIL-2": {
				"title":   "Data is backed up and a restore is tried on a schedule"
				"level":   "must"
				"control": "each-night-the-last-backup-is-restored-into-a-throwaway-database"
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
			"PRR-FAIL-3": {
				"title":   "The service degrades gracefully when a dependency is down"
				"level":   "should"
				"control": "an-unexpected-error-or-failing-dependency-never-leaks-or-grants-access"
				"narrows": {
					"any": [
						{
							"component": "client-site"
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
			"PRR-CLIENT-1": {
				"title":   "Clients retry with limits and timeouts and never overload a third party"
				"level":   "should"
				"control": "every-outbound-call-has-a-timeout-bounded-retries-and-length-limits"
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
			"PRR-CHG-1": {
				"title":   "Every change reaches the main line through a reviewed pull request"
				"level":   "must"
				"control": "main-branch-protected"
			}
			"PRR-CHG-2": {
				"title":   "A release is repeatable, staged and can be rolled back"
				"level":   "must"
				"control": "rollback-restores-the-previous-digest"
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
			"PRR-CHG-3": {
				"title":   "A change goes first to a small part of the traffic"
				"level":   "should"
				"control": "rollback-restores-the-previous-digest"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"PRR-SEC-1": {
				"title":   "A security design review is done before launch"
				"level":   "must"
				"control": "every-released-component-has-a-dated-security-assessment-and-threat-model"
				"narrows": {
					"any": [
						{
							"component": "client-site"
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
			}
			"PRR-SEC-2": {
				"title":   "Authentication and encrypted transport are in place"
				"level":   "must"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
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
			}
			"PRR-SEC-3": {
				"title":   "Access before launch is limited"
				"level":   "should"
				"control": "every-administrator-signs-in-with-a-passkey-through-the-single-identity-provider-and-every"
				"narrows": {
					"any": [
						{
							"component": "client-site"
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
			}
			"PRR-EXT-1": {
				"title":   "Third-party systems and their limits are listed"
				"level":   "should"
				"control": "every-external-service-is-registered-with-its-limits-failure-plan-and-exit-route"
				"narrows": {
					"any": [
						{
							"component": "client-site"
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
			}
			"PRR-ROLL-1": {
				"title":   "A launch avoids the days when few can respond"
				"level":   "should"
				"control": "launches-happen-only-in-the-response-window"
			}
			"PRR-ROLL-2": {
				"title":   "A standard operating procedure exists for the service"
				"level":   "must"
				"control": "every-operated-component-has-a-tested-runbook"
				"narrows": {
					"any": [
						{
							"component": "client-site"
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
			"PRR-PERF-1": {
				"title":   "Performance is measured against a declared objective"
				"level":   "should"
				"control": "every-service-has-a-declared-slo-and-is-measured-against-it"
			}
		}
	}
}
