package generated

import (
	"cocreiamo.dev/monorepo/shared/facts"
	"cocreiamo.dev/monorepo/infrastructure/names"
)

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
