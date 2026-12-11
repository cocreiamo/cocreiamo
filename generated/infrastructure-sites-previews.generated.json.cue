package generated

import "cocreiamo.dev/monorepo/shared/facts"

// The previews of pull requests (unit sites, ADR 0002 of services/sites): for each site that has them, its
// preview bucket, the live bucket its token must never reach, the entry of the list of sites, and the
// Environment that holds the token, with the names of its secrets in the order account, access key, secret key.
generated: "infrastructure/sites/previews.generated.json": {
	from:   "shared/facts/sites.cue"
	format: "json"
	content: {
		days: facts.previewDays
		secrets: {
			account:    facts.secretSets.sitePublish[0]
			access_key: facts.secretSets.sitePublish[1]
			secret_key: facts.secretSets.sitePublish[2]
		}
		previews: {for id, p in facts.previews {
			(id): {
				bucket:      p.bucket
				live_bucket: p.site.bucket
				binding:     p.binding
				host:        p.host
				repository:  p.repository
				environment: p.environment
				branch:      facts.environments[p.environment].branches[0]
				variable:    facts.environments[p.environment].variables[0]
			}
		}}
	}
}
