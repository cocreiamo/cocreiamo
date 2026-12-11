// The catalog DORA capabilities and the software delivery metrics: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"dora": {
		"name":    "DORA capabilities and the software delivery metrics"
		"version": "metrics page of 2026-12-09, five metrics"
		"read":    "2026-12-09"
		"items": {
			"DORA-M1": {
				"title":   "Change lead time is measured"
				"level":   "metric"
				"control": "change-lead-time-is-measured-to-production-and-recorded-weekly"
			}
			"DORA-M2": {
				"title":   "Deployment frequency is measured"
				"level":   "metric"
				"control": "deployment-frequency-counts-production-deployments"
			}
			"DORA-M3": {
				"title":   "Failed deployment recovery time is measured"
				"level":   "metric"
				"control": "failed-deployment-recovery-time-is-measured-against-the-rto"
			}
			"DORA-M4": {
				"title":   "Change fail rate is measured"
				"level":   "metric"
				"control": "change-fail-rate-is-measured-over-deployments"
			}
			"DORA-M5": {
				"title":   "Deployment rework rate is measured"
				"level":   "metric"
				"control": "deployment-rework-rate-follows-the-dora-definition"
			}
			"DORA-C01": {
				"title":   "Version control"
				"level":   "capability"
				"control": "everything-needed-to-rebuild-is-in-version-control"
			}
			"DORA-C02": {
				"title":   "Trunk-based development"
				"level":   "capability"
				"control": "work-branches-are-short-lived"
			}
			"DORA-C03": {
				"title":   "Working in small batches"
				"level":   "capability"
				"control": "a-change-stays-within-the-batch-size-ceiling"
			}
			"DORA-C04": {
				"title":   "Continuous integration"
				"level":   "capability"
				"control": "every-change-is-integrated-and-verified-automatically-before-it-reaches-main"
			}
			"DORA-C05": {
				"title":   "Continuous delivery"
				"level":   "capability"
				"control": "any-component-is-released-on-demand-from-its-green-ref"
			}
			"DORA-C06": {
				"title":   "Deployment automation"
				"level":   "capability"
				"control": "every-deployment-runs-from-an-approved-workflow-and-never-by-hand"
			}
			"DORA-C07": {
				"title":   "Test automation"
				"level":   "capability"
				"control": "a-worker-is-deployed-only-after-its-tests"
			}
			"DORA-C08": {
				"title":   "Test data management"
				"level":   "capability"
				"control": "tests-use-only-synthetic-data-and-never-production-personal-data"
			}
			"DORA-C09": {
				"title":   "Database change management"
				"level":   "capability"
				"control": "every-schema-change-is-versioned-linted-and-applied-before-the-code"
			}
			"DORA-C10": {
				"title":   "Streamlining change approval"
				"level":   "capability"
				"control": "low-risk-changes-are-approved-by-automated-checks-and-the-merge-queue"
			}
			"DORA-C11": {
				"title":   "Code maintainability"
				"level":   "capability"
				"control": "code-linted"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"DORA-C12": {
				"title":   "Documentation quality"
				"level":   "capability"
				"control": "links-in-documents-resolve"
				"narrows": {
					"any": [
						{
							"component": "private-monorepo"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"DORA-C13": {
				"title":   "Monitoring and observability"
				"level":   "capability"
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
			"DORA-C14": {
				"title":   "Proactive failure notification"
				"level":   "capability"
				"control": "cost-and-status-alerts-become-work-records"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"DORA-C15": {
				"title":   "Monitoring systems to inform business decisions"
				"level":   "capability"
				"control": "a-monthly-cost-report-with-allocation-forecast-and-unit-costs-reaches-the-founder"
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
			"DORA-C16": {
				"title":   "Pervasive security"
				"level":   "capability"
				"control": "code-scanning-runs-on-every-change-and-weekly"
			}
			"DORA-C17": {
				"title":   "Flexible infrastructure"
				"level":   "capability"
				"control": "infrastructure-is-declared-as-code-and-drift-is-detected"
			}
			"DORA-C18": {
				"title":   "Loosely coupled teams"
				"level":   "capability"
				"control": "a-change-touches-only-the-folders-it-lies-in"
			}
			"DORA-C19": {
				"title":   "Empowering teams to choose tools"
				"level":   "capability"
				"control": "every-external-service-is-registered-with-its-limits-failure-plan-and-exit-route"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"DORA-C20": {
				"title":   "Visibility of work in the value stream"
				"level":   "capability"
				"control": "work-index-equals-generator-output"
			}
			"DORA-C21": {
				"title":   "Work in process limits"
				"level":   "capability"
				"control": "lots-ready-not-merged-within-limit"
			}
			"DORA-C22": {
				"title":   "Visual management"
				"level":   "capability"
				"control": "the-status-site-shows-each-measure-of-the-way-of-working-by-week"
			}
			"DORA-C23": {
				"title":   "Customer feedback"
				"level":   "capability"
				"control": "customer-feedback-is-recorded-and-linked-to-the-work-it-changes"
			}
			"DORA-C24": {
				"title":   "Team experimentation"
				"level":   "capability"
				"control": "every-experiment-is-a-time-boxed-record-with-a-recorded-result"
			}
			"DORA-C25": {
				"title":   "Platform engineering"
				"level":   "capability"
				"control": "platform-things-are-requested-from-the-platform"
			}
			"DORA-C26": {
				"title":   "Learning culture"
				"level":   "capability"
				"control": "learnings-not-stale"
			}
			"DORA-C27": {
				"title":   "Generative organisational culture"
				"level":   "capability"
				"control": "blameless-practice-is-written-before-a-second-person-joins"
			}
			"DORA-C28": {
				"title":   "Transformational leadership"
				"level":   "capability"
				"control": "the-vision-and-principles-are-reviewed-once-a-year"
			}
			"DORA-C29": {
				"title":   "Clear and communicated stance on AI"
				"level":   "capability"
				"control": "the-stance-on-ai-is-written-and-reviewed-every-year"
			}
		}
	}
}
