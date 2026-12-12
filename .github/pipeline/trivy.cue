package pipeline

import "list"

_trivyDownloads: #Downloads & {scope: "trivy", names: ["npm", "trivy"]}

workflows: "trivy": trivyWorkflow

trivyWorkflow: #Workflow & {
	name: "Trivy"
	about: """
		The OpenTofu and Terragrunt code of infrastructure/ against misconfiguration (`trivy config`), on a
		change to it, on main and weekly, reported to code scanning. The folder check runs the same scan
		through mise (`code:check`); this run adds the report to the Security tab. A finding is accepted only
		in infrastructure/.trivyignore, beside its reason and its expiry.
		"""
	on: {
		pull_request: intoDefaultBranch & {paths: ["infrastructure/**", ".github/workflows/trivy.yml"]}
		merge_group:  {}
		push: branches: ["main"]
		schedule:          [{cron: "29 4 * * 3"}]
		workflow_dispatch: {}
	}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "trivy-${{ github.event.pull_request.number || github.sha }}"}
	jobs: config: #Job & {
		timeoutMinutes: 15
		permissions:    {contents: "read", "security-events": "write"}
		steps: list.Concat([[
			harden,
			checkout,
			#Use & {uses: actions.miseAction.uses, with: {version: miseVersion, cache: false, install_args: "node java trivy"}},
		], _trivyDownloads.restore, [
			// The Trivy pinned in mise.toml: the action that wraps it installs it through a second action the organization does not allow.
			#Run & {run: "mise run //:trivy:scan"},
			// The merge queue scans and fails on a finding; the report reaches the Security tab from the push to main that follows, so the queue does not spend the API on an upload.
			#Use & {"if": "${{ !cancelled() && github.event_name != 'merge_group' }}", uses: actions.uploadSarif.uses, with: {sarif_file: "trivy.sarif", category: "trivy-config"}},
		], _trivyDownloads.save])
	}
}
