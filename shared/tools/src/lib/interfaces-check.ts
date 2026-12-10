// The map of the interfaces between components, and the runs of their contract tests.
//
//   interfaces-check check [--root DIR]   every boundary is declared and has a contract test
//   interfaces-check test [--root DIR]    run each provider's contract tests against its consumers
//
// The map is one `catalog-info.yaml` in the folder of each component, in the Backstage descriptor
// format: a `Component` with `providesApis`, `consumesApis` and `dependsOn`, and an `API` for each
// interface a component provides. An API carries three annotations:
//
//   cocreiamo.com/contract-test      the file of the test the provider runs for the interface
//   cocreiamo.com/contract-command   the command that runs it, from the folder of the provider
//   cocreiamo.com/contract           the contract file, when the contract is a file (a Pact)
//
// A component that consumes an interface carries `cocreiamo.com/consumer-test`: the files, comma
// separated, of the tests that its use of the interface is checked by.
//
// `check` fails on a component with no descriptor, a reference to something undeclared, an API
// without a contract test that exists, a consumed API without a command to run it and a consumer
// without a test of its own. The components are discovered from the monorepo configuration, never
// listed here. `test` runs the command of every API that has a consumer; it needs the tools of the
// providers and is meant for a schedule.
import { commandRunner } from "../../../core/src/process.ts";
import { readFileSync, statSync } from "node:fs";
import { join } from "node:path";

import { parseAllDocuments } from "yaml";

import { FileError, parseTomlText } from "../../../core/src/index.ts";

export const CATALOG = "catalog-info.yaml";
const NOT_COMPONENTS = ["shared", "architecture", "anima"];
export const TEST = "cocreiamo.com/contract-test";
export const COMMAND = "cocreiamo.com/contract-command";
export const CONTRACT = "cocreiamo.com/contract";
export const CONSUMER_TEST = "cocreiamo.com/consumer-test";

type Annotations = Readonly<Record<string, string>>;

/** A `Component` of a descriptor: where it is, what it provides, consumes and depends on. */
export interface ComponentEntity {
    readonly folder: string;
    readonly providesApis: readonly string[];
    readonly consumesApis: readonly string[];
    readonly dependsOn: readonly string[];
    readonly annotations: Annotations;
}

/** An `API` of a descriptor. */
export interface ApiEntity {
    readonly folder: string;
    readonly annotations: Annotations;
}

export interface Catalog {
    readonly components: ReadonlyMap<string, ComponentEntity>;
    readonly apis: ReadonlyMap<string, ApiEntity>;
    readonly faults: readonly string[];
}

/** A command to run, the folder it runs in, and the interface it checks. */
export interface ContractCommand {
    readonly api: string;
    readonly folder: string;
    readonly command: string;
}

function isRecord(value: unknown): value is Record<string, unknown> {
    return typeof value === "object" && value !== null && !Array.isArray(value);
}

function isFile(path: string): boolean {
    try {
        return statSync(path).isFile();
    } catch {
        return false;
    }
}

/** The folders that are components: the config roots of the monorepo that are not the standards, the architecture or the frozen product. */
export function componentsOf(root: string): string[] {
    const file = join(root, "mise.toml");
    const data = parseTomlText(file, readFileSync(file, "utf8"));
    const roots =
        isRecord(data) && isRecord(data["monorepo"])
            ? data["monorepo"]["config_roots"]
            : undefined;
    if (
        !Array.isArray(roots) ||
        roots.some((entry) => typeof entry !== "string")
    )
        throw new FileError(
            file,
            "monorepo.config_roots",
            "must be a list of folders",
        );
    return roots
        .filter(
            (entry): entry is string =>
                typeof entry === "string" && !NOT_COMPONENTS.includes(entry),
        )
        .toSorted();
}

/** `api:default/x`, `component:default/x` and `x` all name x. */
export function nameOf(reference: unknown): string {
    return String(reference).split("/").at(-1) ?? "";
}

function list(value: unknown): string[] {
    return Array.isArray(value) ? value.map(String) : [];
}

function annotationsOf(metadata: Record<string, unknown>): Annotations {
    const found = metadata["annotations"];
    const result: Record<string, string> = {};
    if (isRecord(found))
        for (const [key, value] of Object.entries(found))
            result[key] = String(value);
    return result;
}

