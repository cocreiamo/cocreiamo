// What decides whether the pipeline approves an apply by itself (ADR-0021).
//
//   pipeline-classify classify --json-dir DIR --units FILE [--doors FILE] [--changed-from REF]
//                              [--apps-differ] [--summary FILE]
//   pipeline-classify gate --repository OWNER/NAME --sha SHA [--doors FILE]
//
// `classify` reads the plans of the units, as data (`tofu show -json`), and says whether the apply
// may go on without the maintainer: only when no plan has a destroy, a replace, a forget, an import
// or a resource that is a door (doors.toml), and nothing the apply runs from was changed by the
// commit. `gate` adds the verdict of the reviewer and the switch of doors.toml, and writes
// `auto=true|false` to $GITHUB_OUTPUT.
//
// Both fail closed: what cannot be read, counted or recognised is a door. What is printed is
// addresses, resource types and the name of a reason; no value of a plan is read into the output.
// The decisions are functions of the data they are given.
import { appendFileSync, readFileSync } from "node:fs";
import { basename, join, relative, sep } from "node:path";
import { parseArgs } from "node:util";

import {
    parseJsonText,
    parseTomlText,
} from "../../../../shared/core/src/index.ts";
import { type Context, writeOutput } from "./context.ts";
import { walkFiles } from "./lib.ts";

export interface Doors {
    readonly reversible: readonly string[];
    readonly doors: Readonly<Record<string, string>>;
    readonly door_addresses: readonly string[];
    readonly door_units: readonly string[];
    readonly approval?: { readonly enabled?: boolean };
    readonly control: {
        readonly paths: readonly string[];
        readonly root_paths?: readonly string[];
    };
    readonly verdict: {
        readonly context: string;
        readonly reviewer_app: string;
    };
}

export type Finding = readonly [unit: string, address: string, reason: string];
type Json = Record<string, unknown>;

const SAFE_ACTIONS = new Set(["no-op", "create", "update", "read"]);

const isObject = (value: unknown): value is Json =>
    value !== null && typeof value === "object" && !Array.isArray(value);

/** Python's `fnmatch.fnmatchcase`: `*`, `?` and `[set]`. */
export function fnmatch(name: string, pattern: string): boolean {
    let source = "";
    for (let i = 0; i < pattern.length; i++) {
        const c = pattern[i] ?? "";
        if (c === "*") source += ".*";
        else if (c === "?") source += ".";
        else if (c === "[") {
            const close = pattern.indexOf("]", i + 2);
            if (close === -1) source += "\\[";
            else {
                let set = pattern.slice(i + 1, close);
                if (set.startsWith("!")) set = `^${set.slice(1)}`;
                source += `[${set.replaceAll("\\", "\\\\")}]`;
                i = close;
            }
        } else source += c.replace(/[.+^${}()|\\]/g, "\\$&");
    }
    return new RegExp(`^${source}$`, "s").test(name);
}

export function loadDoors(file: string): Doors {
    return parseTomlText(file, readFileSync(file, "utf8")) as unknown as Doors;
}

/** 'reversible', 'door' or 'unknown' for a resource type. */
export function typeClass(
    resourceType: string,
    doors: Doors,
): "reversible" | "door" | "unknown" {
    if (doors.reversible.includes(resourceType)) return "reversible";
    if (Object.hasOwn(doors.doors, resourceType)) return "door";
    return "unknown";
}

export function pathMatches(path: string, pattern: string): boolean {
    if (pattern.endsWith("/**")) return path.startsWith(pattern.slice(0, -2));
    return fnmatch(path, pattern);
}

const actionsOf = (change: Json): unknown =>
    (isObject(change["change"]) ? change["change"] : {})["actions"];

/**
 * The reasons, among destroy, replace, forget, import, move, unknown-action, unreadable, why a
 * change of a resource is not one the pipeline approves; none for a create or an update.
 */
export function kindsOf(change: Json): string[] {
    const actions = actionsOf(change);
    if (!Array.isArray(actions) || actions.length === 0) return ["unreadable"];
    const kinds: string[] = [];
    if (actions.includes("forget")) {
        // A removed block that destroys nothing: the state lets an object go and the platform
        // keeps it (a cell took it over). It is never approved by the pipeline.
        kinds.push("forget");
    }
    if (actions.includes("delete")) {
        kinds.push(actions.includes("create") ? "replace" : "destroy");
    } else if (
        !actions.every((a) => SAFE_ACTIONS.has(String(a)) || a === "forget")
    ) {
        kinds.push("unknown-action");
    }
    const inner = isObject(change["change"]) ? change["change"] : {};
    if (inner["importing"] != null) kinds.push("import");
    if (change["previous_address"] != null) kinds.push("move");
    return kinds;
}

