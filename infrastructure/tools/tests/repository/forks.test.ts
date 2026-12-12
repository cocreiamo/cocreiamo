import { join } from "node:path";

import { facts } from "../../../../shared/core/src/generated/facts.ts";
import { fitness } from "../../../../shared/core/src/testing.ts";
import { forkFaults } from "../../src/repository/forks.ts";
import { INFRASTRUCTURE, read } from "../tree/support.ts";

const unit = join(INFRASTRUCTURE, "source-control");
const declared = (
    JSON.parse(read(join(unit, "forks.generated.json"))) as {
        forks: string[];
    }
).forks;
const forksTf = read(join(unit, "forks.tf"));

fitness("everyForkIsDeclaredUnderTheNameOfItsUpstream", {
    check: forkFaults,
    conforming: { declared, snapshots: facts.thirdParty, unit: forksTf },
    violating: {
        input: {
            declared: ["anima-postgres", "yarp"],
            snapshots: {
                postgres: { refresh: true },
                yarp: { refresh: true },
                "opentelemetry-js": { refresh: false },
            },
            unit: 'resource "github_repository" "fork" {\n  for_each = toset(["anima-postgres", "yarp"])\n}\n',
        },
        violations: [
            "third_party/postgres is refreshed from a fork the code does not declare",
            "source-control/forks.tf does not read the forks from forks.generated.json",
            "source-control/forks.tf declares forks that are not those of forks.generated.json",
        ],
    },
});
