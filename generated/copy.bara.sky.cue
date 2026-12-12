package generated

import "cocreiamo.dev/monorepo/shared/facts"

// Copybara's configuration, the whole file: the mirrors, the import of their pull requests and one workflow per
// fork of third_party/ (shared/facts/copybara.cue).
generated: "copy.bara.sky": {
	from:    "shared/facts/copybara.cue"
	format:  "text"
	content: facts.copybaraConfig
}
