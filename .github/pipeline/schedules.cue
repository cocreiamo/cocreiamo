// The workflows that run on a schedule or by hand and write something: a backup, a mirror, the proposals of
// the update bot, the records of what is due, the weekly reports.
package pipeline

// The token of the App that proposes updates, for this repository alone and only to write a branch and a pull request.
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

updatesWorkflow: #Workflow & {
	name: "Updates"
	about: """
		Renovate, run by us (ADR-0016): once a day it proposes, as pull requests, the new versions of what the
		repositories listed below pin. It applies nothing: a pull request is merged by a person, after its checks.
		"""
	on:          {schedule: [{cron: "23 4 * * *"}], workflow_dispatch: {}}
	permissions: {}
	// One run at a time: two would open the same pull requests twice.
	concurrency: {group: "updates", cancelInProgress: false}
	jobs: propose: #Job & {
		name:           "Propose updates"
		runsOn:         "ubuntu-26.04"
		timeoutMinutes: 30
		// Entered only from main: the key of the App that opens the pull requests is a secret of this Environment, handed over by the pipeline.
		environment: environmentOf.updates
		permissions: contents: "read"
		steps: [
			harden,
			checkout,
			#Use & {id: "token", uses: actions.createAppToken.uses, with: {
				"client-id":   "${{ vars.BOT_APP_CLIENT_ID }}"
				"private-key": "${{ secrets.BOT_APP_PRIVATE_KEY }}"
				owner:         "${{ github.repository_owner }}"
				// The repositories the tool covers: its token reaches these and no other, and only to read and propose. A repository is added here.
				repositories:               "cocreiamo,cocreiamo-private"
				"permission-contents":      "write"
				"permission-pull-requests": "write"
				"permission-workflows":     "write"
				// To propose the fix of a known vulnerability first.
				"permission-vulnerability-alerts": "read"
				// Read by the tool's first query of a repository and by its checks of a branch (its documentation, "Running as a GitHub App"). A public repository answers without them; a private one fails the run with "platform-unknown-error" (the runs of 2026-12-06 to 2026-12-08).
				"permission-issues":         "read"
				"permission-statuses":       "read"
				"permission-checks":         "read"
				"permission-administration": "read"
			}},
			#Use & {uses: actions.renovate.uses, with: {configurationFile: ".github/renovate-global.json", token: "${{ steps.token.outputs.token }}", "renovate-version": "45.6.3"}},
		]
	}
}

readinessWorkflow: #Workflow & {
	name: "Readiness"
	about: """
		Once a week the readiness report counts every gap that may only fall, compares it with the report
		committed last and writes ONE work record in work/, through ONE pull request that a lasting report
		updates (skills/keeping-readiness, skills/verifying-hosted-first). Counts only: the repository is public.
		The job holds the App that proposes updates, in the Environment only the default branch enters, as
		drift.yml does.
		"""
	on:          {schedule: [{cron: "47 5 * * 1"}], workflow_dispatch: {}}
	permissions: {}
	concurrency: {group: "readiness", cancelInProgress: false}
	accepts:     ["self-repository"]
	jobs: report: #Job & {
		name:           "Weekly readiness report"
		runsOn:         "ubuntu-26.04"
		timeoutMinutes: 30
		environment:    environmentOf.updates
		permissions:    {actions: "read", contents: "read", "pull-requests": "read"}
		steps: [
			harden,
			_fullCheckout,
			installTools.root,
			// One open pull request at a time: its record is the one this run updates.
			#Run & {name: "Take the record of the open pull request", id: "open", env: {PREFIX: "readiness/", BASE: "main", FALLBACK: "day", TAKE: "shared/readiness work", GH_TOKEN: "${{ github.token }}"}, run: "mise run //:pull-request:adopt"},
			#Run & {name: "Report", env: GH_TOKEN: "${{ github.token }}", run: "mise run readiness:report -- --write"},
			_botToken,
			#Propose & {name: "Commit, signed, and open or update the pull request", with: {
				"add-paths":      "work\nshared/readiness\n"
				branch:           "${{ steps.open.outputs.branch }}"
				"commit-message": "chore(work): the weekly readiness report\n\nAuthored-By: platform / readiness-report (none)\n"
				title:            "chore(work): the weekly readiness report"
				body: """
					The weekly readiness report: counts only, compared with the report committed last. The work record `source: readiness-report` holds the blockers and whether the freeze is on; the run is ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}.
					While this pull request is open, the next run updates it and opens no other.

					"""
			}},
		]
	}
}

