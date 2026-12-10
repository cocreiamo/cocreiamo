// `mise run //:ci:stop-bazel`: stops the Bazel server a task left running; a folder without Bazel has none, which is not a failure.
import { spawnSync } from "node:child_process";

spawnSync("bazelisk", ["shutdown"], { stdio: ["ignore", "inherit", "ignore"] });
