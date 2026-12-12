// The lifecycle of worktrees and branches and the disk budget: each decision is a function of facts,
// with a case that must refuse next to the case that must act.
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { expect } from "vitest";

import { commandRunner } from "../../../core/src/process.ts";
import { verifies } from "../../../core/src/testing.ts";
import {
    readSettings,
    SETTINGS,
    sparseDrift,
    sparsePathsFor,
    topLevelDirectories,
} from "../../src/lib/setup-tool.ts";
import {
    addWorktree,
    cacheFaults,
    LIMITS,
    orphanedBases,
    overBudget,
    parseWorktrees,
    sparseDirectories,
    verdict,
    writtenExcluded,
} from "../../src/lib/worktrees.ts";
import { git, scratch, scratchRepo, write } from "../helpers/scratch-repo.ts";
import { MONOREPO } from "../helpers/tree-roots.ts";

const BASE = { onRemote: true, clean: true, ageDays: 1 };
const gone = () => false;

verifies(
    "aWorktreeOfAMergedOrClosedBranchIsRemoved",
    () => {
        expect(verdict({ ...BASE, upstreamGone: true })[0]).toBe("remove");
        expect(verdict({ ...BASE, prState: "MERGED" })[0]).toBe("remove");
        expect(verdict({ ...BASE, prState: "CLOSED" })[0]).toBe("remove");
    },
    () => {
        expect(verdict({ ...BASE, prState: "OPEN" })[0]).toBe("keep");
        expect(verdict({ ...BASE })[0]).toBe("keep");
        expect(verdict({ ...BASE, prState: "MERGED", current: true })[0]).toBe(
            "keep",
        );
    },
);

verifies(
    "aWorktreeIsRemovedOnlyWhenCleanAndOnTheRemote",
    () => {
        expect(verdict({ ...BASE, prState: "MERGED" })).toEqual([
            "remove",
            "finished",
        ]);
    },
    () => {
        expect(verdict({ ...BASE, prState: "MERGED", clean: false })[0]).toBe(
            "keep",
        );
        expect(
            verdict({ ...BASE, prState: "MERGED", onRemote: false })[0],
        ).toBe("keep");
        expect(
            verdict({ ...BASE, prState: "MERGED", locked: "by hand" })[0],
        ).toBe("keep");
    },
);

verifies(
    "aLocalBranchLivesAtMostSevenDaysWithoutAPullRequest",
    () => {
        expect(LIMITS.maxDaysLocalBranchWithoutPullRequest).toBe(7);
        expect(verdict({ ...BASE, ageDays: 8 })[0]).toBe("remove");
    },
    () => {
        expect(verdict({ ...BASE, ageDays: 7 })[0]).toBe("keep");
        expect(verdict({ ...BASE, ageDays: 8, onRemote: false })[0]).toBe(
            "stale",
        );
        expect(verdict({ ...BASE, ageDays: 30, prState: "OPEN" })[0]).toBe(
            "keep",
        );
    },
);

verifies(
    "aPushedAgentWorktreeIsRemovedWhenItsPullRequestIsClosed",
    () => {
        const locked = "claude agent agent-1 (pid 4242)";
        expect(
            verdict({ ...BASE, prState: "MERGED", locked, alive: gone })[0],
        ).toBe("remove");
    },
    () => {
        const locked = "claude agent agent-1 (pid 4242)";
        expect(
            verdict({
                ...BASE,
                prState: "MERGED",
                locked,
                alive: () => true,
            })[0],
            "the process still runs",
        ).toBe("keep");
        expect(
            verdict({
                ...BASE,
                prState: "MERGED",
                locked: "reason of a person",
                alive: gone,
            })[0],
            "a lock of anything else",
        ).toBe("keep");
    },
);

