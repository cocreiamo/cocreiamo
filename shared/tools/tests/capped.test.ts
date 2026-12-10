import { expect, test } from "vitest";

import { cappedCommand } from "../src/bin/capped.ts";

test("a command runs under a scope with the cap where systemd-run is, and as it is in CI", () => {
    const command = ["npm", "test"];
    expect(cappedCommand(command, {}, false)).toEqual(command);
    expect(cappedCommand(command, { CI: "true" }, true)).toEqual(command);
    expect(cappedCommand(command, { GITHUB_ACTIONS: "true" }, true)).toEqual(
        command,
    );
    const capped = cappedCommand(command, {}, true);
    expect(capped.slice(0, 3)).toEqual(["systemd-run", "--user", "--scope"]);
    expect(capped.join(" ")).toContain("TasksMax=1500");
    expect(capped.join(" ")).toContain("MemoryMax=8G");
    expect(capped.slice(-3)).toEqual(["--", "npm", "test"]);
});
