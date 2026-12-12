// The files written from CUE, one entry per file in ./generated (its schema.cue says why and how a file is named).
// `mise run generate` exports `generated` from this package.
package monorepo

import entries "cocreiamo.dev/monorepo/generated"

generated: entries.generated
