// The secrets each Environment of a repository holds, named once. A workflow that reads a secret
// takes its name from here (`secretSets`), a typed command reads it through `requireEnv` with the
// same list, and the unit of infrastructure that writes it takes the same names; a name that is not
// here does not generate and does not compile.
package facts

#SecretName: =~"^[A-Z][A-Z0-9_]*$"

secretSets: {
	// The token and the account that deploy a Worker (infrastructure/sites: deploy_account, deploy_token).
	workerDeploy: ["CLOUDFLARE_ACCOUNT_ID", "CLOUDFLARE_API_TOKEN"]
	// The credentials a site workflow publishes a site to its bucket with (services/sites).
	sitePublish: ["R2_ACCOUNT_ID", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY"]
	// The credentials the daily run of the metering ledger appends with and reads its sources with
	// (infrastructure/ledger): the bucket under lock, and the analytics of the edge account.
	ledgerRecord: ["R2_ACCOUNT_ID", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY", "CLOUDFLARE_ANALYTICS_TOKEN"]
	// The key that only uploads test results to Trunk Flaky Tests (shared/facts/flow.cue), created in the Trunk app.
	flakyTestsUpload: ["TRUNK_API_KEY"]
	// The addresses of the heartbeats of the scheduled workflows, as one object of name to address.
	heartbeat: ["HEARTBEAT_URLS"]
	// The token the agent port signs in to Claude Code with, a secret of the repository (shared/tools/src/lib/agent.ts).
	agentRun: ["CLAUDE_CODE_OAUTH_TOKEN"]
}

#Environment: {
	repository: string
	// The only branches that enter the Environment: a credential goes into an Environment
	// whose policy admits the main branch alone (infrastructure/sites, precondition).
	branches:  ["main"]
	secrets:   [...#SecretName]
	variables: [...#SecretName]
}

// The one condition under which a job that a pull request can start may enter an Environment: a
// pull request from a fork cannot satisfy it (decision 2026-12-11-the-plan-enters-its-environment-only-from-this-repository).
// The workflow writes it and the check of aWorkflowThatChecksAPullRequestHoldsNoSecret reads it from here.
notFromAFork: "github.event.pull_request.head.repo.full_name == github.repository || github.event_name == 'merge_group'"

environments: [string]: #Environment
environments: {
	"deploy-sites":  {repository: "cocreiamo", secrets: secretSets.workerDeploy}
	updates:         {repository: "cocreiamo", secrets: secretSets.heartbeat, variables: ["BOT_APP_CLIENT_ID"]}
	"audit-archive": {repository: "cocreiamo", secrets: [], variables: ["GOOGLE_SERVICE_ACCOUNT"]}
	"client-sites":  {repository: "cocreiamo-private", secrets: [], variables: ["BOT_APP_CLIENT_ID"]}
	// The Environments only the infrastructure creates: they hold no secret in the repository.
	mirror:          {repository: "cocreiamo", secrets: [], variables: ["BOT_APP_CLIENT_ID"]}
	"deploy-status": {repository: "cocreiamo", secrets: []}
	backup:          {repository: "cocreiamo", secrets: []}
	"sites-backup":  {repository: "cocreiamo-private", secrets: []}
	// The daily run of the metering ledger: main alone enters, and its token can only add to the bucket.
	ledger: {repository: "cocreiamo", secrets: secretSets.ledgerRecord, variables: ["R2_BUCKET", "LEDGER_APP_CLIENT_ID"]}
}

// For the TypeScript code (shared/core/src/generated/facts.ts).
let _secretSets = secretSets
let _environments = environments
let _notFromAFork = notFromAFork
typed: {
	secretSets:   _secretSets
	environments: _environments
	notFromAFork: _notFromAFork
}
