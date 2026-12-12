// The two reusable workflows of a WordPress project of an organization, called pinned to a commit by the
// repository of the organization: the build holds no secret, the deploy reads the Environment of the project.
package pipeline

import "cocreiamo.dev/monorepo/shared/ci"

wordpressSecrets: ["SERVER_IP", "SSH_PORT", "SSH_USER", "SERVER_SSH_KEY", "DEPLOY_PATH"]

wordpressBuildReusable: ci.#Reusable & {
	file: ".github/workflows/wordpress-build.yml"
	inputs: {
		name:        {type: "string", description: "The name of the project, which names the artifact the deploy takes", required: true}
		theme:       {type: "string", description: "The folder of the theme, from the root of the repository", required: true}
		upload:      {type: "boolean", description: "Upload the compiled assets as the artifact the deploy takes", default: false}
		ref:         {type: "string", description: "Commit of the calling repository to build; empty for the commit of the run", default: ""}
		"tools-ref": {type: "string", description: "The commit of cocreiamo/cocreiamo the actions of services/sites are taken from; empty for the commit of the run, which a caller of another repository replaces with the commit it pins this workflow to", default: ""}
	}
	secrets: {from: "none", names: []}
}

wordpressDeployReusable: ci.#Reusable & {
	file: ".github/workflows/wordpress-deploy.yml"
	inputs: {
		name:        {type: "string", description: "The name of the project, which names the artifact the build uploaded", required: true}
		environment: {type: "string", description: "The Environment of the project, which holds the secrets of its server", required: true}
		theme:       {type: "string", description: "The folder of the theme, from the root of the repository and of the deploy path", required: true}
		composer:    {type: "boolean", description: "Run composer on the server after the pull", default: false}
		branch:      {type: "string", description: "The branch the server pulls", default: "main"}
		"tools-ref": {type: "string", description: "The commit of cocreiamo/cocreiamo the actions of services/sites are taken from; empty for the commit of the run, which a caller of another repository replaces with the commit it pins this workflow to", default: ""}
	}
	secrets: {from: "environment", names: wordpressSecrets}
}

workflows: "wordpress-build": wordpressBuildWorkflow

wordpressBuildWorkflow: #Workflow & {
	reusable: wordpressBuildReusable
	name:     "WordPress build"
	about: """
		Reusable: builds, lints and packs the theme of a WordPress project. It holds no secret and is called with none.
		When the caller asks, it uploads the compiled assets as an artifact, so that what is deployed is what was built
		here (the deploy builds nothing).
		"""
	on: {}
	permissions: contents: "read"
	accepts: ["self-repository"]
	jobs: build: #Job & {
		timeoutMinutes: 15
		permissions: contents: "read"
		steps: [
			harden,
			#Use & {uses: actions.checkout.uses, with: {ref: "${{ inputs.ref }}", "persist-credentials": false}},
			_siteTools,
			#Use & {uses: "./.cache/tools/services/sites/wordpress/build", with: {theme: "${{ inputs.theme }}", output: "${{ runner.temp }}/built.tgz"}},
			#Use & {"if": "inputs.upload", uses: actions.uploadArtifact.uses, with: {
				name:                "built-${{ inputs.name }}"
				path:                "${{ runner.temp }}/built.tgz"
				"if-no-files-found": "error"
				"retention-days":    1
			}},
		]
	}
}

workflows: "wordpress-deploy": wordpressDeployWorkflow

wordpressDeployWorkflow: #Workflow & {
	reusable: wordpressDeployReusable
	name:     "WordPress deploy"
	about: """
		Reusable: deploys a WordPress project to its server. Before the copy the server pulls the branch and installs the
		PHP dependencies; the compiled assets of the build workflow are copied by the rsync action; after it the caches
		are flushed. The caller decides when a deploy is asked for; the Environment belongs to the platform.
		"""
	on: {}
	permissions: contents: "read"
	accepts: ["self-repository", "secrets-inherit"]
	jobs: deploy: #Job & {
		timeoutMinutes: 15
		permissions: contents: "read"
		environment: "${{ inputs.environment }}"
		// A deploy that started is never cancelled, and two of one project never run together.
		concurrency: ci.#Concurrency & {group: "deploy-${{ inputs.name }}", cancelInProgress: false}
		steps: [
			harden,
			_siteTools,
			#Use & {uses: actions.downloadArtifact.uses, with: {name: "built-${{ inputs.name }}", path: "${{ runner.temp }}/built"}},
			#Use & {name: "Unpack the build, pull and install on the server", uses: "./.cache/tools/services/sites/wordpress/deploy", with: {
				phase:         "before"
				theme:         "${{ inputs.theme }}"
				composer:      "${{ inputs.composer }}"
				branch:        "${{ inputs.branch }}"
				"server-ip":   "${{ secrets.SERVER_IP }}"
				"ssh-port":    "${{ secrets.SSH_PORT }}"
				"ssh-user":    "${{ secrets.SSH_USER }}"
				"ssh-key":     "${{ secrets.SERVER_SSH_KEY }}"
				"deploy-path": "${{ secrets.DEPLOY_PATH }}"
			}},
			#Use & {name: "Copy the compiled assets", uses: actions.rsyncDeployments.uses, with: {
				switches:                   "-rvz"
				path:                       "unpacked/"
				"remote_path":              "${{ secrets.DEPLOY_PATH }}"
				"remote_host":              "${{ secrets.SERVER_IP }}"
				"remote_port":              "${{ secrets.SSH_PORT }}"
				"remote_user":              "${{ secrets.SSH_USER }}"
				"remote_key":               "${{ secrets.SERVER_SSH_KEY }}"
				"strict_hostkeys_checking": "true"
			}},
			#Use & {name: "Flush the WordPress caches", uses: "./.cache/tools/services/sites/wordpress/deploy", with: {
				phase:         "after"
				theme:         "${{ inputs.theme }}"
				"server-ip":   "${{ secrets.SERVER_IP }}"
				"ssh-port":    "${{ secrets.SSH_PORT }}"
				"ssh-user":    "${{ secrets.SSH_USER }}"
				"ssh-key":     "${{ secrets.SERVER_SSH_KEY }}"
				"deploy-path": "${{ secrets.DEPLOY_PATH }}"
			}},
		]
	}
}
