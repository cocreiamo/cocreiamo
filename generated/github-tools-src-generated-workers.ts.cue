package generated

import "cocreiamo.dev/monorepo/services"

// What the typed commands of the workflows know of the Workers: where each lives, what a smoke test asks,
// and the public audiences a scan targets.
generated: ".github/tools/src/generated/workers.ts": {
	from:    "services/workers.cue"
	format:  "ts-const"
	exports: "platform"
	content: {
		workers:   {for name, w in services.workers {(name): {"name": w.name, folder: w.folder, environment: w.environment, smokeUrl: w.smokeUrl}}}
		audiences: services.audiences
	}
}
