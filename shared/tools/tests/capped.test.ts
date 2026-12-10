import { expect, test } from "vitest";

import { cappedCommand, withLocalConfig } from "../src/bin/capped.ts";

test("a command runs under a scope with the cap where systemd-run is, and as it is in CI", () => {
    const command = ["npm", "test"];
    expect(cappedCommand(command, {}, false)).toEqual(command);
    expect(cappedCommand(command, { CI: "true" }, true)).toEqual(command);
    expect(cappedCommand(command, { GITHUB_ACTIONS: "true" }, true)).toEqual(
        command,
    );
    const capped = cappedCommand(command, {}, true);
    expect(capped.slice(0, 3)).toEqual(["systemd-run", "--user", "--scope"]);
    expect(capped.join(" ")).toContain("TasksMax=2500");
    expect(capped.join(" ")).toContain("MemoryMax=8G");
    expect(capped.slice(-3)).toEqual(["--", "npm", "test"]);
});

test("a local Bazel build or test takes the local configuration, CI and other commands never", () => {
    const bazelTest = ["bazelisk", "test", "//..."];
    expect(withLocalConfig(bazelTest, {})).toEqual([
        "bazelisk",
        "test",
        "--config=local",
        "//...",
    ]);
    expect(
        withLocalConfig(["bazel", "--output_base=/x", "build", "//a"], {}),
    ).toEqual(["bazel", "--output_base=/x", "build", "--config=local", "//a"]);
    expect(withLocalConfig(bazelTest, { CI: "true" })).toEqual(bazelTest);
    expect(withLocalConfig(["bazelisk", "query", "//..."], {})).toEqual([
        "bazelisk",
        "query",
        "//...",
    ]);
    expect(withLocalConfig(["npm", "test"], {})).toEqual(["npm", "test"]);
});
