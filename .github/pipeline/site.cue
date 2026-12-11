package pipeline

import "cocreiamo.dev/monorepo/shared/ci"

// The one road of a static site, from a pull request to the live site. A pull request builds, tests, checks and
// runs the budgets of Lighthouse once; a push to the default branch only builds and publishes what the pull request
// already judged (the bucket's token is in an Environment that only the default branch enters). The tools are
// downloaded once: the packages by the hash of the lock files, Lighthouse by the hash of the file that pins it.
_siteIsRelease:     _onDefaultBranch
_siteIsPullRequest: "github.event_name == 'pull_request'"
_siteDirectory:     "${{ inputs.working-directory }}"
_siteFolder:        "${{ format('{0}/{1}', inputs.working-directory, inputs.folder) }}"
_siteHeaders:       "${{ inputs.headers != '' && format('{0}/{1}', inputs.working-directory, inputs.headers) || '' }}"
_siteHasBudgets:    "hashFiles(format('{0}/lighthouserc.json', inputs.working-directory)) != ''"
_siteToolsPath:     ".cache/tools"

// hashFiles reads only paths relative to the workspace, so the key of the Lighthouse cache is hashed here, where the
// path of the tools is known, and not in the action from its own absolute path.
_siteLighthousePin: "${{ hashFiles('\(_siteToolsPath)/services/sites/src/lighthouse.ts') }}"

// The actions of services/sites, from the commit of the run or the one a caller of another repository pins. Only what a site's job reads is fetched: the actions, the typed command, the root package.json and lock that npm ci reads as one workspace, and the one file of the shared core it starts programs with.
_siteTools: #Use & {
	uses: actions.checkout.uses
	with: {
		repository:                  "cocreiamo/cocreiamo"
		ref:                         "${{ inputs.tools-ref || github.sha }}"
		path:                        _siteToolsPath
		"sparse-checkout":           "/.node-version\n/package.json\n/package-lock.json\n/services/sites/\n/shared/core/package.json\n/shared/core/src/process.ts\n"
		"sparse-checkout-cone-mode": false
		"persist-credentials":       false
	}
}

workflows: "site": siteWorkflow

