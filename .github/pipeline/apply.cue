package pipeline

import "list"

workflows: "apply": applyWorkflow

applyWorkflow: #Workflow & {
	name: "Apply"
	about: """
		A merge to main is planned, then waits for the maintainer, then is applied (ADR 0006, 0007).
		What is applied is the plan that was approved: the apply job takes the encrypted plans of this
		same run and never plans again. Every unit is planned, not only the ones the merge changed: a
		run that was cancelled or refused leaves nothing behind that a later run would miss. One run at
		a time, and a run in progress is never cancelled: two applies never overlap.
		"""
	on: {
		push: {
			branches: ["main"]
			paths: [
				"infrastructure/**",
				"!infrastructure/docs/**",
				"!infrastructure/skills/**",
				"!infrastructure/model/**",
				"!infrastructure/tests/**",
				"!infrastructure/**/*.md",
				"!infrastructure/configured-by-hand.yaml",
				"!infrastructure/deadlines.yaml",
				".github/workflows/apply.yml",
				".github/actions/install-tools/**",
			]
		}
		workflow_dispatch: {}
	}
	permissions:              {}
	defaultsWorkingDirectory: #infrastructure
	concurrency:              {group: "apply", cancelInProgress: false}
	accepts:                  ["self-repository"]
	jobs: {
		plan: #Job & {
			name:           "Plan of every unit"
			runsOn:         _runnerOfPlatform
			timeoutMinutes: 10
			environment:    "plan"
			// Read only, for the verdict of the reviewer (the gate step).
			permissions: {contents: "read", "id-token": "write", "pull-requests": "read", statuses: "read"}
			outputs: {
				changes:  "${{ steps.plan.outputs.changes }}"
				handover: "${{ steps.handover.outputs.changed }}"
				auto:     "${{ steps.gate.outputs.auto }}"
			}
			steps: list.Concat([[
				harden,
				// The commit before, to see whether this one changes a handover or the permissions of a token.
				#Checkout & {with: {"fetch-depth": 2}},
				installTools.infrastructure,
				#Run & {id: "handover", run: "mise run //:pipeline:detect-handover"},
			], _cloudSignIn, [_atlasSetup], [
				#Run & {id: "plan", run: "mise run pipeline:plan"},
				// Who approves (ADR-0021): the maintainer, unless the switch in doors.toml is on, the plan has no
				// destroy, replace, import or one-way door, nothing the apply runs from changed, and the reviewer
				// App, which is not the writer of the change, left a positive verdict on the pull request. It
				// reads only; it fails closed, and its answer picks the Environment.
				#Run & {
					id: "gate"
					env: {
						GH_TOKEN:   "${{ github.token }}"
						PLAN_CLEAR: "${{ steps.plan.outputs.clear }}"
						REPOSITORY: "${{ github.repository }}"
						COMMIT:     "${{ github.sha }}"
					}
					run: "mise run pipeline:gate -- --repository \"$REPOSITORY\" --sha \"$COMMIT\""
				},
				// What the maintainer reads before approving: addresses and actions.
				#Run & {
					"if": "always() && hashFiles('infrastructure/.cache/pipeline/summary.md') != ''"
					run:  "mise run //:pipeline:summarize -- append"
				},
				_planArtifact,
			]])
		}
		apply: #Job & {
			name:           "Apply of the approved plans"
			needs:          ["plan"]
			when:           "needs.plan.outputs.changes == 'true' || needs.plan.outputs.handover == 'true'"
			runsOn:         _runnerOfPlatform
			timeoutMinutes: 60
			// Entered only from main. "apply" waits for the maintainer to approve the run; "apply-auto" has
			// no reviewer and is chosen only by the gate above.
			environment: "${{ needs.plan.outputs.auto == 'true' && 'apply-auto' || 'apply' }}"
			permissions: {contents: "read", "id-token": "write"}
			steps: list.Concat([[
				harden,
				checkout,
				installTools.infrastructure,
			], _cloudSignIn, [
				#Use & {uses: actions.downloadArtifact.uses, with: {name: "plan", path: "infrastructure/.cache/pipeline/artifact"}},
				// First, so that what is applied finds the permissions it needs.
				#Run & {run: "mise run pipeline:update-token-permissions"},
				#Run & {run: "mise run pipeline:apply"},
				#Run & {run: "mise run pipeline:handover"},
				_artifact.apply,
			]])
		}
	}
}
