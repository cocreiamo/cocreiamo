// The workflows that deploy a Worker from main: tested, attested, deployed, asked what it answers, and put
// back to the version before when it answers wrongly. One template; the Workers come from services/workers.cue.
package pipeline

import (
	"cocreiamo.dev/monorepo/services"
	"cocreiamo.dev/monorepo/shared/facts"
)

// The secrets each Worker's deploy reads from its Environment, by name.
_deploySecrets: {
	"build-cache": {for n in facts.secretSets.workerDeploy {(n): "${{ secrets.\(n) }}"}, for n in ["R2_ACCOUNT_ID", "R2_PARENT_ACCESS_KEY_ID", "R2_PARENT_SECRET_ACCESS_KEY"] {(n): "${{ secrets.\(n) }}"}}
	sites:         secretEnv.workerDeploy
	status:        secretEnv.workerDeploy
	backstage:     secretEnv.workerDeploy
}

for name, w in deployWorkflows {workflows: "deploy-\(name)": w}

deployWorkflows: {for wn, w in services.workers {
	(wn): #Workflow & {
		"name": "Deploy \(wn)"
		about: """
			A change of the Worker reaches the platform once it is on main. The credentials are secrets of
			the Environment `\(w.environment)`, which only the main branch enters (written by the unit
			`\(wn)` of infrastructure/). One deployment at a time, and one that started is never
			cancelled midway. A Worker that does not answer as expected after its deploy goes back to the
			version before it and the run stays red; the migrations of a database are not undone by this
			(architecture/runbooks/rolling-back-a-worker.md).
			"""
		on: {
			push:              {branches: ["main"], paths: ["\(w.folder)/**", ".github/workflows/deploy-\(wn).yml"]}
			workflow_dispatch: {}
		}
		permissions: contents: "read"
		concurrency: {group: "deploy-\(wn)", cancelInProgress: false}
		accepts:     ["self-repository"]
		jobs: {
			attest: #Job & {
				name:           "Attest the bundle of the Worker"
				timeoutMinutes: 10
				permissions:    {contents: "read", "id-token": "write", attestations: "write"}
				steps:          [harden, checkout, #Use & {uses: attestWorker, with: folder: w.folder}]
			}
			deploy: #Job & {
				needs:          ["attest"]
				name:           "Deploy the Worker"
				timeoutMinutes: 10
				environment:    w.environment
				permissions: contents: "read"
				steps: [
					harden,
					checkout,
					#Use & {uses: actions.miseAction.uses, with: {version: miseVersion, cache: false, install_args: "node java"}},
					#Run & {run: "mise run //\(w.folder):test"},
					// The migrations of a database go before the code that needs them; the secrets of the storage go with the deploy, in a file removed after it.
					if wn == "status" {#Run & {name: "Apply the migrations of the database", "working-directory": w.folder, env: secretEnv.workerDeploy, run: "mise run //:worker:apply-migrations"}},
					#Run & {name: "Deploy", "working-directory": w.folder, env: _deploySecrets[wn], run: [if wn == "build-cache" {"mise run //:worker:deploy-with-secrets"}, "mise run //:worker:deploy"][0]},
					// The deployed Worker is asked what it should answer, with no credential and nothing written.
					#Run & {name: "Smoke test the deployed Worker", id: "smoke", run: "mise run //:worker:smoke -- \(wn)"},
					#Run & {name: "Roll the Worker back to the previous version", "if": "failure() && steps.smoke.outcome == 'failure'", "working-directory": w.folder, env: secretEnv.workerDeploy, run: "mise run //:worker:rollback"},
				]
			}
		}
	}
}}
