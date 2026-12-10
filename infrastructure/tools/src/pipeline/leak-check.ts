// The search of the public logs of pipeline runs for a value that must never be public (ADR-0008, R19).
//
// What must never be public is every value of the encrypted files this identity can read, except the
// identifiers of a platform that grant nothing and name nobody (ADR-0008). The search is for the
// values themselves; what is printed on a finding is the file and the key, never the value.
import { type Context, refuse } from "./context.ts";

export const WORKFLOWS = ["plan.yml", "apply.yml", "drift.yml"] as const;

/** Identifiers of a platform that grant nothing and name nobody: they may appear in a log. A key not listed here is private. */
export const PUBLIC: readonly RegExp[] = [
    /^bootstrap\/inputs\.enc\.yaml: (organization_id|billing_account|aws_account)/,
    /^organization\/inputs\.enc\.yaml: (organization_id|workspace_customers|owner_contact|ventures_folder)/,
    /^dns\/inputs\.enc\.yaml: account_id/,
    /^source-control\/inputs\.enc\.yaml: apps/,
    /^monitoring\/inputs\.enc\.yaml: channel/,
    /^secrets\/plan\.enc\.yaml: GITHUB_APP_(ID|INSTALLATION_ID)/,
    // The company site publishes from the public monorepo, whose name is in every log of this
    // repository; a client's site never publishes from here.
    /^cells\/mellow-river\/inputs\.enc\.yaml: sites\.mellow-river-www\.repository/,
    // The roadmap publishes from the same public monorepo
    // (architecture/decisions/2026-12-05-the-roadmap-publishes-from-the-monorepo.md).
    /^cells\/mellow-river\/inputs\.enc\.yaml: sites\.mellow-river-roadmap\.repository/,
    // The private monorepo is named in the public code (its Environments and rules), so its name is no secret either.
    /^cells\/swift-lagoon\/inputs\.enc\.yaml: sites\.swift-lagoon-www\.repository/,
];

/** Shorter values are words of the platform (a record type, a status), found in any log by chance. */
export const SHORTEST = 8;

export type Value = readonly [where: string, value: string];

export function* leaves(
    value: unknown,
    path = "",
): Generator<[string, string]> {
    if (Array.isArray(value)) {
        for (const child of value) yield* leaves(child, path);
    } else if (value !== null && typeof value === "object") {
        for (const [key, child] of Object.entries(value)) {
            if (key !== "sops")
                yield* leaves(child, path === "" ? key : `${path}.${key}`);
        }
    } else if (typeof value === "string" || typeof value === "number") {
        yield [path, String(value)];
    }
}

export type Decrypt = (path: string) => { ok: boolean; text: string };

/** Every private value this identity can read, with where it is kept. */
export function privateValues(
    files: readonly string[],
    decrypt: Decrypt,
): Value[] {
    const found: Value[] = [];
    for (const name of files) {
        const result = decrypt(name);
        if (!result.ok) continue; // a file only another identity may read
        for (const [path, value] of leaves(JSON.parse(result.text))) {
            const where = `${name}: ${path}`;
            if (value.length < SHORTEST || PUBLIC.some((p) => p.test(where)))
                continue;
            // A record of several lines is searched line by line.
            for (const line of value.split(/\r?\n/)) {
                if (line.trim().length >= SHORTEST)
                    found.push([where, line.trim()]);
            }
        }
    }
    return found;
}

/** The private values of the tree of the context, read through sops and git. */
export function readPrivateValues(context: Context): Value[] {
    const listed = context.exec("git", ["ls-files", "*.enc.yaml"], {
        cwd: context.root,
    });
    if (listed.status !== 0)
        refuse(listed.status, "git could not list the encrypted files");
    const files = listed.stdout.split(/\s+/).filter((name) => name !== "");
    return privateValues(files, (name) => {
        const result = context.exec(
            "sops",
            ["decrypt", "--output-type", "json", `${context.root}/${name}`],
            { cwd: context.root },
        );
        return { ok: result.status === 0, text: result.stdout };
    });
}

/** Where each private value found in a log is kept; never the value. */
export function findings(log: string, values: readonly Value[]): string[] {
    return [
        ...new Set(
            values
                .filter(([, value]) => log.includes(value))
                .map(([where]) => where),
        ),
    ].toSorted();
}

function lastRuns(context: Context): number[] {
    const current = context.env["GITHUB_RUN_ID"];
    const runs: number[] = [];
    for (const workflow of WORKFLOWS) {
        const listed = context.exec(
            "gh",
            [
                "run",
                "list",
                "--workflow",
                workflow,
                "--status",
                "completed",
                "--limit",
                "3",
                "--json",
                "databaseId",
            ],
            { cwd: context.root },
        );
        if (listed.status !== 0)
            refuse(
                listed.status,
                `the runs of ${workflow} could not be listed`,
            );
        const found = JSON.parse(listed.stdout) as { databaseId: number }[];
        const first = found.find((run) => String(run.databaseId) !== current);
        if (first !== undefined) runs.push(first.databaseId);
    }
    return runs;
}

function runLog(context: Context, run: number): string {
    const shown = context.exec("gh", ["run", "view", String(run), "--log"], {
        cwd: context.root,
    });
    if (shown.status !== 0)
        refuse(shown.status, `the log of run ${String(run)} could not be read`);
    return shown.stdout;
}

/** `mise run pipeline:leak-check [-- <run id>]`: the last run of each pipeline workflow, or that run. */
export function leakCheck(context: Context, argv: readonly string[]): number {
    const named = argv.filter((a) => /^\d+$/.test(a)).map(Number);
    const runs = named.length > 0 ? named : lastRuns(context);
    const values = readPrivateValues(context);
    if (values.length === 0)
        refuse(
            1,
            "leak-check: no encrypted file could be read: nothing was checked",
        );
    let failed = false;
    for (const run of runs) {
        const found = findings(runLog(context, run), values);
        if (found.length > 0) {
            failed = true;
            context.out(
                `run ${String(run)}: a private value is in the public log, kept at:`,
            );
            for (const where of found) context.out(`  ${where}`);
        } else {
            context.out(
                `run ${String(run)}: no private value in the log (${String(values.length)} searched)`,
            );
        }
    }
    if (failed) {
        context.err("leak-check: follow docs/runbooks/leaked-credential.md");
        return 1;
    }
    return 0;
}
