// The readers of compliance (src/lib/compliance.ts): the tree, the facts, the test titles, the
// requirements, the inventory configured by hand and, in the weekly run only, the platform.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";

import {
    capture,
    facts,
    parseYamlText,
    testTitles,
} from "../../../core/src/index.ts";
import { requirementsOf } from "../../../core/src/requirements.ts";
import { spawnSync } from "../../../core/src/process.ts";
import {
    type Assessed,
    assess,
    certificateDaysLeft,
    expiryHosts,
    lapsing,
    type Model,
    type Observed,
    observe,
    questions,
    type Readings,
    readModel,
    type Snapshot,
    snapshot,
    SNAPSHOT_PATH,
} from "./compliance.ts";

const BY_HAND = "infrastructure/configured-by-hand.yaml";

export function trackedFiles(root: string): string[] {
    return capture("git", ["-C", root, "ls-files", "-z"])
        .split("\0")
        .filter((f) => f !== "" && !f.startsWith("third_party/"));
}

/** The `what` of every entry configured by hand. */
export function byHandEntries(root: string): Set<string> {
    const file = join(root, BY_HAND);
    if (!existsSync(file)) return new Set();
    const parsed = parseYamlText(file, readFileSync(file, "utf8"));
    const out = new Set<string>();
    if (parsed === null || typeof parsed !== "object") return out;
    for (const list of Object.values(parsed as Record<string, unknown>))
        if (Array.isArray(list))
            for (const entry of list as unknown[])
                if (
                    entry !== null &&
                    typeof entry === "object" &&
                    typeof (entry as Record<string, unknown>)["what"] ===
                        "string"
                )
                    out.add((entry as Record<string, string>)["what"] ?? "");
    return out;
}

export interface Run {
    readonly model: Model;
    readonly observed: Observed;
    readonly readings: Readings;
    readonly assessed: Assessed[];
    /** The items as the client sites see them, apart from the organization's. */
    readonly clientSites: Assessed[];
}

/** The assessment of the tree at `root` on `today`; without `online`, nothing outside the tree is read and the evidence that needs it is unmet. */
export async function assessTree(
    root: string,
    today: string,
    online: {
        readonly scorecard: Readonly<Record<string, number>> | null;
    } | null,
): Promise<Run> {
    const model = readModel(root);
    const observed = observe(model, facts, {
        files: trackedFiles(root),
        read: (path) => readFileSync(join(root, path), "utf8"),
    });
    let runs: Record<string, string> | null = null;
    let certificates: Record<string, number> | null = null;
    if (online !== null) {
        runs = lastSuccessfulRuns(root);
        certificates = {};
        for (const host of expiryHosts(model)) {
            const left = await certificateDaysLeft(host, Date.parse(today));
            if (left !== null) certificates[host] = left;
        }
    }
    const readings: Readings = {
        today,
        titles: testTitles(root),
        requirements: new Set(requirementsOf(root).map((r) => r.name)),
        verifications: verificationsOf(root, trackedFiles(root)),
        byHand: byHandEntries(root),
        runs,
        certificates,
        scorecard: online?.scorecard ?? null,
    };
    return {
        model,
        observed,
        readings,
        assessed: assess(model, observed, readings),
        clientSites: assess(
            model,
            observed,
            readings,
            "client-sites",
        ).filter((a) => a.applicability !== "not-applicable"),
    };
}

/** The verifications each requirement is verified by, from the models: `verification def <name> { ... verify <requirement>; }`. */
export function verificationsOf(
    root: string,
    files: readonly string[],
): Record<string, string[]> {
    const out: Record<string, string[]> = {};
    for (const file of files.filter((f) => f.endsWith(".sysml")))
        for (const m of readFileSync(join(root, file), "utf8").matchAll(
            /verification\s+def\s+(\w+)\s*\{[^}]*?verify\s+(?:\w+::)*(\w+)\s*;/g,
        )) {
            const [, verification, requirement] = m;
            if (verification !== undefined && requirement !== undefined)
                (out[requirement] ??= []).push(verification);
        }
    return out;
}

