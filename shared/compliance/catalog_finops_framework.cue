// The catalog FinOps Framework capabilities and the FOCUS cost data specification (candidate): its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"finops-framework": {
		"name":    "FinOps Framework capabilities and the FOCUS cost data specification (candidate)"
		"version": "FinOps Framework 2026 edition; FOCUS 1.5"
		"read":    "2026-12-09"
		"items": {
			"FINOPS-DATA-INGESTION": {
				"title":   "Cost and usage data of every provider is collected in one place"
				"level":   "understand-usage-and-cost"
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
			"FINOPS-ALLOCATION": {
				"title":   "Every cost is assigned to a product, component or owner"
				"level":   "understand-usage-and-cost"
				"control": "a-monthly-cost-report-with-allocation-forecast-and-unit-costs-reaches-the-founder"
			}
			"FINOPS-REPORTING": {
				"title":   "Cost and usage are reported and analysed regularly"
				"level":   "understand-usage-and-cost"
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
			"FINOPS-ANOMALY": {
				"title":   "Unexpected cost is detected, alerted and handled"
				"level":   "understand-usage-and-cost"
				"control": "spending-reported"
			}
			"FINOPS-PLANNING": {
				"title":   "Cost is estimated before a change or a new service is built"
				"level":   "quantify-business-value"
				"control": "a-decision-that-adds-a-paid-service-states-its-monthly-cost"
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
			"FINOPS-FORECASTING": {
				"title":   "Future cost is forecast from usage"
				"level":   "quantify-business-value"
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
			"FINOPS-BUDGETING": {
				"title":   "A budget is set and tracked (the founder's 50 EUR a month)"
				"level":   "quantify-business-value"
				"control": "spending-reported"
			}
			"FINOPS-KPIS-BENCHMARKING": {
				"title":   "Cost indicators are defined and compared"
				"level":   "quantify-business-value"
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
			"FINOPS-UNIT-ECONOMICS": {
				"title":   "Cost per unit of value, for example per site or per build, is known"
				"level":   "quantify-business-value"
				"control": "a-monthly-cost-report-with-allocation-forecast-and-unit-costs-reaches-the-founder"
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
			"FINOPS-ARCHITECTING": {
				"title":   "Architecture and placement of workloads weigh cost"
				"level":   "optimize-usage-and-cost"
				"control": "a-decision-that-adds-a-paid-service-states-its-monthly-cost"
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
			"FINOPS-USAGE-OPTIMIZATION": {
				"title":   "Unused and oversized usage is found and removed"
				"level":   "optimize-usage-and-cost"
				"control": "an-unused-resource-is-found-monthly-and-removed"
			}
			"FINOPS-RATE-OPTIMIZATION": {
				"title":   "Rates, plans and commitments are chosen to lower unit price"
				"level":   "optimize-usage-and-cost"
				"control": "every-paid-subscription-is-inventoried-and-its-plan-reviewed-yearly"
				"narrows": {
					"component": "organization"
				}
			}
			"FINOPS-LICENSING-SAAS": {
				"title":   "Licences and SaaS subscriptions are inventoried and rightsized"
				"level":   "optimize-usage-and-cost"
				"control": "every-paid-subscription-is-inventoried-and-its-plan-reviewed-yearly"
			}
			"FINOPS-SUSTAINABILITY": {
				"title":   "The environmental footprint of the platform is considered"
				"level":   "optimize-usage-and-cost"
				"control": "the-environmental-footprint-of-a-product-is-considered-in-its-design"
			}
			"FINOPS-EXECUTIVE-ALIGNMENT": {
				"title":   "Management and strategy are aligned on cost goals"
				"level":   "manage-the-finops-practice"
				"control": "spending-reported"
				"narrows": {
					"component": "organization"
				}
			}
			"FINOPS-PRACTICE-OPERATIONS": {
				"title":   "The cost practice has owners, a cadence and a backlog"
				"level":   "manage-the-finops-practice"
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
			"FINOPS-GOVERNANCE": {
				"title":   "Cost policies, guardrails and risk are written and applied"
				"level":   "manage-the-finops-practice"
				"control": "every-paid-service-has-a-declared-monthly-cap"
			}
			"FINOPS-EDUCATION": {
				"title":   "People who spend are taught how cost works"
				"level":   "manage-the-finops-practice"
				"control": "the-cost-policy-states-the-rules-risks-and-joined-disciplines"
				"narrows": {
					"component": "organization"
				}
			}
			"FINOPS-INVOICING-CHARGEBACK": {
				"title":   "Invoices are reconciled and cost is charged back where applicable"
				"level":   "manage-the-finops-practice"
				"control": "every-monthly-invoice-is-reconciled-against-declared-services"
			}
			"FINOPS-ASSESSMENT": {
				"title":   "The cost practice is assessed periodically"
				"level":   "manage-the-finops-practice"
				"control": "the-cost-practice-is-reviewed-every-quarter"
			}
			"FINOPS-AUTOMATION-TOOLS": {
				"title":   "Cost work is automated and tools are chosen deliberately"
				"level":   "manage-the-finops-practice"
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
			"FINOPS-INTERSECTING-DISCIPLINES": {
				"title":   "Cost work is joined with security, operations and sustainability"
				"level":   "manage-the-finops-practice"
				"control": "the-cost-policy-states-the-rules-risks-and-joined-disciplines"
			}
			"FOCUS-1": {
				"title":   "Cost data of every provider is held in one common format, the FOCUS Cost and Usage dataset"
				"level":   "focus-candidate"
				"control": "anima-cost-data-uses-the-focus-format"
				"narrows": {
					"component": "organization"
				}
			}
			"FOCUS-2": {
				"title":   "A cost port has one adapter per provider that turns its billing data into that format"
				"level":   "focus-candidate"
				"control": "anima-cost-data-uses-the-focus-format"
				"narrows": {
					"component": "product"
				}
			}
			"FOCUS-3": {
				"title":   "Each adapter states the version of the specification it produces"
				"level":   "focus-candidate"
				"control": "cost-data-adapters-declare-the-focus-version-they-produce"
			}
		}
	}
}
