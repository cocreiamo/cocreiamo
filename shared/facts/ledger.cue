// The metering ledger (decision 2026-12-10-the-metering-ledger-starts-now): the schema of a record and
// the producers that write one. A record holds structured metadata only, never content: every field
// has a kind from a closed list, and no kind is free text. The test of the schema
// (shared/tools/tests/ledger.test.ts) fails when a field of free text is added here.
package facts

// The kinds a field may have. A kind is a format, never prose: a timestamp, a hexadecimal trace, an
// identifier without spaces, a codename, a count, a decimal, or a closed list.
#LedgerKind: "timestamp" | "trace" | "identifier" | "codename" | "count" | "decimal" | "currency" | "unit" | "outcome"

#LedgerField: {
	kind:     #LedgerKind
	nullable: bool | *false
	// The column of the FOCUS specification of the FinOps Foundation the field answers, where one does.
	focus: string | *""
}

ledger: {
	// A record states the version it was written with; a reader refuses a version it does not know.
	version: 1
	// The fields of a record, in the order they are written. A field is removed or retyped only by a new
	// version.
	fields: [string]: #LedgerField
	fields: {
		schema_version: {kind: "count"}
		timestamp:      {kind: "timestamp", focus: "ChargePeriodStart"}
		trace_id:       {kind: "trace"}
		actor_id:       {kind: "identifier"}
		tenant_id:      {kind: "codename", focus: "SubAccountId"}
		billing_tenant: {kind: "codename", focus: "BillingAccountId"}
		// <service>/<resource>[/<part>]: the service is the first segment, which the report groups by.
		node:       {kind: "identifier", focus: "ResourceId"}
		model:      {kind: "identifier", nullable: true}
		tokens_in:  {kind: "count", nullable: true}
		tokens_out: {kind: "count", nullable: true}
		quantity:   {kind: "decimal", nullable: true, focus: "ConsumedQuantity"}
		unit:       {kind: "unit", nullable: true, focus: "ConsumedUnit"}
		// Null when the source gives no money and no price is kept for it.
		cost:     {kind: "decimal", nullable: true, focus: "BilledCost"}
		currency: {kind: "currency", nullable: true, focus: "BillingCurrency"}
		outcome:  {kind: "outcome"}
	}

	// The closed lists of the kinds that are lists.
	units:      ["minutes", "requests", "cpu-milliseconds", "gigabyte-months", "operations", "tokens"]
	currencies: ["EUR", "USD"]
	outcomes:   ["ok", "error", "timeout", "refused"]

	// The first day the ledger holds: a month is reported when every day of it from this one on has a file
	// from every producer that is on.
	start: "2026-12-10"

	// The organization itself, as the tenant of what it consumes for its own platform.
	organizationTenant: "cocreiamo"

	// Who writes the ledger: each producer, its source and whether it runs. A producer that is off says
	// why; it is turned on in the same change that gives it its credential.
	producers: [=~"^[a-z]+(-[a-z]+)*$"]: {
		source:  =~"^https://"
		enabled: bool
		if !enabled {reason: string & !=""}
	}
	producers: {
		"github-actions": {
			source:  "https://docs.github.com/en/rest/billing/usage"
			enabled: true
		}
		cloudflare: {
			source:  "https://developers.cloudflare.com/analytics/graphql-api/"
			enabled: true
		}
		"google-cloud": {
			source:  "https://cloud.google.com/billing/docs/how-to/export-data-bigquery"
			enabled: false
			reason:  "The export of the billing data to BigQuery is turned on only in the console, by the founder (configured-by-hand.yaml); the dataset it writes to is declared in infrastructure/ledger."
		}
		claude: {
			source:  "https://docs.claude.com/en/api/usage-cost-api"
			enabled: false
			reason:  "The Usage and Cost API answers only an Admin key of an organization of the Claude Console; usage under a Claude subscription has no API. On when the organization holds such a key."
		}
	}

	// The list prices of a service that publishes no pricing API (decision
	// 2026-12-09-the-readiness-triage-is-approved-as-recommended-and-the-structure-comes-first), in the
	// currency of its invoice, per unit, before the allowance the plan includes. Read 2026-12-10 at
	// https://developers.cloudflare.com/workers/platform/pricing/ and https://developers.cloudflare.com/r2/pricing/.
	prices: cloudflare: {
		currency: "USD"
		perUnit: {
			"workers/requests":         "0.0000003"
			"workers/cpu-milliseconds": "0.00000002"
			"r2/gigabyte-months":       "0.015"
			"r2/class-a-operations":    "0.0000045"
			"r2/class-b-operations":    "0.00000036"
		}
		// The operations of each class (https://developers.cloudflare.com/r2/pricing/); an operation in
		// neither class is free.
		r2ClassA: ["ListBuckets", "PutBucket", "ListObjects", "PutObject", "CopyObject", "CompleteMultipartUpload", "CreateMultipartUpload", "ListMultipartUploads", "UploadPart", "UploadPartCopy", "ListParts", "PutBucketEncryption", "PutBucketCors", "PutBucketLifecycleConfiguration"]
		r2ClassB: ["HeadBucket", "HeadObject", "GetObject", "UsageSummary", "GetBucketEncryption", "GetBucketLocation", "GetBucketCors", "GetBucketLifecycleConfiguration"]
	}
}

// For the TypeScript code (shared/core/src/generated/facts.ts).
let _ledger = ledger
typed: ledger: _ledger
