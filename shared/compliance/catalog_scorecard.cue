// The catalog OpenSSF Scorecard: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"scorecard": {
		"name":    "OpenSSF Scorecard"
		"version": "v5.7.0 as served by the API on 2026-12-09"
		"read":    "2026-12-09"
		"items": {
			"SC-Binary-Artifacts": {
				"title":   "No generated executable is committed"
				"level":   "high"
				"control": "no-binary-executable-is-committed-outside-a-declared-allow-list"
			}
			"SC-Branch-Protection": {
				"title":   "The default and release branches are protected"
				"level":   "high"
				"control": "main-branch-protected"
			}
			"SC-CI-Tests": {
				"title":   "Recent changes run tests in a CI system"
				"level":   "low"
				"control": "required-checks-run-in-the-merge-queue-and-are-never-skipped"
				"narrows": {
					"any": [
						{
							"component": "private-monorepo"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"SC-CII-Best-Practices": {
				"title":   "The project holds an OpenSSF Best Practices badge"
				"level":   "low"
				"control": "the-public-monorepo-holds-the-openssf-best-practices-badge"
			}
			"SC-Code-Review": {
				"title":   "Recent changes are reviewed by a person before the merge"
				"level":   "high"
				"control": "a-lot-without-a-verdict-of-success-is-never-merged"
			}
			"SC-Contributors": {
				"title":   "Contributors come from several organisations"
				"level":   "low"
				"control": "a-scorecard-check-we-cannot-act-on-is-a-declared-exception-with-its-reason"
			}
			"SC-Dangerous-Workflow": {
				"title":   "No workflow runs untrusted code with privileges or injects script"
				"level":   "critical"
				"control": "workflows-never-run-on-pull-request-target"
			}
			"SC-Dependency-Update-Tool": {
				"title":   "An update tool is enabled"
				"level":   "high"
				"control": "dependency-updates-are-proposed-automatically"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"SC-Fuzzing": {
				"title":   "Fuzzing or property tests run"
				"level":   "medium"
				"control": "parsers-are-fuzzed-on-change-and-weekly"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"SC-License": {
				"title":   "A licence file is present"
				"level":   "low"
				"control": "every-file-licensed"
				"narrows": {
					"any": [
						{
							"component": "private-monorepo"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"SC-Maintained": {
				"title":   "The project shows recent activity"
				"level":   "high"
				"control": "repository-shows-continuous-maintenance-activity"
			}
			"SC-Packaging": {
				"title":   "The project publishes a package from a workflow"
				"level":   "medium"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"SC-Pinned-Dependencies": {
				"title":   "Dependencies of builds are pinned by hash"
				"level":   "medium"
				"control": "workflows-secure"
			}
			"SC-SAST": {
				"title":   "Static analysis runs on changes"
				"level":   "medium"
				"control": "code-scanning-runs-on-every-change-and-weekly"
			}
			"SC-SBOM": {
				"title":   "A software bill of materials exists in source, pipeline or release"
				"level":   "medium"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"SC-Security-Policy": {
				"title":   "A security policy with a contact exists"
				"level":   "medium"
				"control": "every-security-policy-names-private-reporting"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"SC-Signed-Releases": {
				"title":   "Release assets carry signatures or provenance"
				"level":   "high"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"SC-Token-Permissions": {
				"title":   "Workflow tokens hold the least privilege"
				"level":   "high"
				"control": "workflows-declare-minimal-permissions"
			}
			"SC-Vulnerabilities": {
				"title":   "No known unfixed vulnerability is open"
				"level":   "high"
				"control": "artefacts-and-dependencies-are-scanned-for-known-vulnerabilities"
				"narrows": {
					"any": [
						{
							"component": "private-monorepo"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"SC-Webhooks": {
				"title":   "Webhooks carry an authentication secret"
				"level":   "critical"
				"control": "inbound-webhooks-authenticate-their-origin-with-a-secret"
			}
		}
	}
}
