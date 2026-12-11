// bazel-remote-cache: adds to the user's .bazelrc (the second path) the options of the configuration of
// the root .bazelrc (the first path) this run takes, from the variables the hosting platform sets in every step.
import { appendFileSync, readFileSync } from "node:fs";

import { main, requireEnv } from "../../../core/src/command.ts";
import { bazelrcLines } from "../lib/bazel-remote-cache.ts";

await main(() => {
    const [root, user] = process.argv.slice(2);
    if (!root || !user)
        throw new Error(
            "usage: bazel-remote-cache.ts <root .bazelrc> <path of the user's .bazelrc>",
        );
    appendFileSync(
        user,
        bazelrcLines(
            readFileSync(root, "utf8"),
            requireEnv(["GITHUB_EVENT_NAME", "GITHUB_REF"] as const),
        ),
    );
});
