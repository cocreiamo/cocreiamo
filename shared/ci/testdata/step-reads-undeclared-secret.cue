// A step of a reusable workflow reads a secret the workflow does not declare: it cannot be generated.
package examples

import "cocreiamo.dev/monorepo/shared/ci"

bad: ci.#Workflow & {
	reusable: deployReusable
	name:     "bad"
	about:    ""
	on: {}
	permissions: contents: "read"
	jobs: deploy: ci.#Job & {
		timeoutMinutes: 15
		permissions: contents: "read"
		steps: [ci.#Task & {task: "site:deploy", secrets: ["SERVER_SSH_KEY"]}]
	}
}
