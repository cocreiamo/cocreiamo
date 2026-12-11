// The one registry of the files written from CUE: `mise run generate` writes each entry of
// `generated`, and `mise run generate:check` fails on a file that differs from what it writes.
//
// One entry per file of this folder, named from its key (requirement aRegisterEveryLaneAddsToHoldsOneEntryPerFile):
// the path without a leading dot, each `/` written `-`, an interpolation `\(name)` written `name`, then `.cue`
// (".github/workflows/\(name).yml" is github-workflows-name.yml.cue). Two changes that add different files never
// edit the same one. The root package `monorepo` (generated.cue) loads them for `mise run generate`.
//
// An entry names its source (`from`, a file or package of CUE), its format and its content. YAML and
// JSON are formatted by prettier as the rest of the repository is; `ts-const` writes the content as
// a `const` with its types, for TypeScript to import (a wrong name is then a compile error).
package generated

generated: [string]: #Generated

#Generated: #Yaml | #Json | #TsConst | #Text

#Yaml: {
	from:   string
	format: "yaml"
	// The comment at the top of the file: why it exists. The generator adds the notice that it is generated.
	about: string | *""
	// The version of each pinned action, written as the comment beside its `uses:`; take it from `ci.pins`.
	pins: [string]: string
	content: _
}

#Json: {
	from:    string
	format:  "json"
	content: _
}

#TsConst: {
	from:    string
	format:  "ts-const"
	exports: =~"^[a-zA-Z_][a-zA-Z0-9_]*$"
	content: _
}

// A file in a language no formatter here reads (Starlark): the content is its text, written as it is under the notice.
#Text: {
	from:    string
	format:  "text"
	content: string
}
