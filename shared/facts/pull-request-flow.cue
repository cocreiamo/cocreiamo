// How pull requests flow to main: the limits the checks of a pull request read, and the service that
// finds and quarantines flaky tests (architecture/decisions/2026-12-11-the-queue-never-stalls.md).
package facts

pullRequestFlow: {
	// Every pull request targets this branch: a stack of pull requests is refused.
	defaultBranch: "main"
	// The most open pull requests opened by agents in one repository; one beyond fails its check.
	agentWipLimit: int & >0 & 5
	// A pull request is opened by an agent when its body carries this line (the trailer every agent writes).
	agentMarker: "Generated with [Claude Code]"
	// Trunk Flaky Tests: the jobs that run tests upload their JUnit results, and a failure of a test
	// Trunk holds in quarantine does not fail the job. The collection is created in the Trunk app by
	// the founder; while its identifier is empty, no step is generated and a failed test fails as before.
	flakyTests: {
		orgSlug:        "cocreiamo"
		testCollection: =~"^([a-z0-9]{8})?$" & ""
		// The CLIs the uploader action installs, pinned (its default, `latest`, is not).
		cliVersion:      "1.0.2"
		trunkCliVersion: "0.0.14"
	}
}

// For the TypeScript code (shared/core/src/generated/facts.ts).
let _pullRequestFlow = pullRequestFlow
typed: pullRequestFlow: _pullRequestFlow
