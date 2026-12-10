// A worked example, used by the tests of the vocabulary (shared/core/tests/tree/ci.test.ts): a
// reusable workflow that deploys with the secrets of an Environment, and the caller that
// cannot be generated without passing them.
package examples

import (
	"cocreiamo.dev/monorepo/shared/ci"
	"cocreiamo.dev/monorepo/shared/facts"
)

deployReusable: ci.#Reusable & {
	file: ".github/workflows/example-deploy.yml"
	inputs: site: {type: "string", description: "The site to deploy", required: true}
	secrets: {from: "environment", names: facts.secretSets.sitePublish}
}

deployWorkflow: ci.#Workflow & {
	reusable: deployReusable
	name:     "example deploy (reusable)"
	about:    "An example."
	on:       {}
	permissions: contents: "read"
	jobs: deploy: ci.#Job & {
		timeoutMinutes: 15
		permissions: contents: "read"
		environment: "deploy-example"
		steps: [
			ci.#Use & {uses: "actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1", with: "persist-credentials": false},
			ci.#Task & {task: "site:deploy", args: ["$SITE"], env: SITE: "${{ inputs.site }}", secrets: ["R2_ACCOUNT_ID"]},
		]
	}
}

callerWorkflow: ci.#Workflow & {
	name:  "example"
	about: "An example."
	on: workflow_dispatch: {}
	permissions: contents: "read"
	jobs: deploy: ci.#CallJob & {
		reusable: deployReusable
		with: site:            "www"
		permissions: contents: "read"
	}
}
