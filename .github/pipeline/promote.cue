package pipeline

workflows: "promote": promoteWorkflow

promoteWorkflow: #Workflow & {
	name: "Promote"
	about: """
		After a merge, the green ref of each component with an affected Bazel target advances when its tests
		and those of the components it depends on pass (decision
		2026-12-04-components-are-released-independently-from-their-own-green). A red component stays where
		it was and stops no other. Promotion never cancels a run.
		"""
	on: push: branches: ["main"]
	permissions: {}
	concurrency: {group: "promote-${{ github.sha }}", cancelInProgress: false}
	jobs: {
		changes: #Job & {
			timeoutMinutes: 5
			permissions: contents: "read"
			outputs: components:   "${{ steps.diff.outputs.components }}"
			steps: [
				harden,
				_fullCheckout,
				#Use & {uses: actions.miseAction.uses, with: {version: miseVersion, cache: false}},
				#Run & {id: "diff", env: {BASE: "${{ github.event.before }}", TASK: "//shared:components:show", ARGUMENTS: "${{ github.event.before }}", WRITE_OUTPUT: "true"}, run: "mise run //:ci:run"},
			]
		}
		promote: #Job & {
			needs:          ["changes"]
			"when":         "needs.changes.outputs.components != '[]'"
			timeoutMinutes: 60
			permissions: contents: "write"
			strategy: {matrix: component: "${{ fromJSON(needs.changes.outputs.components) }}"}
			steps: [
				harden,
				// The full suite scans the whole history for secrets, and refuses a shallow clone.
				_fullCheckout,
				#Use & {uses: actions.miseAction.uses, with: {version: miseVersion}},
				#Run & {
					env: {
						COMPONENT: "${{ matrix.component }}"
						GH_TOKEN:  "${{ github.token }}"
						// The linters fetch their plugins from GitHub's interface, whose anonymous limit a hosted runner's address shares.
						GITHUB_TOKEN: "${{ github.token }}"
					}, run: "mise run //shared:components:promote -- \"$COMPONENT\""
				},
			]
		}
	}
}
