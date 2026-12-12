// What the jobs of CI download, each kept in a cache under a key of what names it, and which pull requests run
// the whole CI. The GitHub API answers every workflow of the repository from one hourly allowance, which stacked
// pull requests that push often exhausted (decision 2026-12-10-ci-downloads-are-cached-by-design).
package pipeline

import (
	"list"
	"strings"
)

// One download a tool makes when it runs, kept between runs.
#Download: {
	// The tools, as a lock file of mise names them, whose run makes the download: a job that installs one of
	// them restores this cache (the contract test everyJobThatInstallsAToolRestoresTheCacheOfItsDownloads).
	tools: [string, ...string]
	// The directories kept, one per line, relative to the workspace or under the home directory.
	path: string
	// The files whose content names what is downloaded; empty for a download the tool refreshes by itself.
	from: [...string]
	// Whether the download asks the REST API of GitHub; the step that runs the tool then passes the job's token.
	githubApi: bool
	// The cache holds files named by their checksum, which the tool checks: when the files that name it change,
	// the newest entry is restored and the tool adds what is missing.
	byContent: bool | *false
	// The key changes every run: the newest entry is restored and the tool brings it up to date.
	refreshes: len(from) == 0
	// A refreshed cache another job wrote is a useful start for this one; otherwise a job restores only its own,
	// so a job that never runs the tool neither restores nor saves it.
	acrossJobs: bool | *false
}

downloads: [string]: #Download
downloads: {
	// npm ci fills it from the registry, and checks every package against the integrity of the lock file.
	npm: {tools: ["node"], path: "~/.npm", from: ["package-lock.json"], githubApi: false, byContent: true}
	// tflint --init asks the API for the release of each ruleset, its assets and their attestation.
	"tflint-rulesets": {tools: ["tflint"], path: "infrastructure/.cache/tflint-plugins", from: ["infrastructure/.tflint.hcl"], githubApi: true}
	// The providers OpenTofu keeps in TF_PLUGIN_CACHE_DIR; the checksums of each lock file still guard them.
	"opentofu-providers": {tools: ["opentofu"], path: "infrastructure/.cache/plugins", from: ["infrastructure/**/.terraform.lock.hcl"], githubApi: false, byContent: true}
	// The modules CUE fetches from its registry for the dependencies of cue.mod.
	"cue-modules": {tools: ["cue"], path: "~/.cache/cue", from: ["cue.mod/module.cue"], githubApi: false}
	// The vulnerability database and the checks bundle; trivy downloads them again only when they are out of date.
	trivy: {tools: ["trivy"], path: "~/.cache/trivy", from: [], githubApi: false}
	// The archives Bazel downloads (toolchains, npm packages, providers), kept by checksum; the lock of the modules names every one.
	"bazel-repo": {tools: ["aqua:bazelbuild/bazelisk"], path: "~/.cache/bazel-repo", from: ["MODULE.bazel.lock"], githubApi: false, byContent: true}
	// What Bazel built, kept by content, and the Bazel that bazelisk fetched.
	"bazel-disk": {tools: ["aqua:bazelbuild/bazelisk"], path: "~/.cache/bazel/disk\n~/.cache/bazelisk\n", from: [], githubApi: false, acrossJobs: true}
}

_hashOf: {for name, d in downloads if !d.refreshes {(name): "${{ hashFiles(\(strings.Join([for f in d.from {"'\(f)'"}], ", "))) }}"}}

// The restore of every download before the task of a job and the save after it, by a run of the default branch
// only. `scope` tells apart the jobs whose refreshed caches differ (a folder and its task); `names` are the
// downloads of the tools the job installs, every one by default.
#Downloads: {
	scope:   string
	names:   [...or([for n, _ in downloads {n}])] | *[for n, _ in downloads {n}]
	_prefix: {for name, _ in downloads {(name): "\(name)-\(_cacheKey)-"}}
	restore: [for name, d in downloads if list.Contains(names, name) {
		#Use & {
			id:   "\(name)-restore"
			uses: actions.cacheRestore.uses
			with: {
				path: d.path
				if !d.refreshes {key: _prefix[name] + _hashOf[name]}
				if d.byContent {"restore-keys": _prefix[name]}
				if d.refreshes {
					key:            "\(_prefix[name])\(scope)-${{ github.sha }}"
					"restore-keys": "\(_prefix[name])\(scope)-\n" + [if d.acrossJobs {"\(_prefix[name])\n"}, ""][0]
				}
			}
		}
	}]
	save: [for name, d in downloads if list.Contains(names, name) {
		#Use & {
			id: "\(name)-save"
			if !d.refreshes {"if": "success() && steps.\(name)-restore.outputs.cache-hit != 'true' && \(_onDefaultBranch)"}
			if d.refreshes {"if": "success() && \(_onDefaultBranch)"}
			uses: actions.cacheSave.uses
			with: {path: d.path, key: "${{ steps.\(name)-restore.outputs.cache-primary-key }}"}
		}
	}]
}

// The full CI runs for a pull request into the default branch, in the merge queue and on a push. A pull request
// stacked on another branch runs only the checks of the folders it touches: the jobs `stacked` names; every other
// job of a workflow run by pull requests is skipped by `fullRun`, or the workflow takes pull requests only into
// the default branch (`intoDefaultBranch`). The merge queue runs everything before a change reaches main.
defaultBranch:     "main"
fullRun:           "github.event_name != 'pull_request' || github.base_ref == '\(defaultBranch)'"
intoDefaultBranch: {branches: [defaultBranch]}
stacked: {
	// The checks of the pull request itself run on any base, so that a stacked one is seen and refused.
	"pull-request": ["title", "flow"]
	ci: ["required", "changes", "affected", "plan", "folders", "whole-tree", "www-site"]
}
