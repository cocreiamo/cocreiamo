// The workflows of the platform's pipeline (infrastructure/): the plan of a pull request, the plan and the
// apply of a merge, the daily drift check, and the publication of a release. Each signs in as the identity
// of its Environment and runs the typed tasks of infrastructure/ and of the root.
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

workflows: "drift": driftWorkflow

driftWorkflow: #Workflow & {
	name: "Drift"
	about: """
		Once a day every unit is compared with the real resources (ADR 0010), and everything that exists
		with what the states hold (everyResourceThatExistsIsHeldOrDeclared). A difference, or a resource nothing declares, becomes a
		pull request that adds a problem report to work/ with the same summary a pull request of a
		change gets: addresses and actions, never a value (ADR 0008). The job that compares signs in as
		the identity that only reads and writes nothing to the repository; the second job holds the App
		that proposes updates, in the Environment only the default branch enters, and receives nothing
		but the summary.
		"""
	on:                       {schedule: [{cron: "17 4 * * *"}], workflow_dispatch: {}}
	permissions:              {}
	defaultsWorkingDirectory: #infrastructure
	concurrency:              {group: "drift", cancelInProgress: false}
	accepts:                  ["self-repository"]
	jobs: {
		drift: #Job & {
			name:           "Plan of every unit"
			runsOn:         _runnerOfPlatform
			timeoutMinutes: 10
			environment:    "plan"
			permissions:    {actions: "read", contents: "read", "id-token": "write"}
			outputs: {
				changes: "${{ steps.plan.outputs.changes }}"
				plan:    "${{ steps.plan.outcome }}"
				reality: "${{ steps.reality.outcome }}"
				summary: "${{ steps.summary.outputs.found }}"
				alarms:  "${{ steps.alarms.outputs.found }}"
			}
			steps: list.Concat([[
				harden,
				checkout,
				installTools.infrastructure,
			], _cloudSignIn, [_atlasSetup], [
				#Run & {id: "plan", run: "mise run pipeline:plan"},
				// What exists and no state holds: the plan above sees only what the code knows (everyResourceThatExistsIsHeldOrDeclared). It reads the
				// plans the step above wrote, so it runs after it even when a unit failed.
				#Run & {id: "reality", "if": "always()", run: "mise run pipeline:check-reality"},
				_planArtifact,
				#Run & {id: "summary", "if": "always()", run: "mise run //:pipeline:summarize -- found"},
				#Use & {
					"if": "always() && steps.summary.outputs.found == 'true'"
					uses: actions.uploadArtifact.uses
					with: {name: "drift-summary", path: "infrastructure/.cache/pipeline/summary.md", "include-hidden-files": true, "retention-days": 1}
				},
				// The public logs of the last runs are searched for a value that must never be public (ADR 0008): a
				// finding fails this run.
				#Run & {env: GH_TOKEN: "${{ github.token }}", run: "mise run pipeline:leak-check"},
				// Said only when the comparison ran to the end, with or without a difference: the heartbeat watches
				// that the check runs, not what it finds.
				#Run & {run: "mise run pipeline:heartbeat"},
				// The alarms that otherwise only send an e-mail, a heartbeat down or a budget threshold crossed,
				// become a work record like a difference (requirement aCostOrStatusAlarmBecomesAWorkRecord).
				#Run & {id: "alarms", "if": "always()", run: "mise run pipeline:fetch-alarms -- .cache/pipeline/alarms.md"},
				#Use & {
					"if": "always() && steps.alarms.outputs.found == 'true'"
					uses: actions.uploadArtifact.uses
					with: {name: "alarms", path: "infrastructure/.cache/pipeline/alarms.md", "include-hidden-files": true, "retention-days": 1}
				},
			]])
		}
		report: #Job & {
			name:  "Record the difference"
			needs: ["drift"]
			// A difference, or a comparison that failed after it wrote a summary: not a later step of the job
			// (the search of the logs), which says nothing of the resources.
			when:           "always() && needs.drift.outputs.summary == 'true' && (needs.drift.outputs.plan == 'failure' || needs.drift.outputs.reality == 'failure' || needs.drift.outputs.changes == 'true')"
			runsOn:         _runnerOfPlatform
			timeoutMinutes: 10
			// Entered only from main: the key of the App that opens pull requests is a secret of this Environment,
			// handed over by the pipeline (ADR 0016).
			environment: environmentOf.updates
			permissions: {contents: "read", "pull-requests": "read"}
			steps: [
				harden,
				checkout,
				installTools.infrastructure,
				#Use & {uses: actions.downloadArtifact.uses, with: {name: "drift-summary", path: "infrastructure/.cache/pipeline"}},
				#Use & {id: "token", uses: actions.createAppToken.uses, with: {
					"client-id":   "${{ vars.BOT_APP_CLIENT_ID }}"
					"private-key": "${{ secrets.BOT_APP_PRIVATE_KEY }}"
					owner:         "${{ github.repository_owner }}"
					// This repository alone, and only to write a branch and a pull request.
					repositories:               "cocreiamo"
					"permission-contents":      "write"
					"permission-pull-requests": "write"
				}},
				// One branch for every drift: the action opens the pull request or updates the open one. The task writes the record.
				#Run & {
					id: "record"
					env: {
						RUN: "${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}"
					}
					run: "mise run pipeline:drift-report -- .cache/pipeline/summary.md \"$RUN\""
				},
				#Use & {id: "pull-request", uses: actions.createPullRequest.uses, with: {
					token:          "${{ steps.token.outputs.token }}"
					"sign-commits": true
					"add-paths":    "infrastructure/work"
					branch:         "drift/open"
					"commit-message": """
						chore: record the drift seen on ${{ steps.record.outputs.day }}

						Authored-By: platform / drift-check (none)
						"""
					title: "chore: record the drift of the resources as a problem report"
					body: """
						The daily drift check found that the resources differ from the code. The record `${{ steps.record.outputs.record }}` holds the plan summary (addresses and actions only, ADR-0008); the run is ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}.

						While this pull request is open, the check updates it and opens no other. The record stays open until a plan of every unit reports no difference.
						"""
				}},
			]
		}
		alarms: #Job & {
			name:           "Record the alarms"
			needs:          ["drift"]
			when:           "always() && needs.drift.outputs.alarms == 'true'"
			runsOn:         _runnerOfPlatform
			timeoutMinutes: 10
			environment:    environmentOf.updates
			permissions:    {contents: "read", "pull-requests": "read"}
			steps: [
				harden,
				checkout,
				installTools.infrastructure,
				#Use & {uses: actions.downloadArtifact.uses, with: {name: "alarms", path: "infrastructure/.cache/pipeline"}},
				#Use & {id: "token", uses: actions.createAppToken.uses, with: {
					"client-id":                "${{ vars.BOT_APP_CLIENT_ID }}"
					"private-key":              "${{ secrets.BOT_APP_PRIVATE_KEY }}"
					owner:                      "${{ github.repository_owner }}"
					repositories:               "cocreiamo"
					"permission-contents":      "write"
					"permission-pull-requests": "write"
				}},
				// One branch for every alarm: the action opens the pull request or updates the open one. The task writes the record.
				#Run & {
					id: "record"
					env: {
						RUN: "${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}"
					}
					run: "mise run pipeline:drift-report -- --alarms .cache/pipeline/alarms.md \"$RUN\""
				},
				#Use & {id: "pull-request", uses: actions.createPullRequest.uses, with: {
					token:          "${{ steps.token.outputs.token }}"
					"sign-commits": true
					"add-paths":    "infrastructure/work"
					branch:         "alarm/open"
					"commit-message": """
						chore: record the alarms raised on ${{ steps.record.outputs.day }}

						Authored-By: platform / drift-check (none)
						"""
					title: "chore: record a cost or status alarm as a problem report"
					body: """
						The daily check read an alarm that otherwise only sends an e-mail: a heartbeat down or a budget threshold crossed. The record `${{ steps.record.outputs.record }}` names each one (shares of the budget, never an amount); the run is ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}.

						While this pull request is open, the check updates it and opens no other.
						"""
				}},
			]
		}
	}
}

