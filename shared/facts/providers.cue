// Every external service the organization uses: what it is for, why it is admitted, the limits
// that bind us, what we do when it fails and how we leave it. The admission rule and the decision
// of each line are architecture/strategy/allowed-providers.md; this is the operational register.
// The contract test shared/tools/tests/tree/providers.test.ts fails on an OpenTofu provider used in
// code that no entry names, and on an entry that names one used nowhere.
package facts

#Provider: {
	for: string & !=""
	// "platform" for the three platforms the organization runs on (principle P7), the id of the
	// decision that admitted it, "dispensation" for one held under strategy/dispensations.md, or
	// "pending" while the founder has not decided: a pending entry is reported by the readiness.
	admission: "platform" | "dispensation" | "pending" | =~"^[0-9]{4}-[0-9]{2}-[0-9]{2}-[a-z0-9-]+$"
	// The quotas and prices that bind us. A figure not read in the vendor's documentation on a
	// recorded day starts with "Unverified:".
	limits: [string & !="", ...string & !=""]
	// What happens to us when the service is down or refuses us, and what we do.
	failure: string & !=""
	// How we leave it: where the data goes and what replaces it.
	exit: string & !=""
	// The OpenTofu providers through which the code reaches it, as `namespace/type` in lower case.
	opentofu: [...=~"^[a-z0-9-]+/[a-z0-9-]+$"]
}

providers: [=~"^[a-z0-9-]+$"]: #Provider

