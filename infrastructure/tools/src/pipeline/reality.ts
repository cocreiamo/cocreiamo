// The reverse check (requirement everyResourceThatExistsIsHeldOrDeclared): it starts from what exists
// on each platform and asks of every resource whether the state of a unit holds it, the register of
// what is configured by hand declares it, or the platform made it by itself. The plan of every unit
// cannot see a resource the code never knew; this can.
//
// Reads the plans `pipeline:plan` wrote (their prior state and their planned values, so an import
// not yet applied counts as held), and the state of the bootstrap, which is never planned (ADR-0009).
// Writes a section to the public summary: the kind of each resource found and a digest of its name,
// never the name (ADR-0008); the names go to the encrypted log of the run.
import { createHash } from "node:crypto";
import {
    appendFileSync,
    existsSync,
    mkdirSync,
    readFileSync,
    writeFileSync,
} from "node:fs";
import { join } from "node:path";

import { reality as facts } from "../generated/reality.ts";
import {
    type ConfiguredByHand,
    loadConfiguredByHand,
} from "../models/by-hand.ts";
import { type Context, finish, refuse, writeOutput } from "./context.ts";
import { githubToken, outOf, seal, signIn, walkFiles } from "./lib.ts";

export type Platform = "google" | "cloudflare" | "github";
export type Facts = typeof facts;

export interface Found {
    readonly platform: Platform;
    readonly kind: string;
    readonly name: string;
    /** The resource this one belongs to; empty when the inventory names none. */
    readonly parent: string;
}

export interface Inventory {
    readonly found: readonly Found[];
    /** Every project of the organization, its id to its number. */
    readonly projects: ReadonlyMap<string, string>;
}

/** What the register of things configured by hand declares of an inventory: a kind, and the end of a name. */
export interface Declared {
    readonly platform: Platform;
    readonly kind: string;
    readonly name?: string;
    readonly what: string;
}

const key = (platform: string, name: string): string => `${platform} ${name}`;

/** A full resource name with every project written by its number, as Cloud Asset Inventory mixes ids and numbers. */
export function canonical(
    name: string,
    projects: ReadonlyMap<string, string>,
): string {
    return name.replace(
        /(projects(?:\/|%2F))([a-z][a-z0-9-]{4,28}[a-z0-9])(?=$|\/|%2F)/g,
        (whole, prefix: string, id: string) => {
            const number = projects.get(id);
            return number === undefined ? whole : `${prefix}${number}`;
        },
    );
}

interface Asset {
    readonly assetType: string;
    readonly name: string;
    readonly parentFullResourceName?: string;
    readonly project?: string;
}

/** The resources of the answer of `gcloud asset search-all-resources`. */
export function foundOfAssets(assets: readonly Asset[]): Found[] {
    return assets.map((asset) => ({
        platform: "google",
        kind: asset.assetType,
        name: asset.name,
        parent: asset.parentFullResourceName ?? "",
    }));
}

