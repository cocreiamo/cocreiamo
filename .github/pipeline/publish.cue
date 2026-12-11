package pipeline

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
