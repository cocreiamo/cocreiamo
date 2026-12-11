// bazel-remote-cache: adds to the user's .bazelrc (the path given) the configuration of the remote
// cache this run takes, from the variables the hosting platform sets in every step.
import { appendFileSync } from "node:fs";

import { main, requireEnv } from "../../../core/src/command.ts";
import { bazelrcLine } from "../lib/bazel-remote-cache.ts";

await main(() => {
    const [path] = process.argv.slice(2);
    if (!path)
        throw new Error(
            "usage: bazel-remote-cache.ts <path of the user's .bazelrc>",
        );
    appendFileSync(
        path,
        bazelrcLine(requireEnv(["GITHUB_EVENT_NAME", "GITHUB_REF"] as const)),
    );
});
