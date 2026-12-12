package generated

import "cocreiamo.dev/monorepo/services"

// The configuration of each Worker, written from services/workers.cue: its bindings, buckets, routes and
// hostnames are facts, not text kept in step by hand.
for name, w in services.workers {
	generated: "services/\(name)/wrangler.jsonc": {
		from:    "services/workers.cue"
		format:  "json"
		content: w.wrangler
	}
}
