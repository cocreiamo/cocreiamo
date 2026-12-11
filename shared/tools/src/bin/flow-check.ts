// `mise run //shared:flow:check`: the two rules of a pull request on its way to main that no setting of
// GitHub enforces: its base is the default branch (no stack), and an agent's pull request is within the
// limit of work in progress (src/lib/pull-request-flow.ts, shared/facts/pull-request-flow.cue). It reads the pull request from the
// event GitHub Actions writes, the open ones through one `gh pr list`, and the history from git.
import { readFileSync } from "node:fs";

import {
    capture,
    facts,
    main,
    parseJsonText,
    requireEnv,
} from "../../../core/src/index.ts";
import {
    landedAt,
    parseOpenPullRequests,
    stackFault,
    wipFault,
} from "../lib/pull-request-flow.ts";

const CHECK = "shared/tools/src/bin/flow-check.ts";

await main(() => {
    const env = requireEnv([
        "GH_TOKEN",
        "GITHUB_REPOSITORY",
        "GITHUB_EVENT_PATH",
    ] as const);
    const event = parseJsonText(
        env.GITHUB_EVENT_PATH,
        readFileSync(env.GITHUB_EVENT_PATH, "utf8"),
    ) as {
        pull_request?: { number?: unknown; base?: { ref?: unknown } };
    };
    const number = event.pull_request?.number;
    const base = event.pull_request?.base?.ref;
    // In the merge queue there is no pull request: what entered it passed these checks on its pull request.
    if (typeof number !== "number" || typeof base !== "string") return;
    const open = parseOpenPullRequests(
        parseJsonText(
            "gh pr list",
            capture("gh", [
                "pr",
                "list",
                "--repo",
                env.GITHUB_REPOSITORY,
                "--state",
                "open",
                "--limit",
                "500",
                "--json",
                "number,createdAt,body,baseRefName",
            ]),
        ),
    );
    // The limit binds only what was opened after this command reached the default branch. The checkout
    // is the merge of the pull request, whose first parent is the default branch: its history is read
    // from git, so a run makes one call to the API of GitHub, the list above.
    const landed = landedAt(
        capture("git", ["log", "--format=%cI", "HEAD^1", "--", CHECK]),
    );
    const faults = [
        stackFault(number, base, facts.pullRequestFlow),
        wipFault(number, open, facts.pullRequestFlow, landed),
    ].filter((f) => f !== null);
    for (const fault of faults) console.error(`flow:check: ${fault}`);
    if (faults.length > 0) process.exitCode = 1;
});
