// `mise run //:pull-request:adopt`: brings the records of the open pull request of a scheduled workflow into the
// working tree and names its branch (PREFIX, BASE, FALLBACK, TAKE, GH_TOKEN).
import { main, requireEnv } from "../../../../shared/core/src/index.ts";

import { writeOutputs } from "../output.ts";
import type { Period } from "../pull-request-branch.ts";
import { adoptOpenPullRequest } from "../records.ts";

await main(() => {
    const env = requireEnv(["PREFIX", "BASE", "FALLBACK"] as const);
    const fallback = env.FALLBACK as Period | "none";
    if (!["day", "week", "month", "none"].includes(fallback))
        throw new Error(
            `FALLBACK must be day, week, month or none, not ${env.FALLBACK}`,
        );
    const take = (process.env["TAKE"] ?? "")
        .split(/\s+/)
        .filter((path) => path !== "");
    writeOutputs(
        adoptOpenPullRequest(
            { prefix: env.PREFIX, base: env.BASE, fallback, take },
            process.env["GITHUB_REPOSITORY"],
            new Date(),
        ),
    );
});