siteWorkflow: #Workflow & {
	reusable: siteReusable
	name:     "Site"
	about: """
		Reusable: the one road of a static site, called by the site of the company in this repository and, pinned to
		a commit, by the sites of the private monorepo. A pull request builds the site, tests it, checks what every
		site must hold and runs its Lighthouse budgets once; a push to the default branch, or a run a person starts
		there, builds and publishes the site and nothing else; a run with rollback on puts an earlier version live.
		The jobs that touch the live site name the Environment of the calling repository, which only the default
		branch enters, so a workflow of a branch cannot publish. The standard and the exact caller are in
		`skills/keeping-a-site-repository/SKILL.md`; the steps are the actions of services/sites.
		"""
	on: {}
	permissions: contents: "read"
	accepts: ["self-repository"]
	jobs: {
		site: #Job & {
			when:           "${{ !inputs.rollback }}"
			timeoutMinutes: "${{ inputs.timeout-minutes }}"
			permissions: contents: "read"
			// Only a pull request's superseded run is cancelled.
			concurrency: ci.#Concurrency & {group: "site-${{ github.ref }}", cancelInProgress: "${{ github.event_name == 'pull_request' }}"}
			steps: [
				harden,
				// The whole history: the build of a site may count its commits.
				#Use & {uses: actions.checkout.uses, with: {"fetch-depth": 0, "persist-credentials": false}},
				_siteTools,
				#Use & {uses: "./.cache/tools/services/sites/build", with: {"working-directory": _siteDirectory, test: "${{ \(_siteIsPullRequest) }}"}},
				// What every site must hold (SiteStandards in the model of services/sites): a site carries no model of its own.
				#Use & {"if": _siteIsPullRequest, uses: "./.cache/tools/services/sites/check", with: {
					folder:  _siteFolder
					headers: _siteHeaders
					hosts:   "${{ inputs.hosts != '' && hashFiles(format('{0}/{1}', inputs.working-directory, inputs.hosts)) != '' && format('{0}/{1}', inputs.working-directory, inputs.hosts) || '' }}"
				}},
				// The budgets run once, on a pull request alone.
				#Use & {"if": "\(_siteIsPullRequest) && \(_siteHasBudgets)", uses: "./.cache/tools/services/sites/lighthouse", with: {"working-directory": _siteDirectory, folder: "${{ inputs.folder }}", pin: _siteLighthousePin}},
				// The default branch is the only one that saves the cache of the tool, so it fills it when it is empty.
				#Use & {"if": "\(_siteIsRelease) && \(_siteHasBudgets)", uses: "./.cache/tools/services/sites/lighthouse", with: {"working-directory": _siteDirectory, warm: "true", pin: _siteLighthousePin}},
				// What is published is what was built: the job that publishes builds nothing.
				#Use & {"if": _siteIsRelease, uses: actions.uploadArtifact.uses, with: {
					name:                   "site"
					path:                   "${{ format('{0}/{1}', inputs.working-directory, inputs.folder) }}\n${{ inputs.headers != '' && format('{0}/{1}', inputs.working-directory, inputs.headers) || inputs.working-directory }}\n"
					"include-hidden-files": true
					"if-no-files-found":    "error"
					"retention-days":       1
				}},
			]
		}
		publish: #Job & {
			needs:          ["site"]
			when:           _siteIsRelease
			timeoutMinutes: "${{ inputs.timeout-minutes }}"
			environment:    "${{ inputs.environment }}"
			// id-token and attestations are for the attestation of the build provenance (attest); a called job holds no more than its caller grants, so every caller grants both.
			permissions: {contents: "read", "id-token": "write", attestations: "write"}
			// A publication or a rollback that started is never cancelled, and two of one site never run together.
			concurrency: ci.#Concurrency & {group: "site-live", cancelInProgress: false}
			steps: [
				harden,
				_siteTools,
				#Use & {uses: actions.downloadArtifact.uses, with: {name: "site", path: _siteDirectory}},
				#Use & {id: "archive", "if": "inputs.attest", uses: "./.cache/tools/services/sites/archive", with: folder: _siteFolder},
				#Use & {"if": "inputs.attest", uses: actions.attestBuildProvenance.uses, with: {"subject-path": "${{ steps.archive.outputs.path }}", "subject-name": "site"}},
				// The bill of materials of what builds the site, from its lock file at the commit published, beside the provenance (releasedArtefactsCarryProvenanceAndBillOfMaterials).
				#Use & {"if": "inputs.attest", uses: actions.checkout.uses, with: {path: ".cache/source", "persist-credentials": false}},
				#Use & {"if": "inputs.attest", uses: actions.sbom.uses, with: {
					path:                    ".cache/source/${{ inputs.working-directory }}"
					format:                  "spdx-json"
					"output-file":           "${{ runner.temp }}/site.spdx.json"
					"upload-artifact":       false
					"upload-release-assets": false
				}},
				#Use & {"if": "inputs.attest", uses: actions.attest.uses, with: {
					"subject-path": "${{ steps.archive.outputs.path }}"
					"subject-name": "site"
					"sbom-path":    "${{ runner.temp }}/site.spdx.json"
				}},
				#Use & {uses: "./.cache/tools/services/sites", with: {
					folder:              _siteFolder
					headers:             _siteHeaders
					bucket:              "${{ vars.SITE_BUCKET }}"
					"account-id":        "${{ secrets.R2_ACCOUNT_ID }}"
					"access-key-id":     "${{ secrets.R2_ACCESS_KEY_ID }}"
					"secret-access-key": "${{ secrets.R2_SECRET_ACCESS_KEY }}"
				}},
			]
		}
		// The status page of the site (services/status): after each publication, the site's status.toml, or nothing for the defaults, is sent to the one monitor with a token of this run.
		status: #Job & {
			needs:          ["publish"]
			when:           "${{ inputs.status }}"
			timeoutMinutes: 5
			permissions:    {contents: "read", "id-token": "write"}
			steps: [
				harden,
				#Use & {uses: actions.checkout.uses, with: {"persist-credentials": false, "sparse-checkout": "${{ inputs.working-directory }}/status.toml", "sparse-checkout-cone-mode": false}},
				_siteTools,
				#Use & {uses: "./.cache/tools/services/sites/status", with: "working-directory": _siteDirectory},
			]
		}
		rollback: #Job & {
			when:           "${{ inputs.rollback }}"
			timeoutMinutes: "${{ inputs.timeout-minutes }}"
			environment:    "${{ inputs.environment }}"
			permissions: contents: "read"
			concurrency: ci.#Concurrency & {group: "site-live", cancelInProgress: false}
			steps: [
				harden,
				_siteTools,
				#Use & {uses: "./.cache/tools/services/sites/rollback", with: {
					version:             "${{ inputs.version }}"
					bucket:              "${{ vars.SITE_BUCKET }}"
					"account-id":        "${{ secrets.R2_ACCOUNT_ID }}"
					"access-key-id":     "${{ secrets.R2_ACCESS_KEY_ID }}"
					"secret-access-key": "${{ secrets.R2_SECRET_ACCESS_KEY }}"
				}},
			]
		}
	}
}