workflows: "publish": publishWorkflow

publishWorkflow: #Workflow & {
	name: "Publish"
	about: """
		DISABLED in the import: the job is guarded off. In the old repository a request that carries a
		credential of the promotion started it (releases/README.md); in the monorepo any branch can
		carry a workflow, so the release is rebound to the provenance of the image and the approval of
		the founder (a later round) before this file runs. Only `workflow_dispatch` starts it. One
		publication at a time, each to its end.
		"""
	on: workflow_dispatch: inputs: {
		source: {description: "The candidate image, by digest", type: "string", required: true}
		target: {description: "The release image", type: "string", required: true}
	}
	permissions: {}
	concurrency: {group: "publish", cancelInProgress: false}
	jobs: {
		copy: #Job & {
			name: "Copy of a tested image"
			// Off until the release is rebound (see the comment above).
			when:           "vars.RELEASE_ENABLED == 'true'"
			runsOn:         _runnerOfPlatform
			timeoutMinutes: 15
			permissions:    {contents: "read", packages: "write"}
			steps: [
				harden,
				checkout,
				#Use & {uses: actions.miseAction.uses, with: {version: miseVersion, cache: false, install_args: "node java"}},
				#Use & {uses: actions.dockerLogin.uses, with: {registry: "ghcr.io", username: "${{ github.actor }}", password: "${{ github.token }}"}},
				#Run & {
					env: {
						SOURCE_IMAGE: "${{ inputs.source }}"
						TARGET_IMAGE: "${{ inputs.target }}"
					}
					run: "mise run //:release:copy"
				},
			]
		}
		// The release carries its proof: a signature, the provenance of the run that released it and the list
		// of what the image holds, all kept in the registry beside the image and verifiable by anyone
		// (`cosign verify`, `gh attestation verify`). Runs only after the copy, whose digest it names; the job
		// that holds `packages: write` for the copy holds no tool but the copy.
		attest: #Job & {
			name:           "Signature, provenance and bill of materials of the release"
			needs:          ["copy"]
			when:           "vars.RELEASE_ENABLED == 'true'"
			runsOn:         _runnerOfPlatform
			timeoutMinutes: 15
			permissions:    {contents: "read", packages: "write", "id-token": "write", attestations: "write"}
			steps: [
				harden,
				checkout,
				#Use & {uses: actions.miseAction.uses, with: {version: miseVersion, cache: false, install_args: "node java"}},
				#Run & {
					id: "image"
					env: {
						SOURCE_IMAGE: "${{ inputs.source }}"
						TARGET_IMAGE: "${{ inputs.target }}"
					}
					run: "mise run //:release:describe"
				},
				#Use & {uses: actions.dockerLogin.uses, with: {registry: "ghcr.io", username: "${{ github.actor }}", password: "${{ github.token }}"}},
				#Use & {uses: actions.cosignInstaller.uses},
				#Run & {
					name: "Sign the image by its digest, keyless"
					env: REFERENCE: "${{ steps.image.outputs.name }}@${{ steps.image.outputs.digest }}"
					run: "mise run //:release:sign"
				},
				#Use & {uses: actions.sbom.uses, with: {
					image:                   "${{ steps.image.outputs.name }}@${{ steps.image.outputs.digest }}"
					format:                  "spdx-json"
					"output-file":           "sbom.spdx.json"
					"upload-artifact":       false
					"upload-release-assets": false
				}},
				#Use & {uses: actions.attestBuildProvenance.uses, with: {
					"subject-name":     "${{ steps.image.outputs.name }}"
					"subject-digest":   "${{ steps.image.outputs.digest }}"
					"push-to-registry": true
				}},
				#Use & {uses: actions.attest.uses, with: {
					"subject-name":     "${{ steps.image.outputs.name }}"
					"subject-digest":   "${{ steps.image.outputs.digest }}"
					"sbom-path":        "sbom.spdx.json"
					"push-to-registry": true
				}},
			]
		}
	}
}
