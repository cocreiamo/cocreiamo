// An action pinned by a tag, not by a commit: it cannot be generated.
package examples

import "cocreiamo.dev/monorepo/shared/ci"

bad: ci.#Use & {uses: "actions/checkout@v4"}
