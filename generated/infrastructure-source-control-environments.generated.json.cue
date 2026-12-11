package generated

import "cocreiamo.dev/monorepo/infrastructure/names"

// The Environments the unit source-control creates, and the App whose identifier they carry.
generated: "infrastructure/source-control/environments.generated.json": {
	from:   "infrastructure/names/names.cue"
	format: "json"
	content: {
		private_repository:  names.privateRepository
		environments:        names.environments
		private_site_deploy: [for codename in names.privateSiteEnvironments.clients {"deploy-\(codename)"}]
	}
}