/** Why one plan is not approved by the pipeline. */
export function planFindings(
    unit: string,
    plan: unknown,
    doors: Doors,
): Finding[] {
    if (
        !isObject(plan) ||
        !("format_version" in plan) ||
        Boolean(plan["errored"]) ||
        !Array.isArray(plan["resource_changes"] ?? [])
    ) {
        return [[unit, "-", "unreadable"]];
    }
    const found: Finding[] = [];
    const inDoorUnit = doors.door_units.some((pattern) =>
        pathMatches(unit, pattern),
    );
    for (const change of (plan["resource_changes"] ?? []) as unknown[]) {
        if (!isObject(change)) {
            found.push([unit, "None", "unreadable"]);
            continue;
        }
        const address = change["address"];
        const kinds = kindsOf(change);
        const actions = actionsOf(change);
        const changed = !(
            Array.isArray(actions) &&
            actions.length === 1 &&
            actions[0] === "no-op"
        );
        if (typeof address !== "string" || typeof change["type"] !== "string") {
            found.push([
                unit,
                address == null ? "None" : String(address),
                "unreadable",
            ]);
            continue;
        }
        for (const kind of kinds) found.push([unit, address, kind]);
        if (!changed && kinds.length === 0) continue;
        if (kinds.includes("unreadable")) continue;
        // A change whose actions are only a read is no change.
        if (
            (actions as unknown[]).every(
                (a) => a === "no-op" || a === "read",
            ) &&
            kinds.length === 0
        )
            continue;
        if (inDoorUnit) {
            found.push([unit, address, "door (unit)"]);
        } else if (doors.door_addresses.some((p) => fnmatch(address, p))) {
            found.push([unit, address, "door (address)"]);
        } else {
            const what = typeClass(change["type"], doors);
            if (what === "door")
                found.push([unit, address, `door (${change["type"]})`]);
            else if (what === "unknown")
                found.push([unit, address, `unknown type (${change["type"]})`]);
        }
    }
    return found;
}

/**
 * The files the commit changed that the apply runs from; `changed` is null when what the commit
 * touches could not be read. The files are named from the root of the repository, which this folder
 * is a part of: the paths of [control] are read from this folder (a file outside it never matches
 * them), the paths of [control_root] from the root.
 */
export function controlFindings(
    changed: readonly string[] | null,
    doors: Doors,
    folderName: string,
): Finding[] {
    if (changed === null)
        return [["-", "-", "the files of the commit could not be read"]];
    const patterns = doors.control.paths;
    const rootPatterns = doors.control.root_paths ?? [];
    const folder = `${folderName}/`;
    const controlled = (path: string): boolean => {
        if (rootPatterns.some((p) => pathMatches(path, p))) return true;
        // A path outside this folder is read as it is: it fails closed on a name that looks like one
        // of the folder's, and a file of another folder never matches.
        const inside = path.startsWith(folder)
            ? path.slice(folder.length)
            : path;
        return patterns.some((p) => pathMatches(inside, p));
    };
    return changed
        .toSorted()
        .filter(controlled)
        .map((path): Finding => ["-", path, "control file"]);
}

/**
 * `plans` is {unit: plan or null}; `units` the units whose plan is not empty: each one needs its
 * plan, and a plan nobody listed is read as well.
 */
export function classify(
    plans: Readonly<Record<string, unknown>>,
    units: readonly string[],
    doors: Doors,
    changed: readonly string[] | null,
    appsDiffer = false,
    folderName = "infrastructure",
): { clear: boolean; findings: Finding[] } {
    const findings: Finding[] = [];
    for (const unit of [
        ...new Set([...units, ...Object.keys(plans)]),
    ].toSorted()) {
        const plan = plans[unit];
        if (!(unit in plans) || plan === null || plan === undefined)
            findings.push([unit, "-", "unreadable"]);
        else findings.push(...planFindings(unit, plan, doors));
    }
    if (appsDiffer)
        findings.push(["-", "apps", "the Apps differ from their files"]);
    findings.push(...controlFindings(changed, doors, folderName));
    return { clear: findings.length === 0, findings };
}

export function render(clear: boolean, findings: readonly Finding[]): string {
    const lines = ["### Approval", ""];
    if (clear) {
        lines.push(
            "No destroy, replace, import or one-way door: the pipeline may approve this apply " +
                "itself, once the reviewer's verdict is positive.",
        );
    } else {
        lines.push("The maintainer approves this apply. Why:", "");
        for (const [unit, address, reason] of findings)
            lines.push(`- \`${unit}\` \`${address}\`: ${reason}`);
    }
    return `${lines.join("\n")}\n`;
}