verifies(
    "theOutputBaseOfARemovedWorktreeIsRemoved",
    () => {
        const bases = new Map<string, readonly [string, number | undefined]>([
            ["/b/1", ["/w/gone", undefined]],
        ]);
        expect(orphanedBases(bases, () => false, gone)).toEqual(["/b/1"]);
    },
    () => {
        const bases = new Map<string, readonly [string, number | undefined]>([
            ["/b/1", ["/w/gone", 7]],
            ["/b/2", ["/w/here", undefined]],
        ]);
        expect(
            orphanedBases(
                bases,
                (p) => p === "/w/here",
                () => true,
            ),
            "a running server, and a workspace that exists",
        ).toEqual([]);
    },
);

verifies(
    "worktreesAndCachesStayUnderTheDiskBudget",
    () => {
        expect(LIMITS.maxGigabytesOfWorktreesAndCaches).toBe(60);
        expect(overBudget({ a: 50 * 1024 ** 3 }, 60)).toEqual([]);
    },
    () => {
        expect(
            overBudget({ a: 50 * 1024 ** 3, b: 11 * 1024 ** 3 }, 60),
        ).toHaveLength(1);
    },
);

verifies(
    "aWorktreeChecksOutNoThirdPartyUnlessAsked",
    () => {
        expect(sparseDirectories(["www", "third_party", "shared"])).toEqual([
            "shared",
            "www",
        ]);
        expect(
            parseWorktrees(
                "worktree /m\nbranch refs/heads/main\n\nworktree /w\nbranch refs/heads/x\nlocked why\n",
            ),
        ).toEqual([
            { path: "/m", branch: "main", locked: undefined },
            { path: "/w", branch: "x", locked: "why" },
        ]);
    },
    () => {
        expect(sparseDirectories(["third_party"])).toEqual([]);
        expect(sparseDirectories(["a", "b"], ["a"])).toEqual(["b"]);
    },
);

verifies(
    "buildsShareOneBoundedCacheInTheHomeDirectory",
    () => {
        expect(
            cacheFaults(readFileSync(join(MONOREPO, ".bazelrc"), "utf8")),
        ).toEqual([]);
    },
    () => {
        expect(cacheFaults("")).toHaveLength(4);
        expect(
            cacheFaults(
                "build --disk_cache=~/.cache/b\ncommon --repository_cache=~/.cache/r\nbuild --experimental_disk_cache_gc_max_size=10G\nbuild --experimental_disk_cache_gc_max_age=14d\nbuild --disk_cache=/home/someone/x",
            ),
        ).toEqual(["a cache path names a user"]);
    },
);

/** A repository with two folders, one excluded, and a worktree path beside it. */
function repositoryWithThirdParty(): string {
    const root = scratchRepo();
    write(root, "shared/a.txt");
    write(root, "third_party/fork/b.txt");
    write(root, "README.md");
    git(root, "add", ".");
    git(root, "commit", "-q", "-m", "chore: start");
    return root;
}

verifies(
    "aNewWorktreeNeverWritesThirdParty",
    () => {
        const root = repositoryWithThirdParty();
        const where = join(scratch(), "lane");
        addWorktree(commandRunner, root, where, "lane", "main");
        expect(writtenExcluded(where)).toEqual([]);
        expect(existsSync(join(where, "shared", "a.txt"))).toBe(true);
        expect(existsSync(join(where, "README.md"))).toBe(true);
        const settings = readSettings(join(MONOREPO, SETTINGS));
        expect(
            sparseDrift(
                settings,
                sparsePathsFor(topLevelDirectories(MONOREPO)),
            ),
        ).toEqual([]);
    },
    () => {
        const root = repositoryWithThirdParty();
        const where = join(scratch(), "plain");
        git(root, "worktree", "add", "-q", "-b", "plain", where, "main");
        expect(writtenExcluded(where), "git worktree add alone").toEqual([
            "third_party",
        ]);
        expect(
            sparseDrift(
                { worktree: { sparsePaths: ["shared"] } },
                sparsePathsFor(["shared", "third_party", "www"]),
            ),
            "a top-level folder missing from the settings",
        ).toHaveLength(1);
        expect(sparsePathsFor(["shared", "www"]), "no fork, no list").toBe(
            undefined,
        );
    },
);
