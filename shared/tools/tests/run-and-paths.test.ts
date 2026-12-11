// What the commands share to run a program: its exit status, whether it succeeds, where it is on the path,
// and a secret handed on a file descriptor; and the critical path of a run, from the times of its jobs.
import { chmodSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { delimiter, join } from "node:path";
import { describe, expect, test } from "vitest";

import {
    criticalPathSeconds,
    median,
    pathFaults,
} from "../src/lib/critical-path.ts";
import {
    findOnPath,
    statusOf,
    statusWithSecretOnFd3,
    succeeds,
} from "../src/lib/run.ts";

const NODE = process.execPath;

describe("the status of a program", () => {
    test("the exit status of the program is returned", () => {
        expect(statusOf(NODE, ["-e", "process.exit(3)"], { quiet: true })).toBe(
            3,
        );
        expect(statusOf(NODE, ["-e", ""], { quiet: true })).toBe(0);
    });

    test("the environment and the folder given are those the program sees", () => {
        const cwd = mkdtempSync(join(tmpdir(), "run-"));
        const code =
            "process.exit(process.env.A_FACT === 'yes' && process.cwd() === require('fs').realpathSync(process.argv[1]) ? 0 : 9)";
        expect(
            statusOf(NODE, ["-e", code, cwd], {
                quiet: true,
                cwd,
                env: { A_FACT: "yes" },
            }),
        ).toBe(0);
        expect(statusOf(NODE, ["-e", code, cwd], { quiet: true, cwd })).toBe(9);
    });

    test("a program that cannot start is an error and not a status", () => {
        expect(() => statusOf("/no/such/program", [], { quiet: true })).toThrow(
            "/no/such/program could not start",
        );
    });

    test("succeeds is true only for an exit of zero and false for a program that cannot start", () => {
        expect(succeeds(NODE, ["-e", ""])).toBe(true);
        expect(succeeds(NODE, ["-e", "process.exit(1)"])).toBe(false);
        expect(succeeds("/no/such/program", [])).toBe(false);
    });
});

describe("the path", () => {
    test("the first executable file of that name on the path is found", () => {
        const first = mkdtempSync(join(tmpdir(), "path-"));
        const second = mkdtempSync(join(tmpdir(), "path-"));
        for (const folder of [first, second]) {
            writeFileSync(join(folder, "tool"), "#!/bin/sh\n");
            chmodSync(join(folder, "tool"), 0o755);
        }
        writeFileSync(join(first, "plain"), "x");
        chmodSync(join(first, "plain"), 0o644);
        const path = ["", "/no/such/folder", first, second].join(delimiter);
        expect(findOnPath("tool", path)).toBe(join(first, "tool"));
        expect(findOnPath("plain", path)).toBeUndefined();
        expect(findOnPath("missing", path)).toBeUndefined();
        expect(findOnPath("tool", "")).toBeUndefined();
    });
});

describe("a secret on a file descriptor", () => {
    test("the program reads the secret on descriptor 3 and its status is returned", async () => {
        const code =
            "const t=require('fs').readFileSync(3,'utf8'); process.exit(t === 's3cret\\n' ? 0 : 7)";
        expect(await statusWithSecretOnFd3(NODE, ["-e", code], "s3cret")).toBe(
            0,
        );
        expect(await statusWithSecretOnFd3(NODE, ["-e", code], "other")).toBe(
            7,
        );
    });

    test("the environment given reaches the program", async () => {
        const code = "process.exit(process.env.A_FACT === 'yes' ? 0 : 5)";
        expect(
            await statusWithSecretOnFd3(NODE, ["-e", code], "x", {
                env: { A_FACT: "yes" },
            }),
        ).toBe(0);
    });

    test("a program that cannot start rejects with its name", async () => {
        await expect(
            statusWithSecretOnFd3("/no/such/program", [], "x"),
        ).rejects.toThrow("/no/such/program could not start");
    });

    test("a program that closes the descriptor before reading it all does not break the call", async () => {
        const big = "x".repeat(2_000_000);
        const status = await statusWithSecretOnFd3(
            NODE,
            ["-e", "require('fs').closeSync(3)"],
            big,
        );
        expect(status).toBe(0);
    });
});

describe("the critical path", () => {
    const run = (...ends: (string | null | undefined)[]) => ({
        startedAt: "2026-12-10T10:00:00Z",
        jobs: ends.map((completedAt) => ({ completedAt })),
    });

    test("the path ends with the last job that completed", () => {
        expect(
            criticalPathSeconds(
                run("2026-12-10T10:01:00Z", "2026-12-10T10:04:00Z", null),
            ),
        ).toBe(240);
    });

    test("a run with no completed job has no path", () => {
        expect(criticalPathSeconds(run(null, undefined))).toBeUndefined();
        expect(criticalPathSeconds(run())).toBeUndefined();
    });

    test("the median of an odd and of an even number of values", () => {
        expect(median([5, 1, 3])).toBe(3);
        expect(median([4, 1, 3, 2])).toBe(2.5);
    });

    test("no run to measure is a fault, and a median above the budget names its size", () => {
        expect(pathFaults([run(null)], 300)).toEqual([
            "no completed run to measure",
        ]);
        expect(pathFaults([], 300)).toEqual(["no completed run to measure"]);
        const slow = run("2026-12-10T10:10:00Z");
        const [fault] = pathFaults(
            [slow, slow, run("2026-12-10T10:01:00Z")],
            300,
        );
        expect(fault).toContain("median critical path of 3 runs is 600 s");
        expect(fault).toContain("above the budget of 300 s");
    });

    test("a median at or under the budget is no fault", () => {
        expect(pathFaults([run("2026-12-10T10:05:00Z")], 300)).toEqual([]);
    });
});
