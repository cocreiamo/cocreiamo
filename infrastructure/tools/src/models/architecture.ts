// `architecture.toml`: the map of the platform as a typed value. The file is read with the loaders of
// the core and refused with the file and the field when it leaves a node without a group, an edge
// to a node that is not there, or an account or an artefact without a line that says something.
import {
    FileError,
    fieldOf,
    parseTomlText,
} from "../../../../shared/core/src/index.ts";
import { readFileSync } from "node:fs";

export interface Edge {
    readonly from: string;
    readonly to: string;
    readonly what: string;
}

export interface Architecture {
    /** The title of each kind of node, by kind (`unit`, `repo`, ...). */
    readonly groups: Readonly<Record<string, string>>;
    /** The label of each node, by `<kind>:<name>`. */
    readonly nodes: Readonly<Record<string, string>>;
    readonly edges: readonly Edge[];
    readonly accounts: Readonly<Record<string, string>>;
    readonly artefacts: Readonly<Record<string, string>>;
}

function table(
    file: string,
    data: Record<string, unknown>,
    name: string,
): Record<string, string> {
    const value = data[name];
    if (value === undefined) return {};
    if (value === null || typeof value !== "object" || Array.isArray(value))
        throw fieldOf(file)(name, "must be a table");
    for (const [key, text] of Object.entries(value))
        if (typeof text !== "string")
            throw fieldOf(file)(`${name}.${key}`, "must be a string");
    return value as Record<string, string>;
}

/** The typed map of a parsed `architecture.toml`; fails with the file and the field. */
export function architectureOf(file: string, data: unknown): Architecture {
    if (data === null || typeof data !== "object" || Array.isArray(data))
        throw new FileError(file, "", "is not a table");
    const root = data as Record<string, unknown>;
    const field = fieldOf(file);
    const edgesValue = root["edges"];
    if (!Array.isArray(edgesValue))
        throw field("edges", "must be a list of tables");
    const edges = edgesValue.map((edge, index): Edge => {
        const at = `edges[${String(index)}]`;
        const record = edge as Record<string, unknown>;
        for (const key of ["from", "to", "what"])
            if (typeof record[key] !== "string")
                throw field(`${at}.${key}`, "must be a string");
        return {
            from: record["from"] as string,
            to: record["to"] as string,
            what: record["what"] as string,
        };
    });
    return {
        groups: table(file, root, "groups"),
        nodes: table(file, root, "nodes"),
        edges,
        accounts: table(file, root, "accounts"),
        artefacts: table(file, root, "artefacts"),
    };
}

export function loadArchitecture(file: string): Architecture {
    return architectureOf(
        file,
        parseTomlText(file, readFileSync(file, "utf8")),
    );
}

/** The kind of a node: `unit:dns` is a `unit`. */
export const kindOf = (node: string): string => node.split(":")[0] ?? "";

/** What the map leaves wrong in itself: a node of a kind with no group, an edge to a node that is not there. */
export function mapFaults(map: Architecture): string[] {
    const faults: string[] = [];
    for (const node of Object.keys(map.nodes))
        if (!(kindOf(node) in map.groups))
            faults.push(`${node} has a kind with no group`);
    for (const edge of map.edges)
        for (const end of [edge.from, edge.to])
            if (!(end in map.nodes))
                faults.push(`an edge names ${end}, which is no node`);
    return faults;
}