/** The day of the last successful run of each workflow file on main, from `gh`. */
function lastSuccessfulRuns(root: string): Record<string, string> {
    const done = spawnSync(
        "gh",
        [
            "run",
            "list",
            "--branch",
            "main",
            "--status",
            "success",
            "--limit",
            "500",
            "--json",
            "workflowName,path,createdAt",
        ],
        { cwd: root, encoding: "utf8" },
    );
    const out: Record<string, string> = {};
    if (done.status !== 0) return out;
    for (const r of JSON.parse(done.stdout) as {
        path?: string;
        createdAt?: string;
    }[]) {
        const file = (r.path ?? "").split("/").at(-1)?.split("@")[0] ?? "";
        const day = (r.createdAt ?? "").slice(0, 10);
        if (file !== "" && day > (out[file] ?? "")) out[file] = day;
    }
    return out;
}

/** The snapshot of `ref` (the base of a pull request), or null when it has none. */
export function snapshotAt(root: string, ref: string): Snapshot | null {
    const done = spawnSync(
        "git",
        ["-C", root, "show", `${ref}:${SNAPSHOT_PATH}`],
        {
            encoding: "utf8",
            maxBuffer: 64 * 1024 * 1024,
        },
    );
    return done.status === 0 ? (JSON.parse(done.stdout) as Snapshot) : null;
}

export function committedSnapshot(root: string): Snapshot | null {
    const file = join(root, SNAPSHOT_PATH);
    return existsSync(file)
        ? (JSON.parse(readFileSync(file, "utf8")) as Snapshot)
        : null;
}

export function snapshotText(done: Run): string {
    return `${JSON.stringify(snapshot(done.model, done.assessed, done.clientSites), null, 2)}\n`;
}

export function writeText(root: string, path: string, text: string): void {
    mkdirSync(dirname(join(root, path)), { recursive: true });
    writeFileSync(join(root, path), text);
}

export const APPLICABLE_PATH = "shared/readiness/applicable.json";

/** The ids of the items that apply (or are assumed to), as the last weekly report left them; empty before the first. */
export function previousApplicable(root: string): Set<string> | null {
    const file = join(root, APPLICABLE_PATH);
    return existsSync(file)
        ? new Set(JSON.parse(readFileSync(file, "utf8")) as string[])
        : null;
}

const list = (lines: readonly string[]): string =>
    lines.length === 0
        ? "- none\n"
        : `${lines.map((l) => `- ${l}`).join("\n")}\n`;

/** The section of the weekly record: what now applies and what to do, what lapses soon, and the facts still asked of the founder. */
export function weeklySection(
    done: Run,
    before: ReadonlySet<string> | null,
): { readonly markdown: string; readonly applicable: string[] } {
    const applicable = done.assessed
        .filter((a) => a.applicability !== "not-applicable")
        .map((a) => `${a.framework} ${a.id}`)
        .toSorted();
    const now =
        before === null
            ? []
            : done.assessed.filter(
                  (a) =>
                      a.applicability !== "not-applicable" &&
                      !before.has(`${a.framework} ${a.id}`) &&
                      a.status !== "met" &&
                      a.status !== "excepted",
              );
    const markdown =
        "## Compliance\n\n" +
        "Computed from the facts (shared/skills/keeping-compliance/SKILL.md).\n\n" +
        "### This now applies\n\n" +
        list(
            now.map(
                (a) =>
                    `${a.framework} ${a.id}, ${a.title}: do ${a.todo === "" ? a.why : a.todo}`,
            ),
        ) +
        "\n### Lapses within 30 days\n\n" +
        list(lapsing(done.model, done.readings.today)) +
        "\n### Facts asked of the founder\n\n" +
        list(questions(done.model)) +
        "\n";
    return { markdown, applicable };
}
