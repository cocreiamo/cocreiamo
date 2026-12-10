// `mise run //:pipeline:comment-plan`: the plan summary as the comment of its pull request (PULL_REQUEST, GITHUB_REPOSITORY, GH_TOKEN).
import { main, requireEnv } from "../../../../shared/core/src/index.ts";

import { commentPlan } from "../pipeline.ts";

await main(() => {
    const env = requireEnv([
        "PULL_REQUEST",
        "GITHUB_REPOSITORY",
        "GH_TOKEN",
    ] as const);
    commentPlan(
        env.PULL_REQUEST,
        env.GITHUB_REPOSITORY,
        process.argv[2] ?? "infrastructure/.cache/pipeline/summary.md",
    );
});
