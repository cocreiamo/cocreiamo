// The snapshots of third_party/: one entry per folder, named after its upstream repository. The fork of a
// snapshot has the name of its upstream too (decision 2026-12-09-a-fork-keeps-the-name-of-its-upstream), so its
// address is derived and never written: https://github.com/<organization>/<name>. `ref` is the branch of the
// fork the snapshot is taken from. The Copybara workflows of copy.bara.sky, the task `snapshots:update` and the
// `fork` and `fork_ref` of each METADATA.toml all read this one list.
package facts

import "list"

thirdPartyOrganization: "cocreiamo"

#Snapshot: {
	// The branch of the fork the snapshot is taken from.
	ref: string & !=""
	// False for a snapshot whose fork no longer exists: it is kept as it is and has no workflow.
	refresh: bool | *true
	why?:    string
}

thirdParty: [string]: #Snapshot

thirdParty: {
	"Backlog.md": ref:                    "main"
	"cnpg-plugin-pgbackrest": ref:        "main"
	"distribution": ref:                  "main"
	"IvorySQL": ref:                      "master"
	"ivorysql_docs": ref:                 "v5.6"
	"keycloak": ref:                      "main"
	"keycloak-phone-provider": ref:       "main"
	"loki": ref:                          "main"
	"mailpit": ref:                       "develop"
	"mimir": ref:                         "main"
	"openbao": ref:                       "main"
	"opentofu": ref:                      "main"
	"packages.groonga.org": ref:          "main"
	"pg-schema-diff": ref:                "main"
	"pg_oidc_validator": ref:             "main"
	"pgbackrest": ref:                    "main"
	"pgnodemx": ref:                      "master"
	"pgroonga": ref:                      "main"
	"pgvector": ref:                      "master"
	"postgres": ref:                      "master"
	"postgrest": ref:                     "main"
	"postgrest-openapi": ref:             "main"
	"pyroscope": ref:                     "main"
	"refine": ref:                        "main"
	"terraform-provider-keycloak": ref:   "main"
	"terraform-provider-postgresql": ref: "main"
	"terraform-provider-vault": ref:      "main"
	"yarp": ref:                          "main"
	"opentelemetry-js": {
		ref:     "main"
		refresh: false
		why:     "its fork was deleted on 2026-12-05, so there is nothing to refresh it from"
	}
}

// For the TypeScript code (shared/core/src/generated/facts.ts).
let _thirdParty = thirdParty
let _thirdPartyOrganization = thirdPartyOrganization
typed: {
	thirdParty:             _thirdParty
	thirdPartyOrganization: _thirdPartyOrganization
}

// The forks the organization keeps, each under the name of its upstream (decision
// 2026-12-09-a-fork-keeps-the-name-of-its-upstream): the fork of every snapshot that is refreshed, and a
// fork that feeds no snapshot. infrastructure/source-control declares and adopts each one, under this
// name, from infrastructure/source-control/forks.generated.json (requirement
// everyForkIsDeclaredUnderTheNameOfItsUpstream).
forksWithoutSnapshot: [string]: string
forksWithoutSnapshot: {
	"dpv": "archived; kept as the record of an earlier adoption, no snapshot is taken from it"
}

// A product prefix is never part of the name of a fork.
#ForkName: string & =~"^[A-Za-z0-9._-]+$" & !~"^anima-"

forks: [...#ForkName]
forks: list.SortStrings([
	for name, snapshot in thirdParty if snapshot.refresh {name},
	for name, _ in forksWithoutSnapshot {name},
])
