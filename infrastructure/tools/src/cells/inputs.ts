// Writes the inputs of the cells from the encrypted files of the layers they replace (ADR-0022).
//
// The old files are read from a commit (`git show REF:path | sops decrypt`), so they may already be
// deleted in the working tree. Every cell gets one `inputs.enc.yaml`, encrypted with the rule of
// `.sops.yaml`; the inputs of the platform units that changed shape are rewritten too, and the
// values only the platform knows go into `modules/platform-contract/contract.json`. What is printed
// is counts and paths, never a value. What only the old states hold (the identifiers of the custom
// domains and of the deployment policies, the registry namespace) is read with the maintainer's own
// sign-in, by `terragrunt run -- show -json` of the old unit. The decisions are functions of the
// data they are given; the readers and writers are passed in.
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";

import { parse, stringify } from "yaml";

import type { Context } from "../pipeline/context.ts";
import { finish, refuse } from "../pipeline/context.ts";
import { credentials, signIn } from "../pipeline/lib.ts";

export type Json =
    string | number | boolean | null | Json[] | { [key: string]: Json };
export type Doc = { [key: string]: Json };

export const CLIENT_UNITS = "tenants/freelance";
const SITE_KEY = /^([a-z]+-[a-z]+)-[a-z0-9]+$/;
const ZONE_KEY = /^([a-z]+-[a-z]+)-[0-9]+$/;

const doc = (value: Json | undefined): Doc =>
    value !== null && typeof value === "object" && !Array.isArray(value)
        ? value
        : {};

/** The codename a key of the old files starts with: zone `<codename>-<number>`, site `<codename>-<name>`. */
export function codenameOf(key: string): string {
    const found = ZONE_KEY.exec(key) ?? SITE_KEY.exec(key);
    if (found === null)
        throw new Error(`a key that is not a codename: ${JSON.stringify(key)}`);
    return found[1] ?? "";
}

export function zoneOfHostname(
    hostname: string,
    zones: Readonly<Record<string, { name: string }>>,
): string {
    for (const [key, zone] of Object.entries(zones))
        if (hostname === zone.name || hostname.endsWith(`.${zone.name}`))
            return key;
    throw new Error("a site answers outside every zone");
}

/** What only the old states hold. */
export interface Ids {
    custom_domain: Record<string, string>;
    status_domain: Record<string, string>;
    policy: Record<string, string>;
    registry: string;
}

export interface Built {
    cells: Record<string, Doc>;
    platform: Record<string, Doc>;
    contract: Record<string, string>;
}

/**
 * (cells, platform, contract) from the old files. `old` is {name: decoded file}: dns, edge, email,
 * sites, bootstrap, build_cache, and one `project:<codename>` for each unit of a client.
 */
