// The commands of the worktree lifecycle that gather facts and act, through the one port: a scripted
// runner answers each git, gh, du and bazelisk call, and the files are those of a temporary folder.
import { mkdirSync, mkdtempSync, writeFileSync, existsSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { afterEach, beforeEach, describe, expect, test } from "vitest";

import type { RunResult, RunsACommand } from "../../core/src/process.ts";
import {
    defaultCaches,
    diskSizes,
    includeThirdParty,
    pidAlive,
    pullRequests,
    readBases,
    removeOrphans,
    sizeOf,
    sparse,
    tidy,
    unlockable,
} from "../src/lib/worktrees.ts";

type Answer = Partial<RunResult>;
type Handler = (program: string, args: readonly string[]) => Answer | undefined;

/** A runner that records every call and answers with the first handler that knows it; an unknown call succeeds with no output. */
function scripted(...handlers: Handler[]) {
    const calls: string[] = [];
    const runner: RunsACommand = {
        run(program, args = []) {
            calls.push([program, ...args].join(" "));
            for (const handler of handlers) {
                const answer = handler(program, args);
                if (answer !== undefined)
                    return { status: 0, stdout: "", stderr: "", ...answer };
            }
            return { status: 0, stdout: "", stderr: "" };
        },
    };
    return { runner, calls };
}

const has = (args: readonly string[], ...words: string[]) =>
    words.every((w) => args.includes(w));

describe("sparse checkout", () => {
    const linked: Handler = (_p, args) => {
        if (has(args, "--absolute-git-dir")) return { stdout: "/r/.git/wt\n" };
        if (has(args, "--git-common-dir")) return { stdout: "/r/.git\n" };
        if (has(args, "ls-tree"))
            return { stdout: "shared\nthird_party\nanima\n\n" };
        return undefined;
    };

    test("the main checkout is left whole", () => {
        const { runner, calls } = scripted((_p, args) =>
            has(args, "rev-parse") ? { stdout: "/r/.git\n" } : undefined,
        );
        expect(sparse(runner, "/r")).toBe("the main checkout is left whole");
        expect(calls.some((c) => c.includes("sparse-checkout"))).toBe(false);
    });

    test("a worktree already decided or already sparse is not touched again", () => {
        const decided = scripted(linked, (_p, args) =>
            has(args, "cocreiamo.sparse") ? { stdout: "applied\n" } : undefined,
        );
        expect(sparse(decided.runner, "/r/wt")).toBe(
            "already decided for this worktree",
        );
        const done = scripted(linked, (_p, args) =>
            has(args, "core.sparseCheckout") ? { stdout: "true\n" } : undefined,
        );
        expect(sparse(done.runner, "/r/wt")).toBe("already sparse");
    });

    test("a linked worktree is checked out without the excluded folders and marked", () => {
        const { runner, calls } = scripted(linked);
        expect(sparse(runner, "/r/wt")).toBe(
            "sparse checkout of 2 folders, without third_party",
        );
        expect(calls).toContain(
            "git -C /r/wt sparse-checkout set anima shared",
        );
        expect(calls).toContain(
            "git -C /r/wt config --worktree cocreiamo.sparse applied",
        );
    });

    test("a failing sparse-checkout is an error with its message", () => {
        const { runner } = scripted(linked, (_p, args) =>
            has(args, "sparse-checkout")
                ? { status: 1, stderr: "no cone\n" }
                : undefined,
        );
        expect(() => sparse(runner, "/r/wt")).toThrow("no cone");
    });

    test("a failing git call names the command", () => {
        const { runner } = scripted(() => ({ status: 128, stderr: "fatal\n" }));
        expect(() => sparse(runner, "/r/wt")).toThrow(
            "git rev-parse --absolute-git-dir: fatal",
        );
    });

    test("third_party folders are added by name and a name that is a path is refused", () => {
        const { runner, calls } = scripted();
        includeThirdParty(runner, "/r/wt", ["postgres", "a.b-c_d"]);
        expect(calls).toEqual([
            "git -C /r/wt sparse-checkout add third_party/postgres third_party/a.b-c_d",
        ]);
        expect(() => includeThirdParty(runner, "/r/wt", ["../x"])).toThrow(
            "not the name of a folder of third_party/: ../x",
        );
        expect(calls).toHaveLength(1);
    });
});

describe("pull requests", () => {
    test("the state kept for a branch prefers open over merged over closed", () => {
        const { runner } = scripted(() => ({
            stdout: JSON.stringify([
                { headRefName: "a", state: "CLOSED" },
                { headRefName: "a", state: "MERGED" },
                { headRefName: "a", state: "OPEN" },
                { headRefName: "b", state: "MERGED" },
                { headRefName: "b", state: "CLOSED" },
                { headRefName: "c", state: "WEIRD" },
                { headRefName: "c", state: "CLOSED" },
            ]),
        }));
        expect([...pullRequests(runner, "/r")]).toEqual([
            ["a", "OPEN"],
            ["b", "MERGED"],
            ["c", "CLOSED"],
        ]);
    });

    test("when gh cannot be asked there is no state, and an empty answer is an empty list", () => {
        expect(
            pullRequests(scripted(() => ({ status: 1 })).runner, "/r").size,
        ).toBe(0);
        expect(pullRequests(scripted().runner, "/r").size).toBe(0);
    });
});

describe("locks and processes", () => {
    test("only the lock of an agent whose process is gone can be lifted", () => {
        const lock = "claude agent a1 (pid 42, session x)";
        expect(unlockable(lock, () => false)).toBe(true);
        expect(unlockable(lock, () => true)).toBe(false);
        expect(unlockable("held by a person", () => false)).toBe(false);
    });

    test("this process is alive and a process that cannot exist is not", () => {
        expect(pidAlive(process.pid)).toBe(true);
        expect(pidAlive(2 ** 22 + 12345)).toBe(false);
    });
});

describe("the Bazel output bases", () => {
    function userRoot(): string {
        const root = mkdtempSync(join(tmpdir(), "bazel-"));
        const workspace = join(root, "workspace-alive");
        mkdirSync(workspace);
        const base = (name: string, marker: string, pid?: string) => {
            mkdirSync(join(root, name, "server"), { recursive: true });
            writeFileSync(join(root, name, "DO_NOT_BUILD_HERE"), marker);
            if (pid !== undefined)
                writeFileSync(
                    join(root, name, "server", "server.pid.txt"),
                    pid,
                );
        };
        base("gone", join(root, "no-such-workspace"), "4195000");
        base("kept", workspace);
        base("running", join(root, "no-such-either"), `${process.pid}\n`);
        mkdirSync(join(root, "not-a-base"));
        return root;
    }

    test("the bases are read with their workspace and the pid of their server", () => {
        const root = userRoot();
        const bases = readBases(root);
        expect(
            [...bases.keys()].map((b) => b.slice(root.length + 1)).toSorted(),
        ).toEqual(["gone", "kept", "running"]);
        expect(bases.get(join(root, "running"))?.[1]).toBe(process.pid);
        expect(bases.get(join(root, "kept"))?.[1]).toBeUndefined();
        expect(readBases(join(root, "missing")).size).toBe(0);
    });

    test("an orphan is listed in a dry run and removed otherwise, never one whose server runs", () => {
        const root = userRoot();
        const line = `remove: Bazel output base ${join(root, "gone")}: its workspace is gone`;
        expect(removeOrphans(true, root)).toEqual([line]);
        expect(existsSync(join(root, "gone"))).toBe(true);
        expect(removeOrphans(false, root)).toEqual([line]);
        expect(existsSync(join(root, "gone"))).toBe(false);
        expect(existsSync(join(root, "running"))).toBe(true);
        expect(existsSync(join(root, "kept"))).toBe(true);
    });
});

describe("the disk", () => {
    test("a size is the kilobytes of du in bytes, and nothing for a missing path", () => {
        const dir = mkdtempSync(join(tmpdir(), "size-"));
        const { runner } = scripted(() => ({ stdout: "12\t/x\n" }));
        expect(sizeOf(runner, dir)).toBe(12 * 1024);
        expect(sizeOf(runner, join(dir, "missing"))).toBe(0);
        expect(sizeOf(scripted(() => ({ stdout: "" })).runner, dir)).toBe(0);
    });

    test("the sizes cover the linked worktrees that exist and every cache", () => {
        const here = mkdtempSync(join(tmpdir(), "disk-"));
        const porcelain = [
            "worktree /main",
            "branch refs/heads/main",
            "",
            `worktree ${here}`,
            "branch refs/heads/x",
            "",
            "worktree /gone/away",
            "",
        ].join("\n");
        const { runner } = scripted(
            (program) =>
                program === "git" ? { stdout: porcelain } : undefined,
            () => ({ stdout: "1\tx\n" }),
        );
        expect(diskSizes(runner, "/main", [here, "/no/cache"])).toEqual({
            [here]: 1024,
            "/no/cache": 0,
        });
    });

    test("the default caches are under the home directory", () => {
        expect(defaultCaches().map((c) => c.split("/").slice(-2))).toEqual([
            [".cache", "bazel"],
            [".cache", "bazel-repo"],
        ]);
    });
});

describe("tidy", () => {
    // `tidy` also removes the orphaned output bases of Bazel: point it at an empty folder, never at the real ones.
    const saved = process.env["BAZEL_USER_ROOT"];
    beforeEach(() => {
        process.env["BAZEL_USER_ROOT"] = mkdtempSync(
            join(tmpdir(), "no-bases-"),
        );
    });
    afterEach(() => {
        if (saved === undefined) delete process.env["BAZEL_USER_ROOT"];
        else process.env["BAZEL_USER_ROOT"] = saved;
    });

    const today = new Date("2026-12-10T00:00:00Z");

    function repository() {
        const finished = mkdtempSync(join(tmpdir(), "finished-"));
        const open = mkdtempSync(join(tmpdir(), "open-"));
        mkdirSync(join(finished, "bazel-out"));
        const porcelain = [
            "worktree /main",
            "branch refs/heads/main",
            "",
            `worktree ${finished}`,
            "branch refs/heads/done",
            "locked claude agent a (pid 2147483000, session s)",
            "",
            `worktree ${open}`,
            "branch refs/heads/busy",
            "",
            "worktree /vanished",
            "branch refs/heads/vanished",
            "",
        ].join("\n");
        const handler: Handler = (program, args) => {
            if (program === "gh")
                return {
                    stdout: JSON.stringify([
                        { headRefName: "done", state: "MERGED" },
                        { headRefName: "busy", state: "OPEN" },
                        { headRefName: "old", state: "CLOSED" },
                    ]),
                };
            if (has(args, "for-each-ref"))
                return {
                    stdout: "main \ndone \nbusy \nold [gone]\nfresh \nstale \nlocal-only \n",
                };
            if (has(args, "worktree", "list")) return { stdout: porcelain };
            if (has(args, "rev-parse")) return { stdout: "abc\n" };
            if (has(args, "log")) {
                const rev = args.at(-1);
                return {
                    stdout: rev === "stale" ? "2026-11-01\n" : "2026-12-09\n",
                };
            }
            if (has(args, "branch", "-r"))
                return {
                    stdout:
                        args.at(-1) === "abc" && !args.includes("x")
                            ? "origin/x\n"
                            : "",
                };
            return undefined;
        };
        return { finished, open, ...scripted(handler) };
    }

    test("a dry run decides and removes nothing", () => {
        const { runner, calls, finished, open } = repository();
        const lines = tidy(runner, "/main", today, true, "/elsewhere");
        expect(lines).toContain(`remove: ${finished} (done): finished`);
        expect(lines).toContain(
            `keep: ${open} (busy): its pull request is open`,
        );
        expect(
            calls.some((c) =>
                /worktree (remove|unlock|prune)|branch -D|clean/.test(c),
            ),
        ).toBe(false);
    });

    test("a finished worktree is cleaned, unlocked, removed and its branch deleted; the rest stays", () => {
        const { runner, calls, finished } = repository();
        const lines = tidy(runner, "/main", today, false, "/elsewhere");
        expect(lines.some((l) => l.startsWith(`remove: ${finished}`))).toBe(
            true,
        );
        const order = [
            `bazelisk clean --expunge`,
            `git -C /main worktree unlock ${finished}`,
            `git -C /main worktree remove ${finished}`,
            `git -C /main branch -D done`,
            `git -C /main worktree prune`,
        ].map((c) => calls.indexOf(c));
        expect(order.every((i) => i >= 0)).toBe(true);
        expect(order.toSorted((a, b) => a - b)).toEqual(order);
        expect(calls).not.toContain("git -C /main branch -D busy");
    });

    test("the worktree the session works in is kept even when finished", () => {
        const { runner, finished } = repository();
        const lines = tidy(runner, "/main", today, true, `${finished}/sub`);
        expect(lines).toContain(
            `keep: ${finished} (done): the session works here`,
        );
    });

    test("a refusal of git to remove a worktree is reported and the branch stays", () => {
        const { finished, ...rest } = repository();
        const refusing: RunsACommand = {
            run(program, args = []) {
                if (has(args, "worktree", "remove"))
                    return { status: 1, stdout: "", stderr: "dirty" };
                return rest.runner.run(program, args);
            },
        };
        const lines = tidy(refusing, "/main", today, false, "/elsewhere");
        expect(lines).toContain(
            `keep: ${finished} (done): git refused to remove it`,
        );
        expect(rest.calls).not.toContain("git -C /main branch -D done");
    });

    test("a branch with no worktree is judged by the same verdict", () => {
        const { runner, calls } = repository();
        const lines = tidy(runner, "/main", today, false, "/elsewhere");
        expect(lines.some((l) => l.startsWith("remove: branch old"))).toBe(
            true,
        );
        expect(calls).toContain("git -C /main branch -D old");
    });
});
