package pipeline

import (
	"list"
	"cocreiamo.dev/monorepo/shared/ci"
	"cocreiamo.dev/monorepo/shared/facts"
)

#infrastructure: "infrastructure"

// The second cloud platform is entered by federation, when the Environment has a role for it. `only` is the
// condition a step must also meet (the plan signs in only when it has something to plan).
#CloudSignIn: {
	only: string | *""
	steps: [
		#Use & {
			if only != "" {"if": only}
			uses: actions.googleAuth.uses
			with: {
				workload_identity_provider: "${{ vars.GOOGLE_WORKLOAD_IDENTITY_PROVIDER }}"
				service_account:            "${{ vars.GOOGLE_SERVICE_ACCOUNT }}"
			}
		},
		#Use & {
			"if": [if only != "" {"\(only) && vars.AWS_ROLE_ARN != ''"}, "vars.AWS_ROLE_ARN != ''"][0]
			uses: actions.awsCredentials.uses
			with: {
				"role-to-assume": "${{ vars.AWS_ROLE_ARN }}"
				"aws-region":     "eu-central-1"
			}
		},
	]
}

_cloudSignIn: (#CloudSignIn & {}).steps

// The Atlas CLI, for the comparison of the D1 schemas with their migrations (the plan runs it). The bot token of Atlas Cloud
// is a secret of the Environment plan.
_atlasSetup: #Use & {
	uses: actions.setupAtlas.uses
	with: {"cloud-token": "${{ secrets.ATLAS_CLOUD_TOKEN }}"}
}

// The artifact of the plan holds encrypted files only: anyone signed in to GitHub can download it.
_artifact: {for n in ["plan", "apply"] {
	(n): #Use & {
		_when: string | *"always()"
		"if":  _when
		uses:  actions.uploadArtifact.uses
		with: {
			name:                   n
			path:                   "infrastructure/.cache/pipeline/artifact"
			"include-hidden-files": true
			"if-no-files-found":    "ignore"
			"retention-days":       7
		}
	}
}}

_planArtifact: _artifact.plan

_runnerOfPlatform: "ubuntu-26.04"

// plan.yml: called by ci.yml, whose job `required` waits for it, so a red plan blocks a merge, in the pull request and in
// the merge queue. It always ends in success or failure; the step `scope` says when there is nothing to plan.
planReusable: ci.#Reusable & {
	file:    ".github/workflows/plan.yml"
	inputs:  {}
	secrets: {from: "none", names: []}
}

_planScoped: "steps.scope.outputs.run == 'true'"

_planDownloads: #Downloads & {scope: "plan"}

workflows: "plan": planWorkflow

planWorkflow: #Workflow & {
	reusable: planReusable
	name:     "Plan"
	about: """
		Called by `ci.yml`, whose job `required` waits for it: a red plan blocks a merge, in the pull
		request and in the merge queue. The job enters its Environment only for a pull request from a
		branch of this repository and in the merge queue, a condition a fork cannot meet; elsewhere it is
		skipped. When it runs it ends in success or failure; the step `scope` says when there is nothing
		to plan (a change no plan reads), and the steps after it wait on its answer. A plan of the units a change touches is
		made with the identity that only reads (ADR 0006, 0007, 0008): addresses and actions, never a
		value.
		"""
	on:                       {}
	permissions:              {}
	defaultsWorkingDirectory: #infrastructure
	accepts:                  ["self-repository"]
	jobs: plan: #Job & {
		name:           "Plan of the changed units"
		runsOn:         _runnerOfPlatform
		timeoutMinutes: 10
		"when":         facts.notFromAFork
		environment:    "plan"
		permissions:    {contents: "read", "id-token": "write", "pull-requests": "write"}
		steps: list.Concat([[
			harden,
			#Checkout & {with: {"fetch-depth": 0}},
			installTools.infrastructure,
			// The pipeline is one folder of the monorepo: a change that touches nothing a plan reads has nothing to plan, and the job then succeeds saying so. A doubt runs the plan.
			#Run & {
				id: "scope"
				env: {
					EVENT:           "${{ github.event_name }}"
					REPOSITORY:      "${{ github.repository }}"
					HEAD_REPOSITORY: "${{ github.event.pull_request.head.repo.full_name }}"
					BASE:            "${{ github.event.pull_request.base.sha || github.event.merge_group.base_sha }}"
				}
				run: "mise run pipeline:check-scope"
			},
		], _planDownloads.restore, (#CloudSignIn & {only: _planScoped}).steps, [_atlasSetup & {"if": _planScoped}], [
			// tflint is among the tools installed here; whatever asks the GitHub API uses the job's token, not the allowance of a shared address.
			#Run & {"if": _planScoped, env: GITHUB_TOKEN: "${{ github.token }}", run: "mise run pipeline:plan -- --affected"},
			_planArtifact & {_when: "always() && \(_planScoped)"},
			#Run & {
				"if": "always() && github.event_name == 'pull_request' && \(_planScoped) && hashFiles('infrastructure/.cache/pipeline/summary.md') != ''"
				env:  {GH_TOKEN: "${{ github.token }}", PULL_REQUEST: "${{ github.event.pull_request.number }}"}
				run:  "mise run //:pipeline:comment-plan"
			},
		]])
	}
}
