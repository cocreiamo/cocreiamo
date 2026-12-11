package inhouse

inHouse: "shared/tools/src/bin/ledger-record.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Reads each source of usage the organization has (the GitHub usage report and workflow runs, the Cloudflare GraphQL analytics) for one day and appends its records to the metering ledger, one object per producer, written once"
	reason:     "the store, the write-once and the validation are adopted: an R2 bucket under a lock, the conditional put of the aws command line, a JSON Schema checked by Ajv; what is built is only the mapping of each vendor's answer to the fields of the ledger, which no tool knows. Cloudflare Pipelines needs a producer too and keeps Iceberg tables that compaction rewrites; OpenMeter needs Kafka and ClickHouse and still needs a collector per source"
	alternatives: [
		{name: "Cloudflare Pipelines to R2 Data Catalog", url: "https://developers.cloudflare.com/r2/data-catalog/table-maintenance/", read: "2026-12-10"},
		{name: "OpenMeter", url: "https://openmeter.io/docs", read: "2026-12-10"},
		{name: "Workers Analytics Engine", url: "https://developers.cloudflare.com/analytics/analytics-engine/", read: "2026-12-10"},
		{name: "R2 bucket locks", url: "https://developers.cloudflare.com/r2/buckets/bucket-locks/", read: "2026-12-10"},
	]
}
