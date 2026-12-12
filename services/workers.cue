// The Workers of the platform and the facts about them that more than one file states: the hostname each
// answers at, the buckets and bindings of the sites Worker (derived from shared/facts), the list of sites
// both Workers read, the database and the queue of the status Worker. The configuration of each Worker
// (wrangler.jsonc), the hostnames a smoke test asks and a scan targets, and the Environment each deploys
// from are written from this one file (see generated_ci.cue); a name written twice cannot differ.
package services

import (
	"list"

	"cocreiamo.dev/monorepo/shared/facts"
)

// The list of the sites the platform serves: a key for each name a site answers at, its metadata saying the
// repository of the site and whether it is watched. Created by infrastructure/; its identifier is written
// here after the first apply.
sitesList: id: "aa7cb00efe4041a485c626cc009d31ff"

#Worker: {
	name:        =~"^[a-z][a-z0-9-]*$"
	folder:      "services/\(name)"
	environment: "deploy-\(name)"
	// The host the Worker answers at; absent for one that is reached through the sites.
	host?: string
	// What the deployed Worker is asked before a deploy is called done (workers.ts of .github/tools).
	smokeUrl: string
	// The configuration of the Worker, as wrangler reads it.
	wrangler: {
		"observability": #Observability
		...
	}
}

// The logs of a Worker hold only infrastructure debugging (shared/principles/content-ledger-and-logs-are-three-flows.md):
// the invocation log, which records the URL with its query and the request headers, is off; what the Worker
// logs itself, its errors and its exceptions stay (requirement everyWorkerDeclaresItsLogsAndRecordsNoInvocation).
#Observability: {
	enabled: true
	// Every invocation that logs is kept: the traffic is small.
	head_sampling_rate: number & >0 & <=1 | *1
	logs: invocation_logs: false
}

// How long the platform keeps the logs of a Worker, in days: the limit of Workers Logs, the same on every
// plan (https://developers.cloudflare.com/workers/observability/logs/workers-logs/, read 2026-12-10).
logsRetentionDays: 7

workers: [string]: #Worker
workers: {
	"build-cache": {
		name:     "build-cache"
		host:     "cache.cocreiamo.com"
		smokeUrl: "https://cache.cocreiamo.com"
		wrangler: {
			"$schema":            "node_modules/wrangler/config-schema.json"
			"name":               name
			"main":               "src/index.ts"
			"compatibility_date": "2026-11-01"
			"workers_dev":        false
			// No route: the name the Worker answers at is attached, and the bucket and the secrets are created, by infrastructure/.
			"vars": {
				// What a job must ask its token for; a token asked for anything else is refused.
				"AUDIENCE": "https://\(host)"
				"BUCKET":   "build-cache"
			}
			// The cache a job of the default branch writes through the Worker (ADR 0002 of the folder).
			"r2_buckets": [{"binding": "CACHE", "bucket_name": "build-cache"}]
			// Written at each deploy from the secrets of this repository.
			"secrets": required: ["R2_ACCOUNT_ID", "R2_PARENT_ACCESS_KEY_ID", "R2_PARENT_SECRET_ACCESS_KEY"]
		}
	}
	sites: {
		name:     "sites"
		smokeUrl: "https://cocreiamo.com/"
		wrangler: {
			"$schema":            "node_modules/wrangler/config-schema.json"
			"name":               name
			"main":               "src/index.ts"
			"compatibility_date": "2026-11-01"
			"workers_dev":        false
			// The one list of the sites, and one bucket per site: both come from shared/facts. The names attached to this Worker are written by infrastructure/ (unit sites).
			"kv_namespaces": [{"binding": "SITES", "id": sitesList.id}]
			"r2_buckets":    [for _, s in facts.sites {{"binding": s.binding, "bucket_name": s.bucket}}]
		}
	}
	status: {
		name:     "status"
		host:     "status.cocreiamo.com"
		smokeUrl: "https://status.cocreiamo.com/status.json"
		wrangler: {
			"$schema":            "node_modules/wrangler/config-schema.json"
			"name":               name
			"main":               "src/index.ts"
			"compatibility_date": "2026-11-01"
			"workers_dev":        false
			// No route: the names status.<host> the Worker answers at are attached, and the database and the queue are created, by infrastructure/.
			"vars": {
				// What a job of the shared site workflow must ask its token for.
				"AUDIENCE": "https://\(host)"
			}
			"kv_namespaces": [{"binding": "SITES", "id": sitesList.id}]
			"triggers": crons: ["*/5 * * * *"]
			// The address the schedule calls when a run has ended: the heartbeat of infrastructure/monitoring, a secret set by hand after the check is applied.
			"secrets": required: ["HEARTBEAT_URL"]
			// Created by infrastructure/; its identifier is written here after the first apply.
			"d1_databases": [{
				"binding":        "DB"
				"database_name":  "status"
				"database_id":    "c7ebc5c5-3ea0-4bb9-b208-37e477ce24d0"
				"migrations_dir": "migrations"
			}]
			"queues": {
				"producers": [{"binding": "CHECKS", "queue": "status-checks"}]
				// Each message already carries up to 100 checks.
				"consumers": [{"queue": "status-checks", "max_batch_size": 1, "max_retries": 3}]
			}
		}
	}
	backstage: {
		name:     "backstage"
		host:     "backstage.cocreiamo.com"
		smokeUrl: "https://backstage.cocreiamo.com"
		wrangler: {
			"$schema":            "node_modules/wrangler/config-schema.json"
			"name":               name
			"main":               "src/index.ts"
			"compatibility_date": "2026-11-01"
			"workers_dev":        false
			// No route: the name the Worker answers at, and the Access application in front of it, are written by infrastructure/ (unit backstage).
			"vars": BACKSTAGE_BASE_URL: "https://\(host)"
			// The one container: built from services/backstage/Dockerfile at each deploy and stored by the platform under its digest.
			"containers": [{"class_name": "Backstage", "image": "./Dockerfile", "image_build_context": ".", "max_instances": 1, "instance_type": "standard-1"}]
			"durable_objects": bindings: [{"name": "BACKSTAGE", "class_name": "Backstage"}]
			"migrations": [{"tag": "v1", "new_sqlite_classes": ["Backstage"]}]
			// The credentials of the GitHub App of Backstage and the Access application, set by hand once, read by name.
			"secrets": required: ["BACKSTAGE_GITHUB_APP_ID", "BACKSTAGE_GITHUB_APP_CLIENT_ID", "BACKSTAGE_GITHUB_APP_CLIENT_SECRET", "BACKSTAGE_GITHUB_APP_PRIVATE_KEY", "BACKSTAGE_GITHUB_APP_WEBHOOK_SECRET", "CLOUDFLARE_ACCESS_TEAM_NAME", "CLOUDFLARE_ACCESS_AUDIENCE"]
		}
	}
}

// The public URLs a scan of the Workers targets: the audience of each, in the order of the names.
audiences: list.SortStrings([for _, w in workers if w.wrangler.vars.AUDIENCE != _|_ {w.wrangler.vars.AUDIENCE}])
