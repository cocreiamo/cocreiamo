import { describe, expect, test } from "vitest";

import { fakeRunner } from "./fake-runner.ts";

import {
    MAX_CHILDREN,
    commandRunner,
    cleanEnvironment,
    cleanPath,
    realNode,
    resolveProgram,
    run,
    spawn,
    spawnSync,
} from "../src/process.ts";

const LAUNCHER =
    "/x/bin/sysml_export.runfiles/aspect_rules_js+/js/private/node_bin";

describe("the one place a program is started", () => {
    test("the folders of the launcher of rules_js are taken off the PATH", () => {
        expect(cleanPath(`${LAUNCHER}:/usr/bin::/bin`)).toBe("/usr/bin:/bin");
        expect(cleanPath("/usr/bin")).toBe("/usr/bin");
    });

    test("a child gets no variable of the launcher and a clean PATH", () => {
        const env = cleanEnvironment({
            JS_BINARY__NODE_BINARY: "node",
            JS_BINARY__NODE_PATCHES: "p",
            PATH: `${LAUNCHER}:/usr/bin`,
            HOME: "/h",
        });
        expect(env).toEqual({ PATH: "/usr/bin", HOME: "/h" });
    });

    test("node is the Node that runs, any other name is found once on the PATH", () => {
        expect(resolveProgram("node", "/usr/bin")).toBe(realNode());
        expect(resolveProgram(process.execPath, "/usr/bin")).toBe(realNode());
        expect(realNode()).not.toMatch(/node_bin\/node$/);
        expect(resolveProgram("sh", "/usr/bin:/bin")).toMatch(/\/sh$/);
        expect(resolveProgram("no-such-program", "/usr/bin")).toBe(
            "no-such-program",
        );
        expect(resolveProgram("./x", "/usr/bin")).toBe("./x");
    });

    test("a program that runs too long is killed", () => {
        const result = spawnSync(
            process.execPath,
            ["-e", "setTimeout(()=>{}, 60000)"],
            {
                timeout: 300,
                encoding: "utf8",
            },
        );
        expect(result.status, result.stderr + String(result.error)).toBeNull();
        expect(result.signal).toBe("SIGKILL");
    });

    test("run gives the status and what was written", () => {
        const result = run(process.execPath, [
            "-e",
            "console.log('a'); console.error('b')",
        ]);
        expect(result).toMatchObject({
            status: 0,
            stdout: "a\n",
            stderr: "b\n",
        });
    });

    test("one child more than the limit is refused, not queued", async () => {
        const children = Array.from({ length: MAX_CHILDREN }, () =>
            spawn(process.execPath, ["-e", "setTimeout(()=>{}, 60000)"], {
                stdio: "ignore",
            }),
        );
        try {
            expect(() =>
                spawn(process.execPath, ["-e", ""], { stdio: "ignore" }),
            ).toThrow(/children already run at once/);
        } finally {
            for (const child of children) child.kill("SIGKILL");
            await Promise.all(
                children.map(
                    (child) => new Promise((done) => child.once("exit", done)),
                ),
            );
        }
        const again = spawn(process.execPath, ["-e", ""], { stdio: "ignore" });
        await new Promise((done) => again.once("exit", done));
    });
});

describe("the port and its fake", () => {
    test("a fake answers from its table and records the calls", () => {
        const runner = fakeRunner({ "git status": { stdout: "clean\n" } });
        expect(runner.run("git", ["status"]).stdout).toBe("clean\n");
        expect(runner.run("tofu", ["plan"]).status).toBe(127);
        expect(runner.calls).toEqual(["git status", "tofu plan"]);
    });

    test("the adapter runs a real program", () => {
        expect(
            commandRunner.run(process.execPath, ["-e", "console.log(1)"])
                .stdout,
        ).toBe("1\n");
    });

    test("a stream given to the parent reads as empty text, never as null", () => {
        const result = commandRunner.run(process.execPath, ["-e", ""], {
            stdio: "ignore",
        });
        expect(result.status).toBe(0);
        expect(result.stdout).toBe("");
        expect(result.stderr).toBe("");
    });
});
