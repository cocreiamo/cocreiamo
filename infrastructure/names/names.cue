// The names the OpenTofu code of infrastructure/ uses: the Workers, the Environments, the buckets of
// the backups and the repositories they belong to. A name that is also a fact of the organization is
// taken from shared/facts, so it cannot differ; a name that only the infrastructure has is written
// here once, and every file of the code that carries it is generated from here (see
// generated/infrastructure-*.cue at the root). The HCL reads the generated JSON and holds no name of its own.
package names

import "cocreiamo.dev/monorepo/shared/facts"

// A repository of the organization: a name that is not in shared/facts/repositories.cue does not evaluate.
#Repository: or([for name, _ in facts.repositories {name}])

// The repository that holds the Workers and deploys them.
workerRepository: #Repository & "cocreiamo"

// The repository that holds the private monorepo.
privateRepository: #Repository & "cocreiamo-private"

// The Workers of the platform.
workers: {
	sites:  "sites"
	status: "status"
}

// The title of the registry namespace the Workers read the sites from, and the configuration set every
// sending identity uses.
registryTitle:        "sites"
mailConfigurationSet: "default"

// The App that proposes updates: its identifier grants nothing (ADR-0008).
updatesAppClientId: "Iv23lilczWQ3Po0SKHjh"

// The App that reads every repository for the backups; its identifier grants nothing.
backupAppClientId: "Iv23liV5UDOQlRtuI8NF"

// An Environment of a repository, entered by the main branch alone.
#Environment: {
	repository: #Repository
	name:       string
	branch:     "main"
	// A variable the Environment holds, by name, with the value when it is public.
	variables: {[string]: string | *""}
}

// The Environments of shared/facts keep the repository and the variables they state there.
environments: {
	for key, e in facts.environments {
		(key): #Environment & {
			repository: e.repository
			name:       key
			variables:  {for v in e.variables {(v): string | *""}}
		}
	}
}

// The App client identifier is the same in the three Environments that read the App's key.
environments: updates: variables: BOT_APP_CLIENT_ID:        updatesAppClientId
environments: mirror: variables: BOT_APP_CLIENT_ID:         updatesAppClientId
environments: "client-sites": variables: BOT_APP_CLIENT_ID: updatesAppClientId

// What the nightly backups write: the repository and the Environment of each. The names of the
// buckets are not public (ADR-0008): they come from the encrypted inputs.
backups: [string]: {
	repository:  #Repository
	environment: string
}
backups: {
	github: {repository: environments.backup.repository, environment: environments.backup.name}
	sites:  {repository: environments."sites-backup".repository, environment: environments."sites-backup".name}
}

// The Environments of the private monorepo that deploy a site: one for each tenant, by its codename
// (ADR-0011); the personal site is the tenant mellow-river like the others (decision 2026-12-09).
privateSiteEnvironments: {
	clients: ["mellow-river", "nimble-harbor", "silver-falcon"]
}

// The metering ledger (decision 2026-12-10-the-metering-ledger-starts-now): its bucket, an identifier
// that grants nothing, and the Environment of the one workflow that appends to it.
ledger: {
	bucket:      "cocreiamo-ledger"
	repository:  environments.ledger.repository
	environment: environments.ledger.name
}

// The weekly restore drill (unit backups): the Environment it enters, the bucket it reads and the identity it
// becomes by federation (shared/facts/backups.cue).
restoreDrill: {
	repository:      environments[facts.backupIdentity.environment].repository
	environment:     environments[facts.backupIdentity.environment].name
	reads:           "github"
	service_account: facts.backupIdentity.reader
	project:         facts.backupIdentity.project
}
