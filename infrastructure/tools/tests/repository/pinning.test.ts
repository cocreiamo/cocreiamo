import { readdirSync } from "node:fs";
import { join, relative } from "node:path";

import {
    pinningFaults,
    type Container,
    type LockedTool,
    type Pinned,
} from "../../src/repository/pinning.ts";
import { test } from "vitest";

import { holds, rejects, specOf } from "../support.ts";
import {
    filesUnder,
    INFRASTRUCTURE,
    MONOREPO,
    read,
    toml,
} from "../tree/support.ts";

const stringTools = (value: unknown): Record<string, string> =>
    Object.fromEntries(
        Object.entries(value as Record<string, unknown>).map(([k, v]) => [
            k,
            typeof v === "string"
                ? v
                : String((v as { version?: unknown }).version),
        ]),
    );

function units(): Pinned["units"] {
    const found: Record<string, [Record<string, string>, string | undefined]> =
        {};
    for (const file of filesUnder(INFRASTRUCTURE).filter((f) =>
        f.endsWith(".tf"),
    )) {
        const directory = join(file, "..");
        const lockFile = join(directory, ".terraform.lock.hcl");
        const lock = filesUnder(directory, [
            ".cache",
            "node_modules",
            ".git",
        ]).includes(lockFile)
            ? read(lockFile)
            : undefined;
        const entry = (found[relative(INFRASTRUCTURE, directory)] ??= [
            {},
            lock,
        ]);
        entry[0][file.slice(directory.length + 1)] = read(file);
    }
    return found;
}

const workflows = (): Record<string, string> =>
    Object.fromEntries(
        readdirSync(join(MONOREPO, ".github", "workflows"))
            .filter((f) => f.endsWith(".yml"))
            .map((f) => [f, read(join(MONOREPO, ".github", "workflows", f))]),
    );

const pinned = (): Pinned => ({
    tools: stringTools(toml(join(INFRASTRUCTURE, "mise.toml"))["tools"]),
    locked: toml(join(INFRASTRUCTURE, "mise.lock"))["tools"] as Record<
        string,
        LockedTool[]
    >,
    workflows: workflows(),
    container: JSON.parse(
        read(join(MONOREPO, ".devcontainer", "devcontainer.json")),
    ) as Container,
    units: units(),
    opentofu:
        stringTools(toml(join(INFRASTRUCTURE, "mise.toml"))["tools"])[
            "opentofu"
        ] ?? "",
});

const good = pinned();
const firstTool = Object.keys(good.tools)[0] ?? "";
const withLock = Object.entries(good.units).find(
    ([, [, lock]]) => lock !== undefined,
);
const [lockedName, [lockedFiles]] = withLock ?? ["", [{}, undefined]];

const spec = specOf({
    check: pinningFaults,
    conforming: good,
    violating: [
        {
            input: { ...good, tools: { ...good.tools, [firstTool]: "latest" } },
            violations: [
                `${firstTool} = latest: not an exact version`,
                `${firstTool} latest is not in the lock file`,
            ],
        },
        {
            input: {
                ...good,
                units: {
                    ...good.units,
                    [lockedName]: [lockedFiles, undefined],
                },
            },
            violations: [`${lockedName}: no lock file`],
        },
        {
            input: { ...good, opentofu: "0.0.0" },
            violations: Object.entries(good.units).flatMap(([name, [files]]) =>
                Object.entries(files).flatMap(([file, text]) =>
                    [...text.matchAll(/required_version\s*=\s*"([^"]*)"/g)].map(
                        (m) =>
                            `${name}/${file}: requires OpenTofu ${m[1] ?? ""}, the repository pins 0.0.0`,
                    ),
                ),
            ),
        },
    ],
});

test("test_every_dependency_pinned", holds(spec));
test("test_every_dependency_pinned_detects_violation", rejects(spec));
