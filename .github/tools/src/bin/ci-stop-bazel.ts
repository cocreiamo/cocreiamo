// `mise run //:ci:stop-bazel`: stops the Bazel server a task left running; a folder without Bazel has none, which is not a failure.
import { commandRunner } from "../../../../shared/core/src/process.ts";

commandRunner.run("bazelisk", ["shutdown"], {
    stdio: ["ignore", "inherit", "ignore"],
});
