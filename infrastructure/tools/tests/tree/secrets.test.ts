// No name of a tenant in clear, no secret in clear. The structure of the encrypted files is read as
// sops leaves it (the keys in clear, the values encrypted); nothing here decrypts a file.
import { commandRunner } from "../../../../shared/core/src/process.ts";
import { mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { expect, test } from "vitest";

import { parseYamlText } from "../../../../shared/core/src/index.ts";
import {
    clientCountsInText,
    codenameFaults,
    encryptedFaults,
    namesInClear,
    ruleFaults,
    type Rule,
} from "../../src/repository/secrets.ts";
import { holds, rejects, specOf } from "../support.ts";
import {
    INFRASTRUCTURE,
    MONOREPO,
    read,
    repositoryTexts,
    run,
    throwaway,
} from "./support.ts";

const yaml = (name: string): Record<string, unknown> =>
    parseYamlText(name, read(join(INFRASTRUCTURE, name))) as Record<
        string,
        unknown
    >;
const rules = (yaml(".sops.yaml")["creation_rules"] ?? []) as Rule[];
const tenants = yaml("tenants.enc.yaml");

const noName = specOf({
    check: (input: { rules: Rule[]; tenants: Record<string, unknown> }) => [
        ...ruleFaults(input.rules),
        ...codenameFaults(input.tenants),
        ...encryptedFaults("tenants.enc.yaml", input.tenants, input.rules),
    ],
    conforming: { rules, tenants },
    violating: [
        {
            input: {
                rules: [
                    ...rules,
                    { path_regex: "x", age: "a key held by a person" },
                ],
                tenants,
            },
            violations: [
                `a rule has fields other than a path and a key of the key service: ${JSON.stringify({ path_regex: "x", age: "a key held by a person" })}`,
            ],
        },
        {
            input: { rules, tenants: { sops: tenants["sops"] } },
            violations: "any" as const,
        },
        {
            input: { rules, tenants: { ...tenants, "A Real Name": {} } },
            violations: ["A Real Name is not a codename"],
        },
    ],
});
test("test_no_client_name_in_clear", holds(noName));
test("test_no_client_name_in_clear_detects_violation", () => {
    rejects(noName)();
    const codename = Object.keys(tenants).find((name) => name !== "sops") ?? "";
    expect(
        encryptedFaults(
            "tenants.enc.yaml",
            { ...tenants, [codename]: { name: "in clear" } },
            rules,
        ),
    ).toEqual(["tenants.enc.yaml: a value in clear"]);
    expect(
        namesInClear(["Example Tenant", "Cocreiamo itself"], {
            "a.md": "for example tenant only",
            "b.md": "of cocreiamo itself",
        }),
    ).toEqual({ "a.md": 1 });
    const count = (...words: string[]): string => words.join(" ");
    expect(
        clientCountsInText({
            "a.md": `status pages for ${count("the", "two", "client sites")}`,
            "b.md": `«al momento ho ${count("2", "clienti")}»`,
            "c.md": `${count("both", "clients")} run WordPress`,
            "d.md": "a page for each of the client sites",
        }),
    ).toEqual({ "a.md": 1, "b.md": 1, "c.md": 1 });
});

const encrypted = Object.keys(repositoryTexts())
    .filter((name) => name.endsWith(".enc.yaml"))
    .toSorted();
const content = (name: string): Record<string, unknown> => yaml(name);

const noSecret = specOf({
    check: (files: Record<string, Record<string, unknown>>) =>
        Object.entries(files).flatMap(([name, body]) =>
            encryptedFaults(name, body, rules),
        ),
    conforming: Object.fromEntries(
        encrypted.map((name) => [name, content(name)]),
    ),
    violating: [
        {
            input: { "somewhere/else.enc.yaml": content(encrypted[0] ?? "") },
            violations: ["somewhere/else.enc.yaml: no rule gives it a key"],
        },
        {
            input: {
                [encrypted[0] ?? ""]: {
                    ...content(encrypted[0] ?? ""),
                    added: "in clear",
                },
            },
            violations: [`${encrypted[0] ?? ""}: a value in clear`],
        },
        {
            input: {
                [encrypted[0] ?? ""]: {
                    ...content(encrypted[0] ?? ""),
                    sops: {
                        ...(content(encrypted[0] ?? "")["sops"] as object),
                        age: [{ recipient: "a key held by a person" }],
                    },
                },
            },
            violations: [`${encrypted[0] ?? ""}: also encrypted with age`],
        },
        {
            input: {
                [encrypted[0] ?? ""]: {
                    ...content(encrypted[0] ?? ""),
                    sops: {
                        ...(content(encrypted[0] ?? "")["sops"] as object),
                        gcp_kms: [{ resource_id: "another key" }],
                    },
                },
            },
            violations: [
                `${encrypted[0] ?? ""}: not encrypted with the key of its rule alone`,
            ],
        },
    ],
});

const scan = (root: string) =>
    run(
        "gitleaks",
        [
            "git",
            "--no-banner",
            "--redact",
            "--config",
            join(MONOREPO, ".gitleaks.toml"),
        ],
        root,
    );

test("test_no_secret_in_clear_in_repository", () => {
    expect(encrypted.length).toBeGreaterThan(0);
    holds(noSecret)();
    const result = scan(INFRASTRUCTURE);
    expect(result.status, result.output).toBe(0);
});

test("test_no_secret_in_clear_in_repository_detects_violation", () => {
    rejects(noSecret)();
    // A made-up key, put together here so that this file holds none.
    const directory = mkdtempSync(join(tmpdir(), "gitleaks-"));
    const git = throwaway(directory);
    const body = Array(4)
        .fill(
            "MIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQC7VJTUt9Us8cKj",
        )
        .join("\n");
    writeFileSync(
        join(directory, "key.pem"),
        `-----BEGIN ${"PRIVATE"} KEY-----\n${body}\n-----END ${"PRIVATE"} KEY-----\n`,
    );
    for (const step of [
        ["add", "-A"],
        ["commit", "-q", "-m", "x"],
    ]) {
        const result = commandRunner.run("git", [...git, ...step], {
            cwd: directory,
        });
        if (result.status !== 0)
            throw new Error(`git ${step.join(" ")} failed: ${result.stderr}`);
    }
    expect(scan(directory).status).not.toBe(0);
    rmSync(directory, { recursive: true, force: true });
});