/** The components and APIs of every descriptor of `folders`, and the faults of the descriptors themselves. */
export function readCatalog(root: string, folders: readonly string[]): Catalog {
    const components = new Map<string, ComponentEntity>();
    const apis = new Map<string, ApiEntity>();
    const faults: string[] = [];
    for (const folder of folders) {
        const path = join(root, folder, CATALOG);
        if (!isFile(path)) {
            faults.push(
                `${folder}: no ${CATALOG}; declare the component and its interfaces`,
            );
            continue;
        }
        let found = false;
        for (const document of parseAllDocuments(readFileSync(path, "utf8"))) {
            if (document.errors.length > 0)
                throw new FileError(
                    `${folder}/${CATALOG}`,
                    "",
                    `is not well formed: ${document.errors[0]?.message ?? ""}`,
                );
            const entity: unknown = document.toJS();
            const body = isRecord(entity) ? entity : {};
            const kind = body["kind"];
            const metadata = isRecord(body["metadata"]) ? body["metadata"] : {};
            const name = metadata["name"];
            const spec = isRecord(body["spec"]) ? body["spec"] : {};
            if (typeof name !== "string" || name === "") {
                faults.push(
                    `${folder}/${CATALOG}: an entity with no metadata.name`,
                );
            } else if (kind === "Component") {
                found = true;
                components.set(name, {
                    folder,
                    providesApis: list(spec["providesApis"]),
                    consumesApis: list(spec["consumesApis"]),
                    dependsOn: list(spec["dependsOn"]),
                    annotations: annotationsOf(metadata),
                });
            } else if (kind === "API") {
                apis.set(name, {
                    folder,
                    annotations: annotationsOf(metadata),
                });
            } else {
                faults.push(
                    `${folder}/${CATALOG}: ${name}: kind ${String(kind)} is not Component or API`,
                );
            }
        }
        if (!found) faults.push(`${folder}/${CATALOG}: declares no Component`);
    }
    return { components, apis, faults };
}

/** Every fault of the map of the interfaces under `root`. */
export function faultsOf(root: string, folders: readonly string[]): string[] {
    const { components, apis, faults: read } = readCatalog(root, folders);
    const faults = [...read];
    const provided = new Map<string, string[]>();
    for (const [name, component] of components) {
        const { folder } = component;
        for (const reference of component.providesApis) {
            const api = nameOf(reference);
            provided.set(api, [...(provided.get(api) ?? []), name]);
            const declared = apis.get(api);
            if (declared === undefined)
                faults.push(
                    `${folder}: ${name} provides ${api}, which no API entity declares`,
                );
            else if (declared.folder !== folder)
                faults.push(
                    `${folder}: ${name} provides ${api}, declared in ${declared.folder}`,
                );
        }
        for (const reference of component.dependsOn) {
            const dependency = nameOf(reference);
            if (!components.has(dependency))
                faults.push(
                    `${folder}: ${name} depends on ${dependency}, which no component declares`,
                );
        }
    }
    const consumers = new Map<string, string[]>();
    for (const [name, component] of components) {
        const { folder } = component;
        const used = component.consumesApis.map(nameOf);
        for (const api of used) {
            consumers.set(api, [...(consumers.get(api) ?? []), name]);
            if (!provided.has(api))
                faults.push(
                    `${folder}: ${name} consumes ${api}, which no component provides`,
                );
        }
        const tests = (component.annotations[CONSUMER_TEST] ?? "")
            .split(",")
            .map((test) => test.trim())
            .filter((test) => test !== "");
        if (used.length > 0 && tests.length === 0)
            faults.push(
                `${folder}: ${name} consumes ${used.join(", ")} and names no ${CONSUMER_TEST}`,
            );
        for (const test of tests)
            if (!isFile(join(root, test)))
                faults.push(
                    `${folder}: ${name}: the consumer test ${test} does not exist`,
                );
    }
    for (const [api, { folder, annotations }] of apis) {
        if (!provided.has(api))
            faults.push(
                `${folder}: the API ${api} is provided by no component`,
            );
        for (const key of [TEST, CONTRACT]) {
            const file = annotations[key];
            if (file !== undefined && !isFile(join(root, file)))
                faults.push(
                    `${folder}: the API ${api}: ${key} ${file} does not exist`,
                );
        }
        if (!(TEST in annotations))
            faults.push(
                `${folder}: the API ${api} has no ${TEST}; an interface without a contract test is undeclared`,
            );
        if (consumers.has(api) && !(COMMAND in annotations))
            faults.push(
                `${folder}: the API ${api} has consumers and no ${COMMAND}; the scheduled run cannot run it`,
            );
    }
    return faults;
}

/** The command of each API with a consumer, from the map, in the order of the names of the APIs. */
export function commandsOf(
    root: string,
    folders: readonly string[],
): ContractCommand[] {
    const { components, apis } = readCatalog(root, folders);
    const used = new Set(
        [...components.values()].flatMap((component) =>
            component.consumesApis.map(nameOf),
        ),
    );
    return [...apis]
        .toSorted(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0))
        .flatMap(([api, { folder, annotations }]) => {
            const command = annotations[COMMAND];
            return used.has(api) && command !== undefined
                ? [{ api, folder, command }]
                : [];
        });
}

/** Runs a declared command in a folder, the way a person types it, and returns its exit status. */
export function runInShell(command: string, cwd: string): number {
    const result = commandRunner.run("sh", ["-c", command], {
        cwd,
        stdio: "inherit",
    });
    return result.status ?? 1;
}

/** Runs each command; the faults name the interface whose provider's test failed. */
export function runContractTests(
    root: string,
    folders: readonly string[],
    run: (command: string, cwd: string) => number = runInShell,
): string[] {
    const faults: string[] = [];
    for (const { api, folder, command } of commandsOf(root, folders)) {
        console.log(`${api}: ${command} (in ${folder})`);
        if (run(command, join(root, folder)) !== 0)
            faults.push(
                `${api}: the contract test of ${folder} failed against its consumers: ${command}`,
            );
    }
    return faults;
}
