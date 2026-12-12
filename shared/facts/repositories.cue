// The repositories of the organization and the settings the platform writes to each: the one
// source of infrastructure/repositories.json (generated, see generated/infrastructure-repositories.json.cue) and of
// the typed names `facts.repositories` in TypeScript.
package facts

#Repository: {
	allow_auto_merge:            bool
	allow_merge_commit:          bool
	allow_rebase_merge:          bool
	allow_squash_merge:          bool
	allow_update_branch:         bool
	delete_branch_on_merge:      bool
	has_issues?:                 bool
	web_commit_signoff_required: bool
	merge_commit_message:        "PR_BODY" | "PR_TITLE" | "BLANK"
	merge_commit_title:          "PR_TITLE" | "MERGE_MESSAGE"
	squash_merge_commit_message: "PR_BODY" | "COMMIT_MESSAGES" | "BLANK"
	squash_merge_commit_title:   "PR_TITLE" | "COMMIT_OR_PR_TITLE"
}

// What every repository of the organization has; a repository states only where it differs.
_standard: #Repository & {
	allow_auto_merge:   true
	allow_merge_commit: true
	allow_rebase_merge: false
	allow_squash_merge: true
	// A pull request behind main can be brought up to date from its page; the merge queue tests it with main anyway (decision 2026-12-11-the-queue-never-stalls).
	allow_update_branch:         true
	delete_branch_on_merge:      true
	merge_commit_message:        "PR_TITLE"
	merge_commit_title:          "MERGE_MESSAGE"
	squash_merge_commit_message: "COMMIT_MESSAGES"
	squash_merge_commit_title:   "COMMIT_OR_PR_TITLE"
	web_commit_signoff_required: false
}

repositories: [=~"^[a-z0-9][a-z0-9-]*$"]: #Repository
repositories: {
	cocreiamo:           _standard & {has_issues: false}
	"cocreiamo-private": _standard
	knowledge:           _standard & {has_issues: false}
	rogita:              _standard & {has_issues: false}
}

// For the TypeScript code (shared/core/src/generated/facts.ts).
let _repositories = repositories
typed: repositories: _repositories
