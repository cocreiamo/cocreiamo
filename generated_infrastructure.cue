// The files of infrastructure/, architecture/ and releases/ that are written from CUE. The lane of
// those folders adds its entries here and no other file of this directory (see generated.cue).
package monorepo

import (
	"list"
	"cocreiamo.dev/monorepo/shared/facts"
	"cocreiamo.dev/monorepo/infrastructure/names"
)

generated: "infrastructure/repositories.json": {
	from:    "shared/facts/repositories.cue"
	format:  "json"
	content: facts.repositories
}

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

// The credentials of the deploy of the Workers and the Environment that holds them (unit sites): the
// two names are the ones of facts.secretSets.workerDeploy, in the order account then token.
generated: "infrastructure/sites/deploy.generated.json": {
	from:   "infrastructure/names/names.cue"
	format: "json"
	content: {
		let env = names.environments."deploy-sites"
		repository:  env.repository
		environment: env.name
		branch:      env.branch
		secrets: {
			account: facts.secretSets.workerDeploy[0]
			token:   facts.secretSets.workerDeploy[1]
		}
	}
}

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

// Which repository and Environment writes which backup (unit backups).
generated: "infrastructure/backups/names.generated.json": {
	from:   "infrastructure/names/names.cue"
	format: "json"
	content: {
		targets:       names.backups
		app_client_id: names.backupAppClientId
	}
}

// The Environments the unit source-control creates, and the App whose identifier they carry.
generated: "infrastructure/source-control/environments.generated.json": {
	from:   "infrastructure/names/names.cue"
	format: "json"
	content: {
		private_repository:  names.privateRepository
		environments:        names.environments
		private_site_deploy: list.Concat([[for codename in names.privateSiteEnvironments.clients {"deploy-\(codename)"}], [names.privateSiteEnvironments.personal]])
	}
}

// The same names as typed constants, for the commands and the tests of infrastructure/tools.
generated: "infrastructure/tools/src/generated/names.ts": {
	from:    "infrastructure/names/names.cue"
	format:  "ts-const"
	exports: "names"
	content: {
		workerRepository:  names.workerRepository
		privateRepository: names.privateRepository
		workers:           names.workers
		environments:      names.environments
		backups:           names.backups
	}
}

// The bucket of the metering ledger, the Environment that appends to it, and the names of the secrets the
// workflow reads there, in the order account, access key, secret key, analytics token of
// facts.secretSets.ledgerRecord.
generated: "infrastructure/ledger/names.generated.json": {
	from:   "infrastructure/names/names.cue"
	format: "json"
	content: {
		bucket:      names.ledger.bucket
		repository:  names.ledger.repository
		environment: names.ledger.environment
		secrets: {
			account:    facts.secretSets.ledgerRecord[0]
			access_key: facts.secretSets.ledgerRecord[1]
			secret_key: facts.secretSets.ledgerRecord[2]
			analytics:  facts.secretSets.ledgerRecord[3]
		}
	}
}