auditLogWorkflow: #Workflow & {
	name: "Audit log"
	about: """
		Once a day the audit log of the edge platform account is read through its API with the token that
		only reads, and kept encrypted (requirement edgeAuditLogIsReadDailyThroughTheApi). The entries name
		people, so nothing of them is printed or kept in clear in a public place.
		"""
	on:                       {schedule: [{cron: "41 4 * * *"}], workflow_dispatch: {}}
	permissions:              {}
	defaultsWorkingDirectory: "infrastructure"
	concurrency:              {group: "audit-log", cancelInProgress: false}
	accepts:                  ["self-repository"]
	jobs: edge: #Job & {
		name:           "Read the audit log of the edge platform"
		runsOn:         "ubuntu-26.04"
		timeoutMinutes: 10
		// Main alone enters; its identity is the only writer of the archive.
		environment: environmentOf."audit-archive"
		permissions: {contents: "read", "id-token": "write"}
		steps: [
			harden,
			checkout,
			installTools.infrastructure,
			#Use & {uses: actions.googleAuth.uses, with: {workload_identity_provider: "${{ vars.GOOGLE_WORKLOAD_IDENTITY_PROVIDER }}", service_account: "${{ vars.GOOGLE_SERVICE_ACCOUNT }}"}},
			#Run & {run: "mise run audit:fetch-edge-log"},
			#Use & {uses: actions.uploadArtifact.uses, with: {name: "edge-audit-log", path: "infrastructure/.cache/pipeline/artifact", "include-hidden-files": true, "if-no-files-found": "error", "retention-days": 7}},
		]
	}
}

ledgerWorkflow: #Workflow & {
	name: "Ledger"
	about: """
		Once a day the metering ledger receives the records of the day before, one file per producer, from
		the sources each producer reads (decision 2026-12-10-the-metering-ledger-starts-now); then the report
		of the month before is computed from the ledger alone, once. The bucket is under a lock without end and
		its token can only add: a record is never changed or deleted. Metadata only, never content.
		"""
	on:          {schedule: [{cron: "29 3 * * *"}], workflow_dispatch: {}}
	permissions: {}
	concurrency: {group: "ledger", cancelInProgress: false}
	accepts:     ["github-app", "self-repository"]
	jobs: record: #Job & {
		name:           "Record the day and report the month"
		runsOn:         "ubuntu-26.04"
		timeoutMinutes: 20
		// Main alone enters; the token of the bucket and of the analytics are secrets of this Environment, written by infrastructure/ledger.
		environment: environmentOf.ledger
		permissions: contents: "read"
		steps: [
			harden,
			checkout,
			// The usage of the organization is read with the App of the ledger, whose one permission is to read the organization's administration.
			#Use & {id: "token", uses: actions.createAppToken.uses, with: {
				"client-id":                              "${{ vars.LEDGER_APP_CLIENT_ID }}"
				"private-key":                            "${{ secrets.LEDGER_APP_PRIVATE_KEY }}"
				owner:                                    "${{ github.repository_owner }}"
				"permission-organization-administration": "read"
				"permission-actions":                     "read"
			}},
			installTools.root,
			#Run & {
				env: {
					GH_TOKEN:                   "${{ steps.token.outputs.token }}"
					GITHUB_ORGANIZATION:        "${{ github.repository_owner }}"
					R2_ACCOUNT_ID:              "${{ secrets.R2_ACCOUNT_ID }}"
					R2_ACCESS_KEY_ID:           "${{ secrets.R2_ACCESS_KEY_ID }}"
					R2_SECRET_ACCESS_KEY:       "${{ secrets.R2_SECRET_ACCESS_KEY }}"
					CLOUDFLARE_ANALYTICS_TOKEN: "${{ secrets.CLOUDFLARE_ANALYTICS_TOKEN }}"
					R2_BUCKET:                  "${{ vars.R2_BUCKET }}"
				}
				run: "mise run //shared:ledger:export-usage"
			},
			#Run & {
				env: {
					R2_ACCOUNT_ID:        "${{ secrets.R2_ACCOUNT_ID }}"
					R2_ACCESS_KEY_ID:     "${{ secrets.R2_ACCESS_KEY_ID }}"
					R2_SECRET_ACCESS_KEY: "${{ secrets.R2_SECRET_ACCESS_KEY }}"
					R2_BUCKET:            "${{ vars.R2_BUCKET }}"
				}
				run: "mise run //shared:ledger:report"
			},
		]
	}
}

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

