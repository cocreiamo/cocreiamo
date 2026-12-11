import { join } from "node:path";

import { expect, test } from "vitest";

import { fitness } from "../../../../shared/core/src/testing.ts";
import {
    edgeAuditFaults,
    type EdgeAuditInput,
} from "../../src/repository/edge-audit.ts";
import { inFolder, MONOREPO, read } from "./support.ts";

const good: EdgeAuditInput = {
    workflow: read(join(MONOREPO, ".github/workflows/audit-log.yml")),
    task: inFolder("tools/src/audit/edge-log.ts"),
    archive: inFolder("bootstrap/audit-log.tf"),
};

fitness("edgeAuditLogIsReadDailyThroughTheApi", {
    check: edgeAuditFaults,
    conforming: good,
    violating: {
        input: {
            ...good,
            workflow: `${good.workflow}\n    environment: plan\n`,
        },
        violations: ["the workflow runs in the plan Environment"],
    },
});

test("the edge audit log: each way the contract can be broken is reported", () => {
    const copy = good.task.indexOf('"storage"');
    const moved = `${good.task.slice(0, copy)}${good.task.slice(copy)}`.replace(
        'seal(context, "edge-audit");',
        "",
    );
    expect(edgeAuditFaults({ ...good, task: moved })).toEqual([
        "the task does not encrypt the log",
        "the log is copied before it is encrypted",
    ]);
    expect(
        edgeAuditFaults({
            ...good,
            task: good.task.replace(
                "\"cp\",",
                "\"cp\", \"--no-clobber\",",
            ),
        }),
    ).toEqual(["the archive may be replaced"]);
    expect(
        edgeAuditFaults({
            ...good,
            workflow: good.workflow.replace("schedule:", ""),
        }),
    ).toEqual(["the workflow is not scheduled"]);
    expect(
        edgeAuditFaults({
            ...good,
            workflow: `${good.workflow}      - uses: actions/upload-artifact@0000000000000000000000000000000000000000 # v7\n`,
        }),
    ).toEqual(["a second copy of the log leaves the job as an artifact"]);
});
