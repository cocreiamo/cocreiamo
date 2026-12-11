package inhouse

inHouse: "shared/tools/src/bin/dora-report.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Reports per ISO week the four DORA measures from the completed runs on main of the deploy workflows, read with a token that only reads actions"
	reason:     "Four Keys and the DevLake setups ingest into a service of their own (Google Cloud pipeline and BigQuery, or a DevLake server and its database) and read Cloud Build or GitLab deployments; here the deployments are four GitHub workflows, read by one gh api call each, and the measures are a pure function of the runs, with the metrics of the records beside them"
	alternatives: [
		{name: "Four Keys (dora-team/fourkeys)", url: "https://cloud.google.com/blog/products/devops-sre/using-the-four-keys-to-measure-your-devops-performance", read: "2026-12-11"},
		{name: "OpenDORA (Apache DevLake configured for DORA)", url: "https://github.com/DevoteamNL/opendora", read: "2026-12-11"},
	]
}
