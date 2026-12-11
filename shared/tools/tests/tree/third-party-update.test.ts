// The snapshots of third_party/ are refreshed from their forks: the list of forks and every METADATA.toml
// agree, and a refresh replaces the snapshot and rewrites the commits, the distance and the date.
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { expect } from "vitest";

import { facts } from "../../../core/src/index.ts";
import type { RunResult, RunsACommand } from "../../../core/src/process.ts";
import { verifies } from "../../../core/src/testing.ts";
import {
    forkOf,
    metadataFaults,
    readMetadata,
    refresh,
    workflowFaults,
    rewriteMetadata,
    type Snapshots,
} from "../../src/lib/third-party-update.ts";
import { scratch } from "../helpers/scratch-repo.ts";
import { MONOREPO } from "../helpers/tree-roots.ts";

const ORGANIZATION = "cocreiamo";
const UPSTREAM = "https://github.com/up/alpha";
const SNAPSHOTS: Snapshots = {
    alpha: { ref: "main", refresh: true },
    beta: { ref: "develop", refresh: true },
    gone: { ref: "main", refresh: false },
};
const meta = (name: string, ref: string) => ({
    fork: forkOf(ORGANIZATION, name),
    fork_ref: ref,
});
const AGREE = new Map([
    ["alpha", meta("alpha", "main")],
    ["beta", meta("beta", "develop")],
    ["gone", { fork: "https://github.com/cocreiamo/deleted", fork_ref: "x" }],
]);

const METADATA = `# What this snapshot is.

upstream = "https://github.com/up/alpha"
upstream_ref = "main"
upstream_commit = "old-upstream"  # the upstream commit the snapshot is based on
fork = "https://github.com/cocreiamo/alpha"
fork_ref = "main"
fork_commit = "old-fork"
license = "MIT"  # SPDX
ahead_by = 0  # commits of ours
behind_by = 19  # upstream commits
imported = "2026-12-04"
`;

/** A runner that answers Copybara (it writes a file into --folder-dir), git and gh from a table. */
function runner(): RunsACommand & { calls: string[] } {
    const calls: string[] = [];
    return {
        calls,
        run(program, args = []): RunResult {
            calls.push([program, ...args].join(" "));
            if (program === "java") {
                const out = args[args.indexOf("--folder-dir") + 1] ?? "";
                writeFileSync(join(out, "new.txt"), "fresh");
                return { status: 0, stdout: "", stderr: "" };
            }
            if (program === "git")
                return {
                    status: 0,
                    stdout: `${args.some((a) => a === UPSTREAM) ? "up-commit" : "fork-commit"}\trefs/heads/main\n`,
                    stderr: "",
                };
            if (program === "gh")
                return { status: 0, stdout: "[2,5]", stderr: "" };
            return { status: 127, stdout: "", stderr: "not found" };
        },
    };
}

verifies(
    "thirdPartySnapshotsAreRefreshedFromUpstream",
    () => {
        expect(metadataFaults(SNAPSHOTS, ORGANIZATION, AGREE)).toEqual([]);
        expect(
            metadataFaults(
                facts.thirdParty,
                facts.thirdPartyOrganization,
                readMetadata(MONOREPO),
            ),
            "every snapshot of the repository agrees with the list of forks",
        ).toEqual([]);

        const sky = readFileSync(join(MONOREPO, "copy.bara.sky"), "utf8");
        expect(
            workflowFaults(facts.thirdParty, sky),
            "copy.bara.sky has one workflow per refreshed fork",
        ).toEqual([]);

        const root = scratch();
        const target = join(root, "third_party", "alpha");
        mkdirSync(target, { recursive: true });
        writeFileSync(join(target, "METADATA.toml"), METADATA);
        writeFileSync(join(target, "old.txt"), "stale");
        const calls = runner();
        refresh(
            {
                runner: calls,
                root,
                snapshots: SNAPSHOTS,
                today: "2026-12-10",
                jar: "copybara.jar",
            },
            "alpha",
        );
        expect(readFileSync(join(target, "new.txt"), "utf8")).toBe("fresh");
        expect(() => readFileSync(join(target, "old.txt"))).toThrow();
        const written = readFileSync(join(target, "METADATA.toml"), "utf8");
        expect(written).toContain(
            'upstream_commit = "up-commit"  # the upstream',
        );
        expect(written).toContain('fork_commit = "fork-commit"');
        expect(written).toContain("ahead_by = 2  # commits of ours");
        expect(written).toContain("behind_by = 5  # upstream commits");
        expect(written).toContain('imported = "2026-12-10"');
        expect(written).toContain('license = "MIT"  # SPDX');
        expect(calls.calls[0]).toContain(
            `migrate ${root}/copy.bara.sky third-party-alpha --force`,
        );
    },
    () => {
        const faults = (metadata: ReadonlyMap<string, unknown>) =>
            metadataFaults(
                SNAPSHOTS,
                ORGANIZATION,
                metadata as ReadonlyMap<string, never>,
            );
        expect(
            faults(new Map([...AGREE, ["alpha", meta("old-name", "main")]])),
            "a fork under another name",
        ).toHaveLength(1);
        expect(
            faults(new Map([...AGREE, ["beta", meta("beta", "main")]])),
            "a fork at another ref",
        ).toHaveLength(1);
        expect(
            faults(new Map([...AGREE, ["alpha", undefined]])),
            "a folder with no METADATA.toml",
        ).toEqual(["third_party/alpha has no METADATA.toml"]);
        expect(
            faults(new Map([...AGREE, ["delta", meta("delta", "main")]])),
            "a folder the list does not name",
        ).toEqual([
            "third_party/delta has no entry in shared/facts/third-party.cue",
        ]);
        const missing = new Map(AGREE);
        missing.delete("beta");
        expect(faults(missing), "an entry with no folder").toHaveLength(1);
        const sky = `\nthird_party("alpha", "u", "main")\nthird_party("gone", "u", "main")\n`;
        expect(workflowFaults(SNAPSHOTS, sky)).toEqual([
            "copy.bara.sky has no workflow for beta",
            "copy.bara.sky has a workflow for gone, which is not refreshed",
        ]);
        expect(() =>
            rewriteMetadata("upstream_commit = 1\n", {
                upstreamCommit: "a",
                forkCommit: "b",
                ahead: 0,
                behind: 0,
                today: "2026-12-10",
            }),
        ).toThrow("fork_commit");
        const context = {
            runner: runner(),
            root: scratch(),
            snapshots: SNAPSHOTS,
            today: "2026-12-10",
            jar: "x",
        };
        expect(() => refresh(context, "gone")).toThrow("no longer exists");
        expect(() => refresh(context, "unknown")).toThrow("no snapshot named");
    },
);
