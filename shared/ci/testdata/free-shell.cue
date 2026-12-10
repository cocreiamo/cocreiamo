// A task that is a shell line, not the name of a mise task: it cannot be generated.
package examples

import "cocreiamo.dev/monorepo/shared/ci"

bad: ci.#Task & {task: "sh -c 'rm -rf /'"}
