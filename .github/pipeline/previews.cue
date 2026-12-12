// The preview of a pull request of a site (ADR 0002 of services/sites): a build with no credential, started by the
// pull request, keeps the built site as an artifact; a second workflow, started by the end of that build and so always
// the default branch's file, uploads it under pr-<number>/ of the site's preview bucket with a token that reaches that
// bucket alone. The typed command decides whether the run may publish and of which pull request; the workflows carry
// the wiring only. A preview is not a release: neither workflow attests anything.
package pipeline

import "cocreiamo.dev/monorepo/shared/facts"

// The artifact the build keeps and the publication reads, and where the publication puts it.
_previewArtifact: "preview-site"
_previewDownload: ".cache/preview"

// What the build keeps of a site in the folder `dir`: the built site and its headers file, under one artifact whose
// root is that folder, so the publication finds `<download>/<folder>` and `<download>/headers.json`.
_previewSiteFolder: "_site"
_previewHeaders:    "headers.json"

// The actions of services/sites at the commit of the run: on the publication, the default branch's.
_previewTools: #Use & {
	uses: actions.checkout.uses
	with: {
		repository:                  "cocreiamo/cocreiamo"
		ref:                         "${{ github.sha }}"
		path:                        ".cache/tools"
		"sparse-checkout":           "/.node-version\n/package.json\n/package-lock.json\n/services/sites/\n/shared/core/package.json\n/shared/core/src/process.ts\n"
		"sparse-checkout-cone-mode": false
		"persist-credentials":       false
	}
}

// One build and one publication for each site that has previews; the site of the company is the folder www/.
_previewFolders: {"cocreiamo-www": "www"}

for id, p in facts.previews {
	let dir = _previewFolders[id]
	let buildFile = "\(dir)-preview-build"
	let buildName = "Preview build of \(dir)"

	workflows: (buildFile): #Workflow & {
		name: buildName
		about: """
			Builds the site of \(dir)/ for a pull request of this repository and keeps it as the artifact
			`\(_previewArtifact)`, for the preview that `\(dir)-preview.yml` publishes when this has finished (ADR 0002
			of services/sites). It holds no secret and enters no Environment; the build of a pull request from a fork
			is never published.
			"""
		on: pull_request: intoDefaultBranch & {paths: ["\(dir)/**"]}
		permissions: contents: "read"
		concurrency: {group: "\(buildFile)-${{ github.event.pull_request.number }}", cancelInProgress: true}
		accepts: ["self-repository"]
		jobs: build: #Job & {
			name:           "Build the preview"
			timeoutMinutes: 15
			permissions: contents: "read"
			steps: [
				harden,
				#Use & {uses: actions.checkout.uses, with: {"fetch-depth": 0, "persist-credentials": false}},
				_previewTools,
				#Use & {uses: "./.cache/tools/services/sites/build", with: {"working-directory": dir, test: "false"}},
				#Use & {uses: actions.uploadArtifact.uses, with: {
					name:                   _previewArtifact
					path:                   "\(dir)/\(_previewSiteFolder)\n\(dir)/\(_previewHeaders)\n"
					"include-hidden-files": true
					"if-no-files-found":    "error"
					"retention-days":       1
				}},
			]
		}
	}

	workflows: "\(dir)-preview": #Workflow & {
		name: "Preview of \(dir)"
		about: """
			DISABLED until the platform has created the preview bucket, its token and the Environment
			`\(p.environment)` (unit sites of infrastructure/): only `workflow_dispatch`, which publishes nothing. With them,
			the trigger is `workflow_run: {workflows: ["\(buildName)"], types: ["completed"]}`, which runs the default
			branch's file at the end of each build of `\(buildFile).yml` (ADR 0002 of services/sites). The run downloads the
			built site as data, never runs it and never checks out the pull request; the typed command publishes it
			under pr-<number>/ of the preview bucket only on the default branch, for a build of this repository, with
			the number read from the event. A preview is not a release: it is never attested (decision of the
			founder, 2026-12-11).
			"""
		on: workflow_dispatch: {}
		permissions: contents: "read"
		accepts: ["self-repository"]
		jobs: publish: #Job & {
			name:           "Publish the preview"
			timeoutMinutes: 15
			environment:    environmentOf[p.environment]
			// Reading the artifact of another run needs actions: read; nothing here may attest.
			permissions: {contents: "read", actions: "read", attestations?: "none", "id-token"?: "none"}
			concurrency: {group: "\(dir)-preview-${{ github.event.workflow_run.head_branch }}", cancelInProgress: false}
			steps: [
				harden,
				_previewTools,
				#Use & {uses: actions.downloadArtifact.uses, with: {
					name:           _previewArtifact
					path:           _previewDownload
					"run-id":       "${{ github.event.workflow_run.id }}"
					"github-token": "${{ github.token }}"
				}},
				#Use & {uses: "./.cache/tools/services/sites/preview", with: {
					folder:              "\(_previewDownload)/\(_previewSiteFolder)"
					headers:             "\(_previewDownload)/\(_previewHeaders)"
					host:                p.host
					bucket:              "${{ vars.\(facts.environments[p.environment].variables[0]) }}"
					"account-id":        "${{ secrets.\(facts.secretSets.sitePublish[0]) }}"
					"access-key-id":     "${{ secrets.\(facts.secretSets.sitePublish[1]) }}"
					"secret-access-key": "${{ secrets.\(facts.secretSets.sitePublish[2]) }}"
				}},
			]
		}
	}
}
