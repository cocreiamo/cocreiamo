package inhouse

inHouse: "shared/tools/src/bin/ledger-report.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Computes from the metering ledger alone the monthly report of the cost per tenant and per service, and adds it to the ledger once"
	reason:     "a sum grouped by two keys over a few thousand lines; a query engine (DuckDB, R2 SQL) would add a tool to read what a loop of the same code that validates the records already reads, and the FOCUS tooling of the FinOps Foundation converts a provider's export, which the ledger is not"
	alternatives: [
		{name: "R2 SQL", url: "https://developers.cloudflare.com/r2-sql/", read: "2026-12-10"},
		{name: "FOCUS converters of the FinOps Foundation", url: "https://focus.finops.org/", read: "2026-12-10"},
	]
}
