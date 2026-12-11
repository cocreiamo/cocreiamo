package pipeline

workflows: "mirror": mirrorWorkflow

mirrorWorkflow: #Workflow & {
	name: "Mirror"
	about: """
		Copies the folder of a component, from its green ref, to the public repository of that component
		(copy.bara.sky). Mirrors are a runtime check (skills/verifying-hosted-first): it runs every hour, and
		by hand; a mirror that already holds the same files is left as it is. A change is made in the
		monorepo, never in the mirror. The way back: a pull request on a mirror that a maintainer labels
		`import` becomes a pull request here, and closes when that one merges.
		"""
	on:          {schedule: [{cron: "41 * * * *"}], workflow_dispatch: {}}
	permissions: {}
	concurrency: {group: "mirror", cancelInProgress: false}
	jobs: mirror: #Job & {
		timeoutMinutes: 20
		// Entered only from main: the key of the App that writes the mirrors is a secret of this Environment, handed over by the pipeline.
		environment: environmentOf.mirror
		permissions: contents: "read"
		strategy: {matrix: component: ["anima"]}
		env:      {}
		steps: [
			harden,
			checkout,
			#Use & {id: "token", uses: actions.createAppToken.uses, with: {
				"client-id":   "${{ vars.BOT_APP_CLIENT_ID }}"
				"private-key": "${{ secrets.BOT_APP_PRIVATE_KEY }}"
				owner:         "${{ github.repository_owner }}"
				// The monorepo to read, the mirror to write.
				repositories:          "cocreiamo,${{ matrix.component }}"
				"permission-contents": "write"
				// To open the pull requests of the way back and answer on the mirror.
				"permission-pull-requests": "write"
			}},
			#Use & {uses: actions.miseAction.uses, with: {version: miseVersion, working_directory: "shared", cache: false}},
			#Run & {env: {COMPONENT: "${{ matrix.component }}", MIRROR_TOKEN: "${{ steps.token.outputs.token }}"}, run: "mise run //shared:components:update-mirror -- \"$COMPONENT\""},
			#Run & {env: {COMPONENT: "${{ matrix.component }}", MIRROR_TOKEN: "${{ steps.token.outputs.token }}"}, run: "mise run //shared:components:update-imports -- \"$COMPONENT\""},
		]
	}
}
