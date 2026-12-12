package generated

import "cocreiamo.dev/monorepo/infrastructure/names"

// The names of the platform contract: the OpenTofu code reads them and holds none.
generated: "infrastructure/modules/platform-contract/names.generated.json": {
	from:   "infrastructure/names/names.cue"
	format: "json"
	content: {
		sites_worker:           names.workers.sites
		status_worker:          names.workers.status
		worker_repository:      names.workerRepository
		sites_environment:      names.environments."deploy-sites".name
		status_environment:     names.environments."deploy-status".name
		mail_configuration_set: names.mailConfigurationSet
		registry_title:         names.registryTitle
	}
}
