package inhouse

inHouse: "shared/tools/src/bin/show-codeql-languages.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Prints the languages CodeQL analyses that a change touches, from the files git lists, so a pull request and the merge queue analyse only those"
	reason:     "CodeQL has no input that skips a language with no changed file, a path filter of GitHub skips a whole workflow and not one language of its matrix, and a filter action lists the files of a pull request through the API this saves; one typed function over the list git prints reuses the map of languages of the code scanning check"
	alternatives: [
		{name: "GitHub Actions path filters", url: "https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#onpushpull_requestpull_request_targetpathspaths-ignore", read: "2026-12-11"},
		{name: "CodeQL action configuration", url: "https://docs.github.com/en/code-security/code-scanning/creating-an-advanced-setup-for-code-scanning/customizing-your-advanced-setup-for-code-scanning", read: "2026-12-11"},
		{name: "dorny/paths-filter", url: "https://github.com/dorny/paths-filter", read: "2026-12-11"},
	]
}
