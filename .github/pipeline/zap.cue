package pipeline

workflows: "zap": zapWorkflow

zapWorkflow: #Workflow & {
	name: "ZAP baseline"
	about: """
		A passive scan (OWASP ZAP baseline) of the public hostnames of the Workers and the sites, weekly and
		when asked. It reports and never fails the run and never blocks a deploy; the accepted findings, each
		with its reason, are in .github/zap/rules.tsv. The Workers' hostnames are the audiences of
		services/workers.cue; the sites' are the repository variable ZAP_SITE_URLS, set by the platform, so
		that no tenant is named here.
		"""
	on:          {schedule: [{cron: "37 3 * * 5"}], workflow_dispatch: {}}
	permissions: {}
	jobs: {
		targets: #Job & {
			timeoutMinutes: 5
			permissions: contents: "read"
			outputs: targets:      "${{ steps.list.outputs.targets }}"
			steps: [
				harden,
				checkout,
				#Use & {uses: actions.miseAction.uses, with: {version: miseVersion, cache: false, install_args: "node java"}},
				#Run & {id: "list", env: ZAP_SITE_URLS: "${{ vars.ZAP_SITE_URLS }}", run: "mise run //:zap:list-targets"},
			]
		}
		scan: #Job & {
			needs:          ["targets"]
			"when":         "needs.targets.outputs.targets != '[]'"
			timeoutMinutes: 20
			permissions: contents: "read"
			strategy: {matrix: target: "${{ fromJSON(needs.targets.outputs.targets) }}"}
			steps: [
				harden,
				checkout,
				#Use & {uses: actions.zapBaseline.uses, with: {
					target:              "${{ matrix.target }}"
					rules_file_name:     ".github/zap/rules.tsv"
					fail_action:         false
					allow_issue_writing: false
					artifact_name:       "zap-report-${{ strategy.job-index }}"
				}},
			]
		}
	}
}