export function build(
    old: Readonly<Record<string, Doc>>,
    ids: Partial<Ids>,
): Built {
    const cells: Record<string, Doc> = {};
    const cell = (codename: string): Doc => (cells[codename] ??= {});
    const section = (codename: string, name: string): Doc => {
        const target = cell(codename);
        return (target[name] ??= {}) as Doc;
    };
    const dns = doc(old["dns"]);
    const zonesOld = doc(dns["zones"]);
    for (const [key, zone] of Object.entries(zonesOld))
        section(codenameOf(key), "zones")[key] = zone;
    for (const [key, record] of Object.entries(doc(dns["records"])))
        section(codenameOf(String(doc(record)["zone"])), "records")[key] =
            record;
    for (const [key, redirect] of Object.entries(
        doc(doc(old["edge"])["redirects"]),
    ))
        section(codenameOf(key), "redirects")[key] = redirect;
    const email = doc(old["email"]);
    for (const [key, rule] of Object.entries(doc(email["catch_all"])))
        section(codenameOf(key), "catch_all")[key] = rule;
    for (const [key, domain] of Object.entries(doc(email["sending"])))
        section(codenameOf(key), "sending")[key] = domain;
    const company =
        email["company_sending"] === undefined
            ? undefined
            : doc(email["company_sending"]);
    if (company !== undefined && Object.keys(company).length > 0)
        cell(codenameOf(String(company["zone"])))["company_sending"] = {
            zone: company["zone"] ?? null,
            mail_from_label: company["mail_from_label"] ?? null,
        };
    for (const [key, site] of Object.entries(doc(doc(old["sites"])["sites"]))) {
        const entry: Doc = { ...doc(site) };
        const custom = ids.custom_domain?.[key];
        const status = ids.status_domain?.[key];
        const policy = ids.policy?.[key];
        if (custom !== undefined) entry["custom_domain_id"] = custom;
        if (status !== undefined) entry["status_domain_id"] = status;
        if (policy !== undefined) entry["deployment_policy_id"] = policy;
        section(codenameOf(key), "sites")[key] = entry;
    }
    let folder: Json | undefined;
    for (const [name, value] of Object.entries(old)) {
        if (!name.startsWith("project:")) continue;
        const project = doc(value);
        folder ??= project["folder"];
        cell(name.slice("project:".length))["project"] = {
            project_id: project["project_id"] ?? null,
            project_name: project["project_name"] ?? null,
            billing_account: project["billing_account"] ?? null,
            labels: project["labels"] ?? {},
        };
    }
    const buildCache = doc(old["build_cache"]);
    const hostnames = [
        String(buildCache["hostname"]),
        String(buildCache["credentials_hostname"]),
    ];
    const under: Doc = {};
    for (const zone of Object.values(zonesOld)) {
        const z = doc(zone);
        const name = String(z["name"]);
        if (hostnames.some((h) => h === name || h.endsWith(`.${name}`)))
            under[name] = z["id"] ?? null;
    }
    const bootstrap = doc(old["bootstrap"]);
    const platform: Record<string, Doc> = {
        email: {
            budget_name:
                company !== undefined
                    ? (company["budget_name"] ?? "monthly")
                    : "monthly",
            contacts: bootstrap["contacts"] ?? null,
        },
        "build-cache": { ...buildCache, zones: under },
    };
    const contract = {
        account_id: String(dns["account_id"]),
        registry_namespace_id: ids.registry ?? "",
        sending_account: String(bootstrap["aws_account"]),
        folder: folder === undefined || folder === null ? "" : String(folder),
    };
    return { cells, platform, contract };
}

export const cellPath = (
    codename: string,
    clients: ReadonlySet<string>,
): string =>
    clients.has(codename) ? `cells/clients/${codename}` : `cells/${codename}`;

interface ResourceNode {
    resources?: {
        type: string;
        index?: string;
        values: { id?: string | number };
    }[];
    child_modules?: ResourceNode[];
}

function* resources(
    module: ResourceNode,
): Generator<NonNullable<ResourceNode["resources"]>[number]> {
    yield* module.resources ?? [];
    for (const child of module.child_modules ?? []) yield* resources(child);
}

/** The identifiers in `tofu show -json` of the old units: {unit: document}. */
export function idsFromState(shows: Readonly<Record<string, Doc>>): Ids {
    const ids: Ids = {
        custom_domain: {},
        status_domain: {},
        policy: {},
        registry: "",
    };
    for (const [unit, document] of Object.entries(shows)) {
        const root = doc(
            doc(document["values"])["root_module"],
        ) as ResourceNode;
        for (const resource of resources(root)) {
            const { type: kind, index: key } = resource;
            const identifier = resource.values.id;
            if (
                kind === "cloudflare_workers_custom_domain" &&
                unit === "sites" &&
                key !== undefined
            )
                ids.custom_domain[key] = String(identifier);
            else if (
                kind === "cloudflare_workers_custom_domain" &&
                unit === "status" &&
                key !== undefined
            )
                ids.status_domain[key] = String(identifier);
            else if (
                kind === "github_repository_environment_deployment_policy" &&
                key !== undefined &&
                key !== ""
            )
                ids.policy[key] = String(identifier).split(":").at(-1) ?? "";
            else if (kind === "cloudflare_workers_kv_namespace")
                ids.registry = String(identifier);
        }
    }
    return ids;
}

export interface Io {
    read(ref: string, path: string): Doc;
    write(path: string, data: Doc, root: string): void;
    state(unit: string): Doc;
}