providers: {
	cloudflare: {
		for:       "DNS zones, the edge in front of every site, Workers, R2 storage and D1"
		admission: "platform"
		limits: [
			"Workers free plan: 100,000 requests a day, 5 cron triggers, 10 ms of CPU a request (read 2026-12-09, https://developers.cloudflare.com/workers/platform/limits/)",
			"R2: 10 GB stored and 1 million writes a month free, no charge for data read out (read 2026-12-09, https://developers.cloudflare.com/r2/pricing/)",
			"D1 Time Travel keeps 7 days of history on the free plan (read 2026-12-09, https://developers.cloudflare.com/d1/reference/time-travel/)",
		]
		failure:  "The sites and the status page stop answering and mail routing stops; the status page says so, the heartbeat of the status Worker tells the maintainer, and nothing is moved while the platform is down."
		exit:     "The zones are files of records in the cells' inputs and move to any DNS host; the sites are static builds in git and serve from any static host; R2 objects are copied out through the S3 interface and D1 is exported with wrangler d1 export."
		opentofu: ["cloudflare/cloudflare"]
	}
	github: {
		for:       "The repositories, their rules, Actions, the GitHub Apps and private vulnerability reporting"
		admission: "platform"
		limits: [
			"In a public repository, scheduled workflows are disabled after 60 days without activity (read 2026-11-29, https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows)",
			"Unverified: 5,000 REST requests an hour for an App installation, and the included Actions minutes of the Team plan for private repositories",
		]
		failure:  "No pull request merges and no pipeline runs; work goes on in local branches and is pushed when the platform is back. A change that cannot wait is applied by the break-glass of the founder's own sign-in (docs/runbooks/bootstrap.md)."
		exit:     "Every repository is git and is mirrored by the nightly backup, encrypted; the rules and settings are code in source-control, to be rewritten for another forge. Actions workflows are generated from CUE and call mise tasks, so only the wiring changes."
		opentofu: ["integrations/github", "mastercard/restapi"]
	}
	"google-cloud": {
		for:       "The organization, its projects, the state of the units, the keys that encrypt the secrets and the budget"
		admission: "platform"
		limits: [
			"The running cost of the organization stays within about 50 EUR a month (decision 2026-12-09-every-readiness-checklist-is-triaged-with-the-founder-and-met-before-anima)",
			"Unverified: the free tier of Cloud Storage and Cloud KMS covers the state and the keys",
		]
		failure:  "No plan or apply can read the state or decrypt a secret; the sites and the mail keep running. The pipeline fails closed and the drift check's heartbeat tells the maintainer."
		exit:     "The state is OpenTofu state, copied out of the bucket; the secrets are re-encrypted with SOPS to another key before the old keys are destroyed; the budget is replaced by the new host's."
		opentofu: ["hashicorp/google", "hashicorp/google-beta"]
	}
	"google-workspace": {
		for:       "The founder's identity, mail of the company and the one identity provider of human access"
		admission: "platform"
		limits:    ["Counted in the budget of about 50 EUR a month (decision 2026-12-09-every-readiness-checklist-is-triaged-with-the-founder-and-met-before-anima)"]
		failure:   "No person can sign in through it; the emergency credentials kept offline are the way in (skill providing-a-break-glass)."
		exit:      "Mail and documents are exported with Google Takeout; the identity provider is replaced in each platform's sign-in settings."
		opentofu:  []
	}
	"amazon-ses": {
		for:       "Outgoing e-mail of the company and of the tenants' sites"
		admission: "2026-12-03-allowed-providers-include-fingerprintjs-and-ses"
		limits:    ["Unverified: in the sandbox 200 messages a day to verified addresses only; out of it, the quota the account is granted"]
		failure:   "Outgoing mail is refused or delayed; the senders retry and nothing is lost but timeliness. Received mail does not depend on it."
		exit:      "The sending domains are records in the cells; another SMTP relay is set in their place and in the senders."
		opentofu:  ["hashicorp/aws"]
	}
	"healthchecks-io": {
		for:       "The heartbeat of the scheduled checks: it tells the maintainer when a schedule stops"
		admission: "2026-12-03-allowed-providers-include-fingerprintjs-and-ses"
		limits:    ["Unverified: the free plan holds 20 checks"]
		failure:   "A stopped schedule is not told; the weekly readiness report still lists the failed and red scheduled runs."
		exit:      "The checks are code in the monitoring unit; any heartbeat service, or a self-hosted Healthchecks, takes the same pings."
		opentofu:  ["kristofferahl/healthchecksio"]
	}
	mailtrap: {
		for:       "Sending e-mail for one tenant's site"
		admission: "pending"
		limits:    ["Unverified: the sending quota of the account's plan"]
		failure:   "That site's outgoing mail is refused or delayed; its forms keep the messages until it is back."
		exit:      "The sending domain is records in the tenant's cell; Amazon SES, already admitted, takes its place."
		opentofu:  ["mailtrap/mailtrap"]
	}
	"trunk-io": {
		for:       "Merge queue of private repositories, only where GitHub's own queue is not available"
		admission: "2026-12-03-allowed-providers-include-fingerprintjs-and-ses"
		limits:    ["Unverified: the free plan of the merge queue"]
		failure:   "Pull requests of the private monorepo merge by hand, one at a time, after their checks."
		exit:      "Uninstall its App; GitHub's own merge queue replaces it where the plan offers it."
		opentofu:  []
	}
	fingerprintjs: {
		for:       "Device identification for the verticals"
		admission: "2026-12-03-allowed-providers-include-fingerprintjs-and-ses"
		limits:    ["Not used yet: the limits are read when it is first used"]
		failure:   "Not used yet."
		exit:      "Not used yet: nothing to leave."
		opentofu:  []
	}
	hostinger: {
		for:       "Hosting of sites that have not yet moved to the edge"
		admission: "dispensation"
		limits:    ["Held under the first dispensation of strategy/dispensations.md until its application on the organization is removed"]
		failure:   "The sites it hosts stop answering; the status page shows it."
		exit:      "The sites move to the edge (services/sites) and its App is removed from the organization, which ends the dispensation."
		opentofu:  []
	}
}

// For the TypeScript code (shared/core/src/generated/facts.ts).
let _providers = providers
typed: providers: _providers
