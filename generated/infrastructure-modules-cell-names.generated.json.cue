package generated

import "cocreiamo.dev/monorepo/shared/facts"

// The names of the three secrets the repository of a site publishes with (module cell), in the order
// account, access key, secret key of facts.secretSets.sitePublish.
generated: "infrastructure/modules/cell/names.generated.json": {
	from:   "infrastructure/names/names.cue"
	format: "json"
	content: site_publish: {
		account:    facts.secretSets.sitePublish[0]
		access_key: facts.secretSets.sitePublish[1]
		secret_key: facts.secretSets.sitePublish[2]
	}
}
