// The actions the workflows use that shared/ci/actions.cue does not list, each pinned to a commit with
// the version the commit is; the pins of both files are written beside every `uses:` of a generated
// workflow, and the update bot reads both (the custom manager of .github/renovate.json). A pin is
// changed here and nowhere else.
package pipeline

import "cocreiamo.dev/monorepo/shared/ci"

#Action: {
	uses:    =~"^[A-Za-z0-9_./-]+@[0-9a-f]{40}$"
	// Whether a step of it asks the REST API of GitHub with the job's token, from the hourly allowance every
	// workflow of the repository shares (requirement aPullRequestRunStaysWithinItsApiBudget).
	githubApi: bool | *false
	version: =~"^v[0-9]+(\\.[0-9]+){0,2}$"
}

actions: [string]: #Action
actions: {for k, a in ci.actions {(k): {uses: a.uses, version: a.version}}}
actions: {
	attest:                {uses: "actions/attest@1e69f48acb82d1966a394da916b4c1698aa569d6", version: "v4.2.2", githubApi: true}
	attestBuildProvenance: {uses: "actions/attest-build-provenance@4d101475d8b20a2381f78447822ac1eab6504dd8", version: "v4.2.2", githubApi: true}
	cache:                 {uses: "actions/cache@55cc8345863c7cc4c66a329aec7e433d2d1c52a9", version: "v6.1.0"}
	cacheRestore:          {uses: "actions/cache/restore@55cc8345863c7cc4c66a329aec7e433d2d1c52a9", version: "v6.1.0"}
	cacheSave:             {uses: "actions/cache/save@55cc8345863c7cc4c66a329aec7e433d2d1c52a9", version: "v6.1.0"}
	createAppToken:        {uses: "actions/create-github-app-token@f418cff399f7aef4c2f0ad47e25ca7a6abbdd6fc", version: "v3.4.0"}
	dependencyReview:      {uses: "actions/dependency-review-action@bbc44d14a204704ccc493733616cd1e93a0321ec", version: "v5.0.1", githubApi: true}
	labeler:               {uses: "actions/labeler@bf12e9b00b37c5c0ca2b87b79b2daf7891dbda13", version: "v7.0.0", githubApi: true}
	trunkUploader:         {uses: "trunk-io/analytics-uploader@6bc623e3c4b7a80d7a35badde2a8e8be1e78605d", version: "v3.0.0"}
	sbom:                  {uses: "anchore/sbom-action@dfcb83b97731532d72be422cbc51ee64adb6fd56", version: "v0.24.4"}
	setupAtlas:            {uses: "ariga/setup-atlas@faac62728ba43fdb33f8a304971906342cc5b724", version: "v0.7"}
	awsCredentials:        {uses: "aws-actions/configure-aws-credentials@45666896f5d8e0f10ae255413f3a4cdd03bdc8f5", version: "v6.3.1"}
	codeqlAnalyze:         {uses: "github/codeql-action/analyze@915412ff23e8b7659517e607487dbeae018f2934", version: "v4.39.5", githubApi: true}
	codeqlInit:            {uses: "github/codeql-action/init@915412ff23e8b7659517e607487dbeae018f2934", version: "v4.39.5", githubApi: true}
	uploadSarif:           {uses: "github/codeql-action/upload-sarif@915412ff23e8b7659517e607487dbeae018f2934", version: "v4.39.5", githubApi: true}
	fuzzersBuild:          {uses: "google/clusterfuzzlite/actions/build_fuzzers@884713a6c30a92e5e8544c39945cd7cb630abcd1", version: "v1"}
	fuzzersRun:            {uses: "google/clusterfuzzlite/actions/run_fuzzers@884713a6c30a92e5e8544c39945cd7cb630abcd1", version: "v1", githubApi: true}
	googleAuth:            {uses: "google-github-actions/auth@7c6bc770dae815cd3e89ee6cdf493a5fab2cc093", version: "v3"}
	osvScanner:            {uses: "google/osv-scanner-action/osv-scanner-action@32d3cd482bdadfb38b186c0ad1b031902d55d932", version: "v2.7.1"}
	scorecard:             {uses: "ossf/scorecard-action@23f22cd43608bae7a1f1fa2603d7314dee9538a5", version: "v2.6.0", githubApi: true}
	createPullRequest:     {uses: "peter-evans/create-pull-request@3ffccacd46053766916f087ce41d627c0b8cf2d1", version: "v8.1.3", githubApi: true}
	enableAutoMerge:       {uses: "peter-evans/enable-pull-request-automerge@a660677d5469627102a1c1e11409dd063606628d", version: "v3.0.0", githubApi: true}
	renovate:              {uses: "renovatebot/github-action@6ade2f452bcca36cb9f578a9ca21cb1f16894fa5", version: "v48.0.1", githubApi: true}
	cosignInstaller:       {uses: "sigstore/cosign-installer@881c63bd87e38389154debd8331404ce7ca8a3ab", version: "v4.1.4"}
	dockerLogin:           {uses: "docker/login-action@8aa5831fb8d48d8f76594c7ddde61ae58019f550", version: "v4.8.0"}
	zapBaseline:           {uses: "zaproxy/action-baseline@de8ad967d3548d44ef623df22cf95c3b0baf8b25", version: "v0.15.0"}
}

// The version of mise every workflow sets up.
miseVersion: "2026.11.16"

// Every pin of both files, `uses` to version: what the generator writes as the comment of each `uses:`.
pins: {
	ci.pins
	for _, a in actions {(a.uses): a.version}
}

// The most steps that ask the API with the job's token in the run of one pull request, every path filter
// matching and every matrix at its declared size; it may only fall (requirement aPullRequestRunStaysWithinItsApiBudget).
pullRequestApiBudget: 26
