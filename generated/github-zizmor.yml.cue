package generated

import "list"

// What zizmor is told to accept in a file, and why: it is the design and not a mistake (the reason of each is
// in the `about` of the file that asks), so it is read beside the rule and nowhere else.
generated: ".github/zizmor.yml": {
	from:   ".github/pipeline"
	format: "yaml"
	about: """
		The findings of zizmor that the generated workflows accept, each asked for by the workflow's `accepts`.
		self-repository: the reusable workflow or the composite action is the one of this same commit, which is the code under review.
		secrets-inherit: the secrets of an Environment reach a reusable workflow only through inherit; the called job reads only those of its Environment.
		github-app: a backup must reach every repository of the installation, with read-only permissions.
		dangerous-triggers: agent-review.yml alone, on workflow_run: it runs the trusted code of the default branch, reads the diff of the pull request through the API as text, never checks out or executes the head, and holds only contents read and pull-requests write.
		"""
	pins: {}
	content: rules: {
		for rule in ["self-repository", "secrets-inherit", "github-app", "dangerous-triggers"] {
			(rule): ignore: list.SortStrings([for name, w in _workflows if list.Contains(w.accepts, rule) || (_base[name].on.schedule != _|_ && list.Contains(["self-repository", "secrets-inherit"], rule)) {"\(name).yml"}])
		}
	}
}

// The one workflow that may run on workflow_run; a second that asks for the exception fails generation.
_dangerousTriggers: [for name, w in _workflows if list.Contains(w.accepts, "dangerous-triggers") {name}] & ["agent-review"]
