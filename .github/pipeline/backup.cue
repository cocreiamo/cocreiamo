package pipeline

_botToken: #Use & {
	id:   "token"
	uses: actions.createAppToken.uses
	with: {
		"client-id":                "${{ vars.BOT_APP_CLIENT_ID }}"
		"private-key":              "${{ secrets.BOT_APP_PRIVATE_KEY }}"
		owner:                      "${{ github.repository_owner }}"
		repositories:               "${{ github.event.repository.name }}"
		"permission-contents":      "write"
		"permission-pull-requests": "write"
	}
}

_fullCheckout: #Use & {uses: actions.checkout.uses, with: {"fetch-depth": 0, "persist-credentials": false}}

// A pull request opened or updated by an action that signs its commit with the App.
#Propose: #Use & {
	uses: actions.createPullRequest.uses
	with: {token: "${{ steps.token.outputs.token }}", "sign-commits": true, ...}
}

workflows: "backup": backupWorkflow

backupWorkflow: #Workflow & {
	name: "Backup"
	about: """
		Copies every repository of the organization (all refs, plus issues, pull requests, their comments,
		releases, labels and milestones) to Cloudflare R2 under github/<date>/. The copy is restored and
		checked on the runner, then encrypted with age before it leaves: the runner holds only the public
		recipient, never the key that decrypts. It runs every night, and by hand. Never Google Cloud
		Storage: R2 only.
		"""
	on:          {schedule: [{cron: "17 2 * * *"}], workflow_dispatch: {}}
	permissions: {}
	concurrency: {group: "backup", cancelInProgress: false}
	accepts:     ["github-app"]
	jobs: backup: #Job & {
		timeoutMinutes: 120
		// Entered only from main: the key of the App that reads the organization and the keys of the bucket are secrets of this Environment, handed over by the pipeline.
		environment: environmentOf.backup
		permissions: contents: "read"
		steps: [
			harden,
			checkout,
			#Use & {id: "token", uses: actions.createAppToken.uses, with: {
				"client-id":                "${{ vars.BACKUP_APP_CLIENT_ID }}"
				"private-key":              "${{ secrets.BACKUP_APP_PRIVATE_KEY }}"
				owner:                      "${{ github.repository_owner }}"
				"permission-contents":      "read"
				"permission-pull-requests": "read"
				"permission-metadata":      "read"
			}},
			#Use & {uses: actions.miseAction.uses, with: {version: miseVersion, working_directory: "shared", cache: false}},
			#Run & {
				env: {
					GH_TOKEN:             "${{ steps.token.outputs.token }}"
					R2_ACCOUNT_ID:        "${{ secrets.R2_ACCOUNT_ID }}"
					R2_ACCESS_KEY_ID:     "${{ secrets.R2_ACCESS_KEY_ID }}"
					R2_SECRET_ACCESS_KEY: "${{ secrets.R2_SECRET_ACCESS_KEY }}"
					R2_BUCKET:            "${{ vars.R2_BUCKET }}"
					BACKUP_AGE_RECIPIENT: "${{ vars.BACKUP_AGE_RECIPIENT }}"
				}
				run: "mise run //shared:github:export-backup"
			},
		]
	}
}
