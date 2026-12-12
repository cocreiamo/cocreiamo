#!/usr/bin/env node
// bazel-credential-helper: the credential helper Bazel runs before it writes the remote cache
// (`get`, the request on standard input, the answer on standard output); it presents the token
// of the job, which the Worker of services/build-cache verifies.
import { main } from "../../../core/src/command.ts";
import { helperAnswerOrNone } from "../lib/bazel-remote-cache.ts";

await main(async () => {
    if (process.argv[2] !== "get")
        throw new Error("usage: bazel-credential-helper.ts get");
    const answer = await helperAnswerOrNone(
        process.env,
        async (url, bearer) => {
            const response = await fetch(url, {
                headers: { Authorization: `Bearer ${bearer}` },
            });
            if (!response.ok)
                throw new Error(
                    `the token service of the hosting platform answered ${String(response.status)}`,
                );
            return response.json();
        },
        (message) => console.error(message),
    );
    process.stdout.write(JSON.stringify(answer));
});