// ---- The files ----------------------------------------------------------------------

/** {unit: plan or null} of the `tfplan.json` files under `jsonDir`. A plan made with --affected is under `@HEAD/`. */
export function readPlans(jsonDir: string): Record<string, unknown> {
    const plans: Record<string, unknown> = {};
    for (const file of walkFiles(jsonDir)) {
        if (basename(file) !== "tfplan.json") continue;
        const parent = relative(jsonDir, join(file, "..")).split(sep).join("/");
        const unit = parent.startsWith("@HEAD/")
            ? parent.slice("@HEAD/".length)
            : parent;
        try {
            plans[unit] = parseJsonText(file, readFileSync(file, "utf8"));
        } catch {
            plans[unit] = null;
        }
    }
    return plans;
}

export function readUnits(file: string): string[] | null {
    try {
        return readFileSync(file, "utf8")
            .split(/\s+/)
            .filter((unit) => unit !== "");
    } catch {
        return null;
    }
}

/** The files the commit changes, compared with `ref`; null when git cannot say. */
export function changedFiles(context: Context, ref: string): string[] | null {
    const shown = context.exec(
        "git",
        ["diff", "--name-only", "-z", ref, "HEAD"],
        {
            cwd: context.root,
        },
    );
    if (shown.status !== 0) return null;
    return shown.stdout.split("\0").filter((name) => name !== "");
}

export interface ClassifyArguments {
    readonly jsonDir: string;
    readonly units: string;
    readonly doors: string;
    readonly changedFrom?: string | undefined;
    readonly appsDiffer: boolean;
    readonly summary?: string | undefined;
}

export function runClassify(context: Context, args: ClassifyArguments): number {
    let clear: boolean;
    let findings: Finding[];
    try {
        const doors = loadDoors(args.doors);
        const units = readUnits(args.units);
        const plans = readPlans(args.jsonDir);
        const changed =
            args.changedFrom !== undefined
                ? changedFiles(context, args.changedFrom)
                : null;
        if (units === null) {
            clear = false;
            findings = [["-", "-", "the list of units could not be read"]];
        } else {
            ({ clear, findings } = classify(
                plans,
                units,
                doors,
                changed,
                args.appsDiffer,
                basename(context.root),
            ));
        }
    } catch (error) {
        context.out(
            `approval: the list could not be read (${error instanceof Error ? error.name : "error"})`,
        );
        writeOutput(context, "clear=false");
        return 0;
    }
    const text = render(clear, findings);
    context.out(text);
    if (args.summary !== undefined) appendFileSync(args.summary, `\n${text}`);
    writeOutput(context, `clear=${clear ? "true" : "false"}`);
    return 0;
}

// ---- The verdict --------------------------------------------------------------------

export interface Pull {
    readonly merged?: boolean;
    readonly merge_commit_sha?: string;
    readonly base?: { readonly ref?: string };
    readonly head?: { readonly sha?: string };
    readonly user?: { readonly login?: string };
}

export interface CombinedStatus {
    readonly sha?: string;
    readonly statuses?: readonly {
        readonly context?: string;
        readonly state?: string;
        readonly creator?: { readonly login?: string };
    }[];
}

/**
 * Why the verdict of the reviewer does not allow the pipeline to approve; none when it does.
 * `pull` is the pull request that produced the commit `sha`, `commitAuthors` the logins of the
 * authors and committers of its commits, `status` the combined status of its head.
 */
export function verdictFaults(
    sha: string,
    pull: Pull | null,
    commitAuthors: readonly (string | undefined)[],
    status: CombinedStatus | null,
    doors: Doors,
): string[] {
    const rule = doors.verdict;
    const reviewer = `${rule.reviewer_app}[bot]`;
    if (pull === null || !pull.merged)
        return ["the commit does not come from a merged pull request"];
    if (pull.merge_commit_sha !== sha)
        return ["the pull request did not produce this commit"];
    if (pull.base?.ref !== "main")
        return ["the pull request was not merged into main"];
    const verdicts = (status?.statuses ?? []).filter(
        (s) => s.context === rule.context,
    );
    const verdict = verdicts[0];
    if (verdict === undefined) return ["the reviewer wrote no verdict"];
    if (verdict.state !== "success")
        return [`the verdict is ${String(verdict.state)}`];
    const writer = verdict.creator?.login;
    if (writer !== reviewer)
        return ["the verdict was not written by the reviewer App"];
    const authors = new Set([
        ...commitAuthors.filter((a) => a),
        pull.user?.login,
    ]);
    if (authors.has(writer)) return ["the reviewer wrote the change it judged"];
    if (status?.sha !== pull.head?.sha)
        return ["the verdict is not on the head of the pull request"];
    return [];
}

