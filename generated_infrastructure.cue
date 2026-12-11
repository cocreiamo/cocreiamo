// The files of infrastructure/, architecture/ and releases/ that are written from CUE. The lane of
// those folders adds its entries here and no other file of this directory (see generated.cue).
package monorepo

import (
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
		restore_drill: names.restoreDrill
	}
}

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

// Who may read the age identity of the backups, and from which Environment (unit bootstrap): the drill.
generated: "infrastructure/bootstrap/restore-drill.generated.json": {
	from:   "shared/facts/backups.cue"
	format: "json"
	content: {
		secret:      facts.backupIdentity.secret
		location:    facts.backupIdentity.location
		reader:      facts.backupIdentity.reader
		environment: facts.backupIdentity.environment
	}
}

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

// The forks the unit source-control declares and adopts, each under the name of its upstream.
generated: "infrastructure/source-control/forks.generated.json": {
	from:   "shared/facts/third-party.cue"
	format: "json"
	content: forks: facts.forks
}