/** Every project of the answer: the id in its name, the number in its `project`. */
export function projectsOf(assets: readonly Asset[]): Map<string, string> {
    const projects = new Map<string, string>();
    for (const asset of assets) {
        if (asset.assetType !== "cloudresourcemanager.googleapis.com/Project")
            continue;
        const id = asset.name.split("/").at(-1) ?? "";
        const number = (asset.project ?? "").replace(/^projects\//, "");
        if (id !== "" && number !== "") projects.set(id, number);
    }
    return projects;
}

interface StateResource {
    readonly type?: unknown;
    readonly values?: Record<string, unknown>;
}

interface StateModule {
    readonly resources?: readonly StateResource[];
    readonly child_modules?: readonly StateModule[];
}

function* resourcesOf(
    module: StateModule | undefined,
): Generator<StateResource> {
    if (module === undefined) return;
    yield* module.resources ?? [];
    for (const child of module.child_modules ?? []) yield* resourcesOf(child);
}

/** The root modules of a plan (its prior state and its planned values) or of a state as `show -json` writes it. */
function rootsOf(document: unknown): StateModule[] {
    if (document === null || typeof document !== "object") return [];
    const d = document as Record<
        string,
        | { values?: { root_module?: StateModule }; root_module?: StateModule }
        | undefined
    >;
    return [
        d["prior_state"]?.values?.root_module,
        d["planned_values"]?.root_module,
        d["values"]?.root_module,
    ].filter((m): m is StateModule => m !== undefined);
}

/** The value of `{attribute}` in a name, from the values of a resource; null when one is not known. */
export function nameOf(
    template: string,
    values: Record<string, unknown>,
): string | null {
    let missing = false;
    const name = template.replace(/\{([a-z_]+)\}/g, (_, attribute: string) => {
        const value = values[attribute];
        if (typeof value !== "string" && typeof value !== "number") {
            missing = true;
            return "";
        }
        return String(value);
    });
    return missing ? null : name;
}

/** The names, as the inventories write them, of every resource the states hold. */
export function heldOf(
    documents: readonly unknown[],
    named: Facts["named"],
    projects: ReadonlyMap<string, string>,
): Set<string> {
    const held = new Set<string>();
    for (const document of documents)
        for (const root of rootsOf(document))
            for (const resource of resourcesOf(root)) {
                const how = (
                    named as Record<
                        string,
                        { platform: string; name: string } | undefined
                    >
                )[String(resource.type)];
                if (how === undefined) continue;
                const name = nameOf(how.name, resource.values ?? {});
                if (name !== null)
                    held.add(key(how.platform, canonical(name, projects)));
            }
    return held;
}

/** The resources that nothing accounts for, in the order of the inventory. */
export function unaccounted(
    inventory: Inventory,
    held: ReadonlySet<string>,
    known: Pick<Facts, "followsParent" | "platformOwn">,
    declared: readonly Declared[],
): Found[] {
    const byName = new Map(
        inventory.found.map((f) => [
            key(f.platform, canonical(f.name, inventory.projects)),
            f,
        ]),
    );
    const own = known.platformOwn.map((o) => ({
        ...o,
        pattern: "name" in o ? new RegExp(o.name) : null,
    }));
    const memo = new Map<string, boolean>();
    const accounted = (f: Found, depth = 0): boolean => {
        const name = canonical(f.name, inventory.projects);
        const id = key(f.platform, name);
        const seen = memo.get(id);
        if (seen !== undefined) return seen;
        let result =
            held.has(id) ||
            own.some(
                (o) =>
                    o.platform === f.platform &&
                    o.kind === f.kind &&
                    (o.pattern === null || o.pattern.test(name)),
            ) ||
            declared.some(
                (d) =>
                    d.platform === f.platform &&
                    d.kind === f.kind &&
                    (d.name === undefined ||
                        name.endsWith(`/${d.name}`) ||
                        name === d.name),
            );
        if (
            !result &&
            depth < 4 &&
            (known.followsParent as readonly string[]).includes(f.kind) &&
            f.parent !== ""
        ) {
            const parent = byName.get(
                key(f.platform, canonical(f.parent, inventory.projects)),
            );
            result = parent !== undefined && accounted(parent, depth + 1);
        }
        memo.set(id, result);
        return result;
    };
    return inventory.found.filter((f) => !accounted(f));
}

/** What the public summary says of a resource: its platform, its kind and a digest of its name. */
export function publicLine(found: Found): string {
    const digest = createHash("sha256")
        .update(found.name)
        .digest("hex")
        .slice(0, 12);
    return `${found.platform} ${found.kind} #${digest}`;
}

/** The declarations of the register, from every entry that says how the inventory names it. */
export function declaredOf(register: ConfiguredByHand): Declared[] {
    return Object.values(register).flatMap((entries) =>
        entries.flatMap((entry) =>
            (entry.inventory ?? []).map((i) => ({ ...i, what: entry.what })),
        ),
    );
}

const PAGE = 100;

async function cloudflare(
    context: Context,
    path: string,
): Promise<Record<string, unknown>[]> {
    const token = context.env["CLOUDFLARE_API_TOKEN"] ?? "";
    if (token === "") refuse(1, "no token of Cloudflare to list with");
    const all: Record<string, unknown>[] = [];
    for (let page = 1; ; page++) {
        const separator = path.includes("?") ? "&" : "?";
        const response = await context.fetch(
            `https://api.cloudflare.com/client/v4${path}${separator}page=${page}&per_page=${PAGE}`,
            {
                headers: { Authorization: `Bearer ${token}` },
            },
        );
        const body = (await response.json()) as {
            success?: boolean;
            result?: unknown;
            result_info?: { total_pages?: number };
        };
        if (!response.ok || body.success !== true)
            refuse(
                1,
                `Cloudflare could not list ${path.split("?")[0] ?? path}`,
            );
        const result = body.result;
        const items = Array.isArray(result)
            ? result
            : ((result as { buckets?: unknown[] } | undefined)?.buckets ?? []);
        all.push(...(items as Record<string, unknown>[]));
        if (page >= (body.result_info?.total_pages ?? 1)) return all;
    }
}

/** Every resource of the kinds of Cloudflare the check lists (facts.listed.cloudflare). */
export async function cloudflareFound(context: Context): Promise<Found[]> {
    const found: Found[] = [];
    const add = (kind: string, name: unknown, parent = ""): void => {
        found.push({
            platform: "cloudflare",
            kind,
            name: String(name),
            parent,
        });
    };
    for (const zone of await cloudflare(context, "/zones")) {
        add("zone", zone["id"]);
        for (const record of await cloudflare(
            context,
            `/zones/${String(zone["id"])}/dns_records`,
        ))
            add("dns_record", record["id"], String(zone["id"]));
    }
    for (const account of await cloudflare(context, "/accounts")) {
        const id = String(account["id"]);
        for (const bucket of await cloudflare(
            context,
            `/accounts/${id}/r2/buckets`,
        ))
            add("r2_bucket", bucket["name"]);
        for (const script of await cloudflare(
            context,
            `/accounts/${id}/workers/scripts`,
        ))
            add("workers_script", script["id"]);
        for (const namespace of await cloudflare(
            context,
            `/accounts/${id}/storage/kv/namespaces`,
        ))
            add("kv_namespace", namespace["id"]);
    }
    return found;
}

async function github(
    context: Context,
    path: string,
): Promise<Record<string, unknown>[]> {
    const all: Record<string, unknown>[] = [];
    for (let page = 1; ; page++) {
        const separator = path.includes("?") ? "&" : "?";
        const response = await context.fetch(
            `https://api.github.com${path}${separator}per_page=${PAGE}&page=${page}`,
            {
                headers: {
                    Authorization: `Bearer ${context.env["GH_TOKEN"] ?? ""}`,
                    Accept: "application/vnd.github+json",
                },
            },
        );
        if (!response.ok) refuse(1, `GitHub could not list ${path}`);
        const body = (await response.json()) as unknown;
        const items = Array.isArray(body)
            ? body
            : ((body as { environments?: unknown[] }).environments ?? []);
        all.push(...(items as Record<string, unknown>[]));
        if (items.length < PAGE) return all;
    }
}

/** Every resource of the kinds of GitHub the check lists (facts.listed.github). */
export async function githubFound(
    context: Context,
    organization: string,
): Promise<Found[]> {
    const found: Found[] = [];
    for (const repository of await github(
        context,
        `/orgs/${organization}/repos?type=all`,
    )) {
        const name = String(repository["name"]);
        found.push({
            platform: "github",
            kind: "repository",
            name,
            parent: "",
        });
        for (const environment of await github(
            context,
            `/repos/${organization}/${name}/environments`,
        ))
            found.push({
                platform: "github",
                kind: "environment",
                name: `${name}:${String(environment["name"])}`,
                parent: name,
            });
    }
    return found;
}

/** The organization of Google Cloud, from what the states hold of it. */
export function organizationOf(documents: readonly unknown[]): string | null {
    for (const document of documents)
        for (const root of rootsOf(document))
            for (const resource of resourcesOf(root)) {
                const values = resource.values ?? {};
                if (
                    typeof values["org_id"] === "string" &&
                    values["org_id"] !== ""
                )
                    return values["org_id"];
                const parent = values["parent"];
                if (
                    typeof parent === "string" &&
                    parent.startsWith("organizations/")
                )
                    return parent.slice("organizations/".length);
            }
    return null;
}

const ORGANIZATION = "cocreiamo";
const QUOTA_PROJECT = "cocreiamo-infrastructure";

export function reality(context: Context): Promise<number> {
    return finish(context, async () => {
        const out = outOf(context);
        const plans = join(out, "json");
        const documents: unknown[] = existsSync(plans)
            ? [...walkFiles(plans)]
                  .filter((f) => f.endsWith("/tfplan.json"))
                  .map((f) => JSON.parse(readFileSync(f, "utf8")) as unknown)
            : [];
        signIn(context);
        const organization = organizationOf(documents);
        if (organization === null)
            refuse(
                2,
                "the organization of Google Cloud is in no plan of this run: run `mise run pipeline:plan` first",
            );

        const bootstrap = context.exec(
            "terragrunt",
            ["show", "-json", "--non-interactive"],
            { cwd: join(context.root, "bootstrap") },
        );
        if (bootstrap.status !== 0)
            refuse(1, "the state of the bootstrap could not be read");
        documents.push(
            JSON.parse(
                bootstrap.stdout === "" ? "{}" : bootstrap.stdout,
            ) as unknown,
        );

        const search = context.exec("gcloud", [
            "asset",
            "search-all-resources",
            `--scope=organizations/${organization}`,
            `--billing-project=${QUOTA_PROJECT}`,
            "--format=json",
        ]);
        if (search.status !== 0)
            refuse(
                1,
                "Cloud Asset Inventory could not list the resources of the organization",
            );
        const assets = JSON.parse(
            search.stdout === "" ? "[]" : search.stdout,
        ) as Asset[];
        const projects = projectsOf(assets);

        await githubToken(context);
        const found = [
            ...foundOfAssets(assets),
            ...(await cloudflareFound(context)),
            ...(await githubFound(context, ORGANIZATION)),
        ];
        const inventory: Inventory = { found, projects };
        const register = loadConfiguredByHand(
            join(context.root, "configured-by-hand.yaml"),
        );
        const missing = unaccounted(
            inventory,
            heldOf(documents, facts.named, projects),
            facts,
            declaredOf(register),
        );

        mkdirSync(join(out, "log"), { recursive: true });
        writeFileSync(
            join(out, "log", "reality.log"),
            missing.map((f) => `${publicLine(f)} ${f.name}`).join("\n") + "\n",
        );
        seal(context, "reality");

        const lines = missing.map((f) => `- ${publicLine(f)}`);
        const section =
            missing.length === 0
                ? `### What exists\n\nEvery resource of the ${found.length} listed is held by a state, declared by hand, or the platform's own.\n`
                : `### What exists and nothing declares\n\n${missing.length} of the ${found.length} resources listed are held by no state, declared nowhere by hand, and not the platform's own. Kind and a digest of the name; the names are in the encrypted log of the run (\`mise run plan:show -- <run id>\`).\n\n${lines.join("\n")}\n`;
        appendFileSync(join(out, "summary.md"), `\n${section}`);
        for (const line of lines) context.out(line);
        writeOutput(
            context,
            `unaccounted=${missing.length > 0 ? "true" : "false"}`,
        );
        return missing.length === 0 ? 0 : 1;
    });
}