function ghJson(context: Context, args: readonly string[]): unknown {
    const shown = context.exec("gh", ["api", ...args]);
    if (shown.status !== 0) throw new Error("gh failed");
    return JSON.parse(shown.stdout);
}

export interface PullRead {
    readonly pull: Pull | null;
    readonly authors: (string | undefined)[];
    readonly status: CombinedStatus | null;
}

export function readPull(
    context: Context,
    repository: string,
    sha: string,
): PullRead {
    const pulls = ghJson(context, [`repos/${repository}/commits/${sha}/pulls`]);
    if (!Array.isArray(pulls) || pulls.length !== 1)
        return { pull: null, authors: [], status: null };
    const number = (pulls[0] as { number: number }).number;
    const pull = ghJson(context, [
        `repos/${repository}/pulls/${String(number)}`,
    ]) as Pull & {
        head: { sha: string };
    };
    const pages = ghJson(context, [
        "--paginate",
        "--slurp",
        `repos/${repository}/pulls/${String(number)}/commits`,
    ]) as { author?: { login?: string }; committer?: { login?: string } }[][];
    const authors: (string | undefined)[] = [];
    for (const page of pages)
        for (const commit of page)
            authors.push(commit.author?.login, commit.committer?.login);
    const status = ghJson(context, [
        `repos/${repository}/commits/${pull.head.sha}/status`,
    ]) as CombinedStatus;
    return { pull, authors, status };
}

/** (auto, why): the pipeline approves only when the switch is on, the plan is clear and the verdict holds. */
export function decide(
    clear: boolean,
    enabled: boolean,
    faults: readonly string[],
): { auto: boolean; why: string } {
    if (!enabled)
        return { auto: false, why: "automatic approval is switched off" };
    if (!clear)
        return {
            auto: false,
            why: "the plan has a destroy, a replace, an import, a door or a control file",
        };
    if (faults.length > 0) return { auto: false, why: faults.join("; ") };
    return {
        auto: true,
        why: "no destroy, no door, and the reviewer's verdict holds",
    };
}

export interface GateArguments {
    readonly repository: string;
    readonly sha: string;
    readonly doors: string;
}

export function runGate(
    context: Context,
    args: GateArguments,
    reader: (repository: string, sha: string) => PullRead = (r, s) =>
        readPull(context, r, s),
): number {
    const clear = context.env["PLAN_CLEAR"] === "true";
    let enabled = false;
    let faults: string[];
    try {
        const doors = loadDoors(args.doors);
        enabled = doors.approval?.enabled === true;
        if (enabled && clear) {
            const { pull, authors, status } = reader(args.repository, args.sha);
            faults = verdictFaults(args.sha, pull, authors, status, doors);
        } else faults = [];
    } catch (error) {
        // fail closed
        faults = [
            `the verdict could not be read (${error instanceof Error ? error.name : "error"})`,
        ];
    }
    const { auto, why } = decide(clear, enabled, faults);
    context.out(
        `approval: ${auto ? "by the pipeline" : "by the maintainer"}: ${why}`,
    );
    writeOutput(context, `auto=${auto ? "true" : "false"}`);
    return 0;
}

/** The command line of `pipeline-classify`. */
export function classifyMain(
    context: Context,
    argv: readonly string[],
    reader?: (repository: string, sha: string) => PullRead,
): number {
    const [command, ...rest] = argv;
    const defaultDoors = join(context.root, "doors.toml");
    if (command === "classify") {
        const { values } = parseArgs({
            args: [...rest],
            options: {
                "json-dir": { type: "string" },
                units: { type: "string" },
                doors: { type: "string", default: defaultDoors },
                "changed-from": { type: "string" },
                "apps-differ": { type: "boolean", default: false },
                summary: { type: "string" },
            },
        });
        if (values["json-dir"] === undefined || values.units === undefined) {
            context.err("classify needs --json-dir and --units");
            return 2;
        }
        return runClassify(context, {
            jsonDir: values["json-dir"],
            units: values.units,
            doors: values.doors,
            changedFrom: values["changed-from"],
            appsDiffer: values["apps-differ"],
            summary: values.summary,
        });
    }
    if (command === "gate") {
        const { values } = parseArgs({
            args: [...rest],
            options: {
                repository: { type: "string" },
                sha: { type: "string" },
                doors: { type: "string", default: defaultDoors },
            },
        });
        if (values.repository === undefined || values.sha === undefined) {
            context.err("gate needs --repository and --sha");
            return 2;
        }
        return runGate(
            context,
            {
                repository: values.repository,
                sha: values.sha,
                doors: values.doors,
            },
            reader,
        );
    }
    context.err("usage: pipeline-classify classify|gate ...");
    return 2;
}
