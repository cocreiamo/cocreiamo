// The catalog SLSA Build track: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"slsa": {
		"name":    "SLSA Build track"
		"version": "v1.0"
		"read":    "2026-12-09"
		"items": {
			"SLSA-L1-1": {
				"title":   "The build follows one consistent process"
				"level":   "build-l1"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"SLSA-L1-2": {
				"title":   "Provenance exists: platform, process and top-level inputs of the build"
				"level":   "build-l1"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"SLSA-L1-3": {
				"title":   "Provenance is distributed to the consumers of the artefact"
				"level":   "build-l1"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"SLSA-L2-1": {
				"title":   "The build runs on a hosted platform, not on a workstation"
				"level":   "build-l2"
				"control": "workflows-run-on-standard-hosted-runners"
			}
			"SLSA-L2-2": {
				"title":   "Provenance is signed by the build platform"
				"level":   "build-l2"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"SLSA-L2-3": {
				"title":   "Consumers verify the signature of the provenance before use"
				"level":   "build-l2"
				"control": "deploys-verify-the-provenance-of-what-they-deploy"
			}
			"SLSA-L3-1": {
				"title":   "Runs of the build cannot influence one another"
				"level":   "build-l3"
				"control": "release-builds-are-isolated-and-signing-is-out-of-reach-of-build-steps"
			}
			"SLSA-L3-2": {
				"title":   "The signing material is out of reach of the steps a project defines"
				"level":   "build-l3"
				"control": "release-builds-are-isolated-and-signing-is-out-of-reach-of-build-steps"
			}
		}
	}
}
