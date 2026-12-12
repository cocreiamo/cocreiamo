// The feature flags of the code that ships (the Workers, the sites), read through OpenFeature
// (shared/core/src/flags.ts). Unfinished work lands on main behind a flag that is off, never in a stack
// of pull requests (architecture/decisions/2026-12-11-the-queue-never-stalls.md). A flag exists only
// while a change needs it: it is removed with the code of its off side.
package facts

#Flag: {
	description: string & !=""
	// The state when nothing overrides it; an evaluation context that names the flag "on" or "off" does.
	default: bool
	// The folder whose code reads it.
	owner: string & !=""
}

flags: [string]: #Flag
flags: {
	"www-telemetry": {
		description: "The browser telemetry of the company site (Grafana Faro); the build turns it off with TELEMETRY=off"
		default:     true
		owner:       "www"
	}
}

// For the TypeScript code (shared/core/src/generated/facts.ts).
let _flags = flags
typed: flags: _flags
