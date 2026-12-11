package inhouse

inHouse: "services/status/src/index.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "The Worker of the status page: schedule, queue checks, uptime history and the check of OIDC claims"
	reason:     "UptimeFlare is the closest and the code follows its day-uptime method, but it has no per-site GitHub OIDC configuration; Kysely or Drizzle would add a dependency for eleven raw queries"
	alternatives: [
		{name: "UptimeFlare", url: "https://github.com/lyc8503/UptimeFlare", read: "2026-12-10"},
		{name: "Drizzle", url: "https://orm.drizzle.team/", read: "2026-12-10"},
	]
}
