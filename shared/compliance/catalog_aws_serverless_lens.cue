// The catalog AWS Well-Architected Serverless Applications Lens: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"aws-serverless-lens": {
		"name":    "AWS Well-Architected Serverless Applications Lens"
		"version": "publication of 2022-07-14"
		"read":    "2026-12-09"
		"items": {
			"SERVERLESS-0": {
				"title":   "No server of ours exists: every part runs on a managed, pay-per-use service"
				"level":   "must"
				"control": "no-unmanaged-compute-or-network-resource-exists"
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
			"OPS-1": {
				"title":   "The health of the application is understood: metrics, alerts, structured logs and traces"
				"level":   "must"
				"control": "cost-and-status-alerts-become-work-records"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"OPS-2": {
				"title":   "The lifecycle is managed: configuration, tests and deployments are automatic"
				"level":   "must"
				"control": "every-component-has-the-deploy-workflow-the-deploy-task-starts"
			}
			"SEC-1": {
				"title":   "Access to the API is controlled by a managed authoriser"
				"level":   "must"
				"control": "every-request-is-authorised-on-the-server-and-refused-by-default"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"SEC-2": {
				"title":   "Each function has its own role at the least privilege"
				"level":   "must"
				"control": "each-token-of-the-edge-provider-holds-only-what-its-job-needs"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"SEC-3": {
				"title":   "Application security is in place: input validation, dependency scan, no secret in code"
				"level":   "must"
				"control": "check-task-scans-history-for-committed-secrets"
			}
			"REL-1": {
				"title":   "Inbound request rates are regulated"
				"level":   "must"
				"control": "every-public-dynamic-endpoint-has-a-request-rate-limit"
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
			"REL-2": {
				"title":   "Resilience is built in: retries, idempotency, dead-letter handling"
				"level":   "must"
				"control": "every-queue-consumer-has-bounded-retries-and-a-dead-letter-queue"
			}
			"PERF-1": {
				"title":   "Performance is tried at steady and burst rates and the configuration tuned"
				"level":   "should"
				"control": "every-service-has-a-declared-slo-and-is-measured-against-it"
			}
			"COST-1": {
				"title":   "Cost is optimised and watched against a budget"
				"level":   "should"
				"control": "spending-reported"
			}
		}
	}
}
