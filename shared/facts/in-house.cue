// The in-house components, one file per entry in ./in-house (its schema.cue says why).
package facts

import inhouse "cocreiamo.dev/monorepo/shared/facts/in-house:inhouse"

inHouse: inhouse.inHouse

// For the TypeScript code (shared/core/src/generated/facts.ts).
let _inHouse = inHouse
typed: inHouse: _inHouse