dueWorkflow: #Workflow & {
	name: "Due"
	about: """
		The dates written in files become work records: once a day the shared scan writes a record for
		each thing that falls due and opens ONE pull request with them, through a maintained action
		that signs the commit with the App that proposes updates; nothing found leaves nothing
		(skills/verifying-hosted-first). The Environment `updates` holds the App credentials (as in drift.yml),
		so it runs every day. A deadline is filed 30 days before and again 7 days before while its record
		is open; a register that cannot be read fails the run (mise run due:records).
		"""
	on:          {schedule: [{cron: "41 5 * * *"}], workflow_dispatch: {}}
	permissions: {}
	concurrency: {group: "due", cancelInProgress: false}
	accepts:     ["self-repository"]
	jobs: scan: #Job & {
		name:           "Write the records of what is due"
		timeoutMinutes: 15
		environment:    environmentOf.updates
		permissions:    {contents: "read", "pull-requests": "read"}
		steps: [
			harden,
			_fullCheckout,
			installTools.root,
			// The records the open pull request holds count as filed: they are copied in, so the scan does not write them again under another day.
			#Run & {name: "Take the records of the open pull request", id: "open", env: {PREFIX: "due/scan-", BASE: "${{ github.ref_name }}", FALLBACK: "day", TAKE: "work", GH_TOKEN: "${{ github.token }}"}, run: "mise run //:pull-request:adopt"},
			#Run & {name: "Scan", run: "mise run //:due:records"},
			_botToken,
			// Nothing new is due: no change in work/, so no commit and no pull request.
			#Propose & {name: "Commit, signed, and open or update the pull request", with: {
				"add-paths":      "work"
				branch:           "${{ steps.open.outputs.branch }}"
				"commit-message": "chore(work): records of what is due"
				title:            "chore(work): records of what is due"
				body: """
					Work records written by the due scan: things that fall due within their lead time, and the next occurrences of closed recurring records.

					Each record names its source in the field source; a record that exists for a source is never written again. Close or drop the records you deal with.

					"""
			}},
		]
	}
}

reviewWorkflow: #Workflow & {
	name: "Review"
	about: """
		Prepares the monthly review of the processes and of the risks (requirement
		theMonthlyReviewIsPreparedByAScheduledJob): one work record that holds the measures, the open
		risks, the gaps and the changes of the month, and opens ONE pull request with it, through a
		maintained action that signs the commit with the App that proposes updates. The copilot brings
		the record to the founder in chat; a month that has its record gets no second one
		(skills/verifying-hosted-first). DISABLED in the import: no schedule, only `workflow_dispatch`, until the
		Environment `updates` is entered from this repository; with it, the schedule is
		`cron: "17 6 1 * *"` (the first of each month).
		"""
	on:          {workflow_dispatch: {}}
	permissions: {}
	accepts:     ["self-repository"]
	jobs: review: #Job & {
		name:           "Write the review of the month"
		timeoutMinutes: 15
		environment:    environmentOf.updates
		permissions:    {contents: "read", "pull-requests": "read"}
		steps: [
			harden,
			_fullCheckout,
			installTools.root,
			#Run & {name: "Name the month", id: "month", env: {PREFIX: "review/", BASE: "main", FALLBACK: "month", GH_TOKEN: "${{ github.token }}"}, run: "mise run //:pull-request:adopt"},
			#Run & {name: "Write the review of the month", run: "mise run //:review:records"},
			_botToken,
			// The month has its record already: no change in work/, so no commit and no pull request.
			#Propose & {name: "Commit, signed, and open the pull request", with: {
				"add-paths":      "work"
				branch:           "${{ steps.month.outputs.branch }}"
				"commit-message": "chore(work): the monthly review of the processes and of the risks"
				title:            "chore(work): the monthly review of the processes and of the risks"
				body:             "The review of the month, prepared from the series of measures, the risks, the open work and the decisions. The copilot brings it to the founder in chat."
			}},
		]
	}
}

metricsSeriesWorkflow: #Workflow & {
	name: "Metrics series"
	about: """
		Appends the last complete week of the measures of the way of working to the time series of the
		monorepo (`architecture/metrics/series.csv`, append-only) and opens a pull request with it,
		through a maintained action that signs the commit with the App that proposes updates.
		DISABLED in the import: no schedule, only `workflow_dispatch`, because the measures read the
		history of a repository that starts empty here; it runs weekly on Monday once the series of the
		monorepo is settled.
		"""
	on:          {workflow_dispatch: {}}
	permissions: {}
	accepts:     ["self-repository"]
	jobs: series: #Job & {
		name:           "Append the last complete week"
		timeoutMinutes: 15
		environment:    environmentOf.updates
		permissions:    {contents: "read", "pull-requests": "read"}
		steps: [
			harden,
			_fullCheckout,
			installTools.root,
			#Run & {name: "Name the week", id: "week", env: {PREFIX: "metrics/series-", BASE: "main", FALLBACK: "week", GH_TOKEN: "${{ github.token }}"}, run: "mise run //:pull-request:adopt"},
			#Run & {name: "Append the last complete week", run: "mise run //:metrics:week"},
			_botToken,
			// The series holds the last week already: no change, so no commit and no pull request.
			#Propose & {name: "Commit, signed, and open the pull request", with: {
				"add-paths":      "architecture/metrics/series.csv"
				branch:           "${{ steps.week.outputs.branch }}"
				"commit-message": "chore(metrics): append the last complete week to the series"
				title:            "chore(metrics): append the last complete week to the series"
				body:             "The measures of the last complete week, generated by the metrics series task. Append-only: no line of the series is changed."
			}},
		]
	}
}
