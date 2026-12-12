package pipeline

workflows: "dependency-review": dependencyReviewWorkflow

// The files the dependency graph of GitHub reads, here and as more ecosystems arrive: a change that touches
// none of them changes no dependency, so the review, which asks the API, does not run for it.
_dependencyManifests: [
	"**/package.json", "**/package-lock.json", "**/pnpm-lock.yaml",
	"**/pyproject.toml", "**/requirements*.txt", "**/uv.lock",
	"**/go.mod", "**/go.sum", "**/Cargo.toml", "**/Cargo.lock",
	".github/workflows/**", ".github/actions/**",
]

dependencyReviewWorkflow: #Workflow & {
	name: "Dependency review"
	about: """
		The dependencies a pull request adds or changes, against the advisories of GitHub. It asks the API, so it
		runs only when the pull request changes a file the dependency graph reads (requirement
		aPullRequestRunStaysWithinItsApiBudget). It holds no secret and no cloud credential, so it is safe for
		pull requests from forks.
		"""
	on: pull_request: intoDefaultBranch & {paths: _dependencyManifests}
	permissions: {}
	concurrency: _concurrencyByRequest & {group: "dependency-review-${{ github.event.pull_request.number }}"}
	jobs: dependencies: #Job & {
		name:           "Dependency review"
		timeoutMinutes: 5
		permissions: contents: "read"
		steps: [harden, checkout, #Use & {uses: actions.dependencyReview.uses}]
	}
}
