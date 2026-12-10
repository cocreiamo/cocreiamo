// The caller omits an input the callee requires: it cannot be generated.
package examples

import "cocreiamo.dev/monorepo/shared/ci"

bad: ci.#Workflow & {
	name:  "bad"
	about: ""
	on: workflow_dispatch: {}
	permissions: contents: "read"
	jobs: deploy: ci.#CallJob & {
		reusable: deployReusable
		permissions: contents: "read"
	}
}