/** The pure order of the work: read, build, write; returns the written paths. */
export function run(
    root: string,
    ref: string,
    clientInputs: readonly string[],
    io: Io,
): string[] {
    const old: Record<string, Doc> = {
        dns: io.read(ref, "infrastructure/dns/inputs.enc.yaml"),
        edge: io.read(ref, "infrastructure/edge/inputs.enc.yaml"),
        email: io.read(ref, "infrastructure/email/inputs.enc.yaml"),
        sites: io.read(ref, "infrastructure/sites/inputs.enc.yaml"),
        bootstrap: io.read(ref, "infrastructure/bootstrap/inputs.enc.yaml"),
        build_cache: io.read(ref, "infrastructure/build-cache/inputs.enc.yaml"),
    };
    const clients = new Set<string>();
    for (const path of clientInputs) {
        const codename = dirname(path).split("/").at(-1) ?? "";
        clients.add(codename);
        old[`project:${codename}`] = io.read(ref, path);
    }
    const ids = idsFromState({
        sites: io.state("sites"),
        status: io.state("status"),
    });
    const { cells, platform, contract } = build(old, ids);
    const written: string[] = [];
    for (const codename of Object.keys(cells).toSorted()) {
        const path = `${cellPath(codename, clients)}/inputs.enc.yaml`;
        io.write(`infrastructure/${path}`, cells[codename] ?? {}, root);
        written.push(path);
    }
    for (const unit of Object.keys(platform).toSorted()) {
        io.write(
            `infrastructure/${unit}/inputs.enc.yaml`,
            platform[unit] ?? {},
            root,
        );
        written.push(`${unit}/inputs.enc.yaml`);
    }
    const contractFile = join(
        root,
        "infrastructure/modules/platform-contract/contract.json",
    );
    writeFileSync(contractFile, `${JSON.stringify(contract, null, 2)}\n`);
    written.push("modules/platform-contract/contract.json");
    return written;
}

/** The readers and writers of the real run: git, sops and terragrunt, through the context. */
export function realIo(context: Context, monorepo: string): Io {
    return {
        read(ref, path) {
            const shown = context.exec("git", ["show", `${ref}:${path}`], {
                cwd: monorepo,
            });
            if (shown.status !== 0)
                refuse(shown.status, `${path}: cannot be read at ${ref}`);
            const clear = context.exec(
                "sops",
                [
                    "decrypt",
                    "--input-type",
                    "yaml",
                    "--output-type",
                    "yaml",
                    "/dev/stdin",
                ],
                { input: shown.stdout },
            );
            if (clear.status !== 0)
                refuse(clear.status, `${path}: cannot be decrypted`);
            return doc(parse(clear.stdout) as Json);
        },
        write(path, data, root) {
            const target = join(root, path);
            mkdirSync(dirname(target), { recursive: true });
            const encrypted = context.exec(
                "sops",
                [
                    "encrypt",
                    "--filename-override",
                    target,
                    "--input-type",
                    "yaml",
                    "--output-type",
                    "yaml",
                    "/dev/stdin",
                ],
                {
                    cwd: join(root, "infrastructure"),
                    input: stringify(data, { sortMapEntries: true }),
                },
            );
            if (encrypted.status !== 0)
                refuse(encrypted.status, `${path}: cannot be encrypted`);
            writeFileSync(target, encrypted.stdout);
        },
        state(unit) {
            const shown = context.exec(
                "terragrunt",
                [
                    "run",
                    "--working-dir",
                    `infrastructure/${unit}`,
                    "--non-interactive",
                    "--",
                    "show",
                    "-json",
                ],
                { cwd: monorepo },
            );
            if (shown.status !== 0)
                refuse(shown.status, `${unit}: the state cannot be shown`);
            return doc(
                JSON.parse(
                    shown.stdout.slice(shown.stdout.indexOf("{")),
                ) as Json,
            );
        },
    };
}

/** The task: sign in, read, write; prints counts and paths. */
export function generateInputs(
    context: Context,
    ref: string,
    monorepo: string,
): Promise<number> {
    return finish(context, () => {
        signIn(context);
        credentials(context, "plan");
        const listing = context.exec(
            "git",
            [
                "ls-tree",
                "-r",
                "--name-only",
                ref,
                `infrastructure/${CLIENT_UNITS}`,
            ],
            { cwd: monorepo },
        );
        if (listing.status !== 0)
            refuse(
                listing.status,
                `${ref}: the units of the clients cannot be listed`,
            );
        const clientInputs = listing.stdout
            .split(/\s+/)
            .filter((p) => p.endsWith("inputs.enc.yaml"));
        const written = run(
            monorepo,
            ref,
            clientInputs,
            realIo(context, monorepo),
        );
        context.out(`${String(written.length)} files written`);
        for (const path of written) context.out(`  ${path}`);
    });
}
