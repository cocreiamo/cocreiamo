// The map of the platform and the inventory of production, both printed from architecture.toml, and
// the faults the map is refused for: a unit, a protected repository or a handed credential it leaves out.
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";

import { parseTomlText } from "../../../../shared/core/src/index.ts";

export interface Edge {
    readonly from: string;
    readonly to: string;
    readonly what: string;
}

export interface Chart {
    readonly groups: Readonly<Record<string, string>>;
    readonly nodes: Readonly<Record<string, string>>;
    readonly edges: readonly Edge[];
    readonly accounts: Readonly<Record<string, string>>;
    readonly artefacts: Readonly<Record<string, string>>;
}

export const INVENTORY_KINDS = ["unit", "edge", "host", "repo"] as const;

export function readChart(infrastructure: string): Chart {
    const file = join(infrastructure, "architecture.toml");
    const parsed = parseTomlText(
        file,
        readFileSync(file, "utf8"),
    ) as Partial<Chart>;
    return {
        groups: parsed.groups ?? {},
        nodes: parsed.nodes ?? {},
        edges: parsed.edges ?? [],
        accounts: parsed.accounts ?? {},
        artefacts: parsed.artefacts ?? {},
    };
}

function* walk(directory: string): Generator<string> {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        if (entry.name === ".cache" || entry.name === "node_modules") continue;
        const path = join(directory, entry.name);
        if (entry.isDirectory()) yield* walk(path);
        else yield path;
    }
}

/** The units of the folder; the cells are one, whoever the tenants are. */
export function unitsOf(infrastructure: string): string[] {
    const found = new Set<string>();
    for (const entry of readdirSync(infrastructure, { withFileTypes: true })) {
        if (
            entry.isDirectory() &&
            existsSync(join(infrastructure, entry.name, "terragrunt.hcl"))
        )
            found.add(entry.name);
    }
    const cells = join(infrastructure, "cells");
    if (
        existsSync(cells) &&
        statSync(cells).isDirectory() &&
        [...walk(cells)].some((file) => file.endsWith("/terragrunt.hcl"))
    )
        found.add("cells");
    return [...found].toSorted();
}

export function protectedRepositories(infrastructure: string): string[] {
    const rules = readFileSync(
        join(infrastructure, "source-control/rules.tf"),
        "utf8",
    );
    return [
        ...new Set(
            [...rules.matchAll(/repository\s*=\s*"([^"]+)"/g)].map(
                (m) => m[1] ?? "",
            ),
        ),
    ].toSorted();
}

export function handedRepositories(infrastructure: string): string[] {
    const lines = readFileSync(
        join(infrastructure, "secrets/handovers"),
        "utf8",
    ).split("\n");
    return [
        ...new Set(
            lines
                .filter((line) => line.trim() !== "" && !line.startsWith("#"))
                .map((line) => line.trim().split(/\s+/)[1] ?? ""),
        ),
    ].toSorted();
}

/** What the map leaves out of what the repository holds, and edges to nowhere. */
export function mapFaults(
    chart: Chart,
    units: readonly string[],
    repositories: readonly string[],
    handed: readonly string[],
): string[] {
    const { nodes, edges } = chart;
    const faults: string[] = [];
    for (const unit of units)
        if (!(`unit:${unit}` in nodes))
            faults.push(`unit ${unit} is not on the map`);
    for (const name of repositories)
        if (!(`repo:${name}` in nodes))
            faults.push(`repository ${name} is not on the map`);
    for (const edge of edges)
        for (const end of [edge.from, edge.to])
            if (!(end in nodes))
                faults.push(`an edge names ${end}, which is no node`);
    const given = new Set(
        edges
            .filter(
                (e) =>
                    e.from === "repo:infrastructure" &&
                    e.what.includes("hands"),
            )
            .map((e) => e.to),
    );
    for (const name of handed)
        if (!given.has(`repo:${name}`))
            faults.push(`the key handed to ${name} is not on the map`);
    for (const node of Object.keys(nodes))
        if (!((node.split(":")[0] ?? "") in chart.groups))
            faults.push(`${node} has a kind with no group`);
    return faults;
}

/** What the inventory leaves empty: no component, no account, no artefact, or a line that says nothing. */
export function inventoryFaults(chart: Chart): string[] {
    const faults: string[] = [];
    for (const table of ["accounts", "artefacts"] as const) {
        const entries = chart[table];
        if (Object.keys(entries).length === 0)
            faults.push(`architecture.toml lists no ${table}`);
        for (const [name, text] of Object.entries(entries))
            if (text.split(/\s+/).filter(Boolean).length < 4)
                faults.push(`${table}: ${name} has fewer than four words`);
    }
    const kinds: readonly string[] = INVENTORY_KINDS;
    if (
        !Object.keys(chart.nodes).some((node) =>
            kinds.includes(node.split(":")[0] ?? ""),
        )
    )
        faults.push("architecture.toml lists no component");
    return faults;
}

const ident = (node: string): string =>
    node.toLowerCase().replace(/[^a-z0-9]/g, "_");

export function renderMap(chart: Chart): string {
    const lines = [
        "<!-- Printed by `mise run inventory:show` from architecture.toml. -->",
        "",
        "# The map of the platform",
        "",
        "What exists and what each thing gives to another. A tenant never",
        "appears by name. The map is refused when it leaves out a unit, a",
        "protected repository or a credential the pipeline hands over.",
        "",
        "```mermaid",
        "flowchart LR",
    ];
    for (const [kind, title] of Object.entries(chart.groups)) {
        lines.push(`    subgraph ${kind}["${title}"]`);
        for (const [node, label] of Object.entries(chart.nodes))
            if (node.startsWith(`${kind}:`))
                lines.push(`        ${ident(node)}["${label}"]`);
        lines.push("    end");
    }
    for (const edge of chart.edges)
        lines.push(
            `    ${ident(edge.from)} -->|"${edge.what}"| ${ident(edge.to)}`,
        );
    lines.push("```", "");
    return lines.join("\n");
}

export function renderInventory(chart: Chart): string {
    const lines = [
        "<!-- Printed by `mise run inventory:show` from architecture.toml. -->",
        "",
        "# The inventory of production",
        "",
        "What production is made of, by kind: components, artefacts and accounts. An account is a kind of",
        "account, never its identifier or a person; a tenant never appears by name.",
        "",
        "## Components",
        "",
        "| Kind | Name | What it is |",
        "| ---- | ---- | ---------- |",
    ];
    for (const kind of INVENTORY_KINDS)
        for (const [node, label] of Object.entries(chart.nodes))
            if (node.startsWith(`${kind}:`))
                lines.push(
                    `| ${chart.groups[kind] ?? ""} | \`${node.split(":")[1] ?? ""}\` | ${label} |`,
                );
    for (const [title, table] of [
        ["Artefacts", "artefacts"],
        ["Accounts", "accounts"],
    ] as const) {
        lines.push(
            "",
            `## ${title}`,
            "",
            "| Name | What it is |",
            "| ---- | ---------- |",
        );
        for (const [name, text] of Object.entries(chart[table]))
            lines.push(`| \`${name}\` | ${text} |`);
    }
    lines.push("");
    return lines.join("\n");
}
