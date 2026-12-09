// The files of infrastructure/, architecture/ and releases/ that are written from CUE. The lane of
// those folders adds its entries here and no other file of this directory (see generated.cue).
package monorepo

import "cocreiamo.dev/monorepo/shared/facts"

generated: "infrastructure/repositories.json": {
	from:    "shared/facts/repositories.cue"
	format:  "json"
	content: facts.repositories
}
