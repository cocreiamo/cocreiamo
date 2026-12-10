// tofu-test: tests one OpenTofu unit against simulated providers: no backend, no state, no credential
// (shared/bazel/tofu.bzl). Imports only Node, as it runs in a Bazel sandbox.
import { commandRunner } from "../../../core/src/process.ts";
import { realpathSync } from "node:fs";
import { join } from "node:path";

const [tofuArgument, unitArgument] = process.argv.slice(2);
if (tofuArgument === undefined || unitArgument === undefined) {
    throw new Error("usage: tofu-test.ts <tofu> <unit>");
}
const tofu = realpathSync(tofuArgument);
const unit = join(process.env["TEST_SRCDIR"] ?? "", "_main", unitArgument);
const env = {
    ...process.env,
    TF_DATA_DIR: join(process.env["TEST_TMPDIR"] ?? "", "tofu"),
    HOME: process.env["TEST_TMPDIR"] ?? "",
};
const init = commandRunner.run(
    tofu,
    [
        `-chdir=${unit}`,
        "init",
        "-backend=false",
        "-input=false",
        "-lockfile=readonly",
    ],
    { env, stdio: ["ignore", "ignore", "inherit"] },
);
if (init.status === 0) {
    process.exitCode =
        commandRunner.run(tofu, [`-chdir=${unit}`, "test"], {
            env,
            stdio: "inherit",
        }).status ?? 1;
} else {
    process.exitCode = init.status ?? 1;
}
