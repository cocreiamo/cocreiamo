import { readFileSync } from "node:fs";
import { join } from "node:path";
import { parse } from "jsonc-parser";

import { fitness } from "../../../core/src/testing.ts";
import { declaredNames } from "../../src/lib/tracked-text.ts";
import {
    type WorkerConfig,
    workerLogFaults,
} from "../../src/lib/worker-logs.ts";
import { MONOREPO } from "../helpers/tree-roots.ts";

const workers: WorkerConfig[] = declaredNames(MONOREPO, [
    "services/*/wrangler.jsonc",
]).map((name) => ({
    name,
    config: parse(readFileSync(join(MONOREPO, name), "utf8")) as unknown,
}));

fitness("everyWorkerDeclaresItsLogsAndRecordsNoInvocation", {
    check: (configs: readonly WorkerConfig[]) =>
        configs.length === 0
            ? ["no Worker configuration was found"]
            : configs.flatMap(workerLogFaults),
    conforming: workers,
    violating: {
        input: [
            {
                name: "services/a/wrangler.jsonc",
                config: { observability: { enabled: true } },
            },
        ],
        violations: [
            "services/a/wrangler.jsonc: the invocation log is on; set observability.logs.invocation_logs to false in services/workers.cue",
            "services/a/wrangler.jsonc: no head sampling rate of logs between 0 and 1 is declared",
        ],
    },
});
