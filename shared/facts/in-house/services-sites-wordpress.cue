package inhouse

inHouse: "services/sites/bin/wordpress.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Builds, lints and packs the theme of a WordPress project, and runs the ssh steps of its deploy around the rsync copy"
	reason:     "Ported from the private monorepo's typed command of the same two workflows; the copy itself is the adopted rsync-deployments action, and the plans are data that a test reads"
	alternatives: [
		{name: "burnett01/rsync-deployments (adopted for the copy)", url: "https://github.com/Burnett01/rsync-deployments", read: "2026-12-12"},
		{name: "Deployer (PHP deployment tool)", url: "https://deployer.org/docs/7.x/getting-started", read: "2026-12-12"},
	]
}
