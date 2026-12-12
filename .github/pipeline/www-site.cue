package pipeline

import "cocreiamo.dev/monorepo/shared/ci"

// site.yml is called by ci.yml and www-site.yml and, pinned to a commit, by the sites of the private monorepo: its
// inputs and the secrets of its Environment are declared here, once, and every caller of this repository derives
// from them, and so is the workflow itself (siteWorkflow below): its steps are the actions of services/sites, which run
// in a repository that has no task runner.
siteReusable: ci.#Reusable & {
	file: ".github/workflows/site.yml"
	inputs: {
		environment:         {type: "string", description: "The Environment of the calling repository that holds the bucket's name and its token", default: "publish"}
		"working-directory": {type: "string", description: "The folder of the monorepo that holds the site (its package.json and status.toml)", default: "."}
		folder:              {type: "string", description: "The folder, inside the working directory, the build writes the site to", default: "_site"}
		headers:             {type: "string", description: "JSON file of the headers the site adds to the common ones; empty for none", default: "headers.json"}
		hosts:               {type: "string", description: "JSON file declaring each host the site may name, with its reason; empty or absent for none", default: "hosts.json"}
		rollback:            {type: "boolean", description: "Roll the live site back instead of building it; for a run a person starts", default: false}
		version:             {type: "string", description: "With rollback, the version to go back to; empty for the one before the live one", default: ""}
		status:              {type: "boolean", description: "The site has a status page; the caller then grants the job id-token write", default: false}
		"tools-ref":         {type: "string", description: "The commit of cocreiamo/cocreiamo the actions of services/sites are taken from; empty for the commit of the run, which a caller of another repository replaces with the commit it pins this workflow to", default: ""}
		attest:              {type: "boolean", description: "Attest the build provenance of the published site; the caller then grants the job id-token write and attestations write", default: false}
		"timeout-minutes":   {type: "number", description: "The budget of one job, in minutes; the job fails beyond it", default: 15}
	}
	secrets: {from: "environment", names: ["R2_ACCOUNT_ID", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY"]}
}

workflows: "www-site": wwwSiteWorkflow

wwwSiteWorkflow: #Workflow & {
	name: "Company site by hand"
	about: """
		Publishes the company site from main when a person asks, without a change to its files: the first
		publish after the pipeline moved here, a publish again, or a rollback to an earlier version. A push
		that changes www/ publishes through ci.yml; this calls the same reusable workflow, whose publishing
		job enters the Environment only from the default branch.
		"""
	on: workflow_dispatch: inputs: {
		rollback: {description: "Roll the live site back instead of building and publishing it", type: "boolean", default: false}
		version:  {description: "With rollback, the version to go back to; empty for the one before the live one", type: "string", default: ""}
	}
	permissions: contents: "read"
	accepts: ["self-repository", "secrets-inherit"]
	jobs: "publish-www": #Call & {
		reusable: siteReusable
		// The status page asks a token of the run (id-token), which names this repository to the monitor; the attestation of the site's build provenance needs id-token and attestations.
		permissions: {contents: "read", "id-token": "write", attestations: "write"}
		with:        {"working-directory": "www", status: true, attest: true, rollback: "${{ inputs.rollback }}", version: "${{ inputs.version }}"}
	}
}
