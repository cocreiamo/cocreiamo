// The names of the repository and the register of their classes. The logic is in
// src/lib/naming-check.ts, a function of its inputs; each companion test feeds it a deliberately
// wrong input.
import { spawnSync } from "../../core/src/process.ts";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

import {
    asClass,
    checkNames,
    checkRepository,
    mergeRegisters,
    type NamingClass,
    type RawTable,
    ratchetFaults,
    readRegister,
    registerFaults,
} from "../src/lib/naming-check.ts";
import { verifies } from "../../core/src/testing.ts";
import { scratch, scratchRepo, write } from "./helpers/scratch-repo.ts";

const SHARED = resolve(import.meta.dirname, "../..");
const REGISTER = join(SHARED, "standards", "naming.toml");
const ENTRY = join(SHARED, "tools/src/bin/naming-check.ts");

const GOOD: NamingClass = {
    check: "static",
    counter_example: "Bad_Name",
    discover: "glob:things/*",
    example: "good-name",
    grammar: "<word>[-<word>...]",
    max_length: 20,
    owner: "platform",
    pattern: "^[a-z]+(-[a-z]+)*$",
    scope: "organization",
};

function own(changes: RawTable = {}): RawTable {
    return { ...GOOD, scope: "repository", owner: "anima", ...changes };
}

/** The faults of a register of one class `a-class` that is GOOD with these changes. */
function faultsOf(changes: RawTable): string[] {
    return registerFaults(
        { "a-class": { ...GOOD, ...changes } },
        [],
        "organization",
    );
}

// ---- R28: the register is well formed -------------------------------------------------

test("test_R28_naming_register_well_formed", () => {
    const { classes, pending } = readRegister(REGISTER);
    expect(
        Object.keys(classes).length,
        "the register declares no class",
    ).toBeGreaterThan(0);
    expect(registerFaults(classes, pending, "organization")).toEqual([]);
    const names = new RegExp(String(classes["image-name"]?.["pattern"]));
    for (const good of [
        "cocreiamo/anima",
        "cocreiamo/anima-build/engine",
        "cocreiamo/anima-mirror/alpine",
    ])
        expect(names.test(good), good).toBe(true);
    expect(names.test("cocreiamo/anima/engine")).toBe(false);
    const tags = new RegExp(String(classes["image-tag"]?.["pattern"]));
    expect(tags.test("key-0123456789abcdef") && tags.test("0.0.1")).toBe(true);
    expect(tags.test("0123456789ab") || tags.test("key-0123")).toBe(false);
});

test("test_R28_naming_register_well_formed_detects_violation", () => {
    const ok = { "a-class": GOOD, "b-class": GOOD };
    expect(registerFaults(ok, [], "organization")).toEqual([]);
    const legacy = { legacy_pattern: "^x$", legacy_end: "until revoked" };
    expect(faultsOf(legacy)).not.toEqual([]);
    expect(faultsOf({ ...legacy, legacy_max: 2 })).toEqual([]);
    expect(faultsOf({ accepted_names: ["NAME"] })).not.toEqual([]);
    expect(
        registerFaults(
            { "a-class": { legacy_max: 3 } },
            [],
            "repository",
            "naming.toml",
            ["a-class"],
        ),
    ).toEqual([]);
    expect(
        registerFaults(
            { "a-class": { pattern: "^.*$" } },
            [],
            "repository",
            "naming.toml",
            ["a-class"],
        ),
    ).not.toEqual([]);
    expect(
        registerFaults(
            { "b-class": GOOD, "a-class": GOOD },
            [],
            "organization",
        ),
    ).not.toEqual([]);
    expect(faultsOf({ pattern: "^x$" })).not.toEqual([]);
    expect(faultsOf({ counter_example: "ab" })).not.toEqual([]);
    expect(faultsOf({ pattern: "[a-z]+" })).not.toEqual([]);
    expect(faultsOf({ pattern: "^(" })).not.toEqual([]);
    expect(faultsOf({ owner: "someone" })).not.toEqual([]);
    expect(faultsOf({ max_length: 3 })).not.toEqual([]);
    expect(faultsOf({ discover: "nowhere" })).not.toEqual([]);
    expect(faultsOf({ check: "live" })).not.toEqual([]);
    expect(faultsOf({ legacy_end: "soon" })).not.toEqual([]);
    expect(registerFaults({ A_Class: GOOD }, [], "organization")).not.toEqual(
        [],
    );
    expect(faultsOf({ extra: 1 })).not.toEqual([]);
    const { grammar: _grammar, ...without } = GOOD;
    expect(
        registerFaults({ "a-class": without }, [], "organization"),
    ).not.toEqual([]);
    expect(
        registerFaults(
            { "a-class": GOOD },
            [{ class: "a-class" }],
            "organization",
        ),
    ).not.toEqual([]);
});

// ---- R29: every name belongs to its class ----------------------------------------------

test("test_R29_every_name_belongs_to_its_class", () => {
    const { faults, counts } = checkRepository(SHARED, REGISTER);
    expect(faults).toEqual([]);
    expect(
        Object.values(counts).some((count) => count.members > 0),
        "no name was found",
    ).toBe(true);
});

test("test_R29_every_name_belongs_to_its_class_detects_violation", () => {
    const classes = {
        thing: GOOD,
        other: { ...GOOD, discover: "glob:others/*" },
    };
    const found = {
        thing: [
            { name: "good-name", where: "things/good-name" },
            { name: "Bad_Name", where: "things/Bad_Name" },
        ],
    };
    const first = checkNames(classes, found);
    expect(first.counts["thing"]?.members).toBe(2);
    expect(first.faults).toHaveLength(1);
    expect(first.faults[0]).toContain("Bad_Name");
    expect(first.faults[0]).toContain("rename it");
    const long = { thing: [{ name: "a".repeat(21), where: "things/long" }] };
    expect(checkNames(classes, long).faults).not.toEqual([]);
    // Two classes that share their members: a name that fits neither is in no class.
    const shared = {
        one: GOOD,
        two: {
            ...GOOD,
            pattern: "^[0-9]+$",
            example: "12",
            counter_example: "x",
        },
    };
    const members = {
        one: [
            { name: "12", where: "w" },
            { name: "Zed", where: "w" },
        ],
    };
    const both = checkNames(shared, members).faults;
    expect(both).toHaveLength(1);
    expect(both[0]).toContain("declare its class");
    // A legacy form is counted, not refused.
    const legacy = {
        thing: {
            ...GOOD,
            legacy_pattern: "^OLD[0-9]+$",
            legacy_end: "until revoked",
        },
    };
    const counted = checkNames(legacy, {
        thing: [{ name: "OLD12", where: "w" }],
    });
    expect(counted.faults).toEqual([]);
    expect(counted.counts["thing"]?.legacy).toBe(1);
    // The legacy count is a ratchet: over the maximum, or under it in files, fails.
    const limited = { thing: { ...legacy.thing, legacy_max: 1 } };
    expect(ratchetFaults(limited, counted.counts, false)).toEqual([]);
    expect(
        ratchetFaults(
            { thing: { ...limited.thing, legacy_max: 0 } },
            counted.counts,
            false,
        ),
    ).not.toEqual([]);
    expect(
        ratchetFaults(
            { thing: { ...limited.thing, legacy_max: 2 } },
            counted.counts,
            false,
        ),
    ).not.toEqual([]);
    // A name that a tool fixes, listed with its consumer, is accepted.
    const fixed = {
        thing: { ...GOOD, accepted_names: ["TOKEN_X: a provider"] },
    };
    expect(
        checkNames(fixed, { thing: [{ name: "TOKEN_X", where: "w" }] }).faults,
    ).toEqual([]);
    expect(
        checkNames(fixed, { thing: [{ name: "TOKEN_Y", where: "w" }] }).faults,
    ).not.toEqual([]);
    // Through the entry, on a repository with a wrongly named file.
    const repo = scratchRepo();
    write(repo, "skills/Wrong_Name/SKILL.md", "x\n");
    // What git ignores is not the repository's own: its names are not checked.
    write(repo, ".gitignore", "dist/\n");
    write(repo, "dist/skills/Ignored_Name/SKILL.md", "x\n");
    const result = spawnSync(process.execPath, [ENTRY, "--root", repo], {
        encoding: "utf8",
    });
    expect(result.status).not.toBe(0);
    expect(result.stdout).toContain("skills/Wrong_Name");
    expect(result.stdout).toContain("rename it");
    expect(result.stdout).not.toContain("Ignored_Name");
});

// ---- R30: a repository's register merges with the organization's ------------------------

test("test_R30_repository_registers_merge_with_the_organizations", () => {
    const { classes } = readRegister(REGISTER);
    let result = mergeRegisters(classes, { mine: own() });
    expect(result.faults).toEqual([]);
    expect(Object.keys(result.merged)).toContain("mine");
    expect(Object.keys(result.merged)).toEqual(
        Object.keys(result.merged).toSorted(),
    );
    result = mergeRegisters(classes, {
        skill: { legacy_pattern: "^OLD$", legacy_end: "until revoked" },
    });
    expect(result.faults).toEqual([]);
    expect(result.merged["skill"]?.["legacy_pattern"]).toBe("^OLD$");
    expect(result.merged["skill"]?.["pattern"]).toBe(
        classes["skill"]?.["pattern"],
    );
    result = mergeRegisters(classes, { test: { legacy_max: 310 } });
    expect(result.faults).toEqual([]);
    expect(result.merged["test"]?.["legacy_max"]).toBe(310);
    expect(result.merged["test"]?.["legacy_pattern"]).toBe(
        classes["test"]?.["legacy_pattern"],
    );
});

test("test_R30_repository_registers_merge_with_the_organizations_detects_violation", () => {
    const classes = { thing: GOOD };
    expect(
        mergeRegisters(classes, { thing: { pattern: "^.*$" } }).faults,
    ).not.toEqual([]);
    expect(
        mergeRegisters(classes, { thing: { legacy_pattern: "^x$" } }).faults,
    ).toEqual([]);
    // A repository's own class with no member is not a class.
    const directory = scratch();
    const register = join(directory, "organization.toml");
    write(
        directory,
        "organization.toml",
        '[thing]\ndiscover = "glob:things/*"\ngrammar = "g"\npattern = "^[a-z]+$"\n' +
            'example = "ab"\ncounter_example = "A"\nmax_length = 9\nowner = "platform"\n' +
            'scope = "organization"\ncheck = "static"\n',
    );
    const repository = scratchRepo();
    write(
        repository,
        "naming.toml",
        '[mine]\ndiscover = "glob:mine/*"\ngrammar = "g"\npattern = "^[a-z]+$"\n' +
            'example = "ab"\ncounter_example = "A"\nmax_length = 9\nowner = "anima"\n' +
            'scope = "repository"\ncheck = "static"\n',
    );
    const empty = checkRepository(repository, register);
    expect(empty.faults[0]).toContain("no member");
    write(repository, "mine/ab", "x\n");
    expect(checkRepository(repository, register).faults).toEqual([]);
});

test("a table that passed its faults is a typed class", () => {
    expect(asClass("a-class", { ...GOOD, legacy_max: 2 }).legacy_max).toBe(2);
    expect(() => asClass("a-class", { ...GOOD, max_length: "x" })).toThrow(
        /max_length/,
    );
});

// ---- The shape of a name tells its kind ------------------------------------------------

const SHAPES = [
    "domain-command",
    "domain-event",
    "domain-query",
    "provider-function",
    "reader-function",
];

/** A repository with one command, query, event, provider and reader, named by these words. */
function shapes(names: {
    command: string;
    query: string;
    event: string;
    provider: string;
    reader: string;
}): string {
    const repository = scratchRepo();
    const context = "src/contexts/listings";
    write(
        repository,
        `${context}/commands/one.ts`,
        `export interface ${names.command} {\n    readonly id: string;\n}\n`,
    );
    write(
        repository,
        `${context}/queries/one.ts`,
        `export type ${names.query} = { readonly text: string };\n`,
    );
    write(
        repository,
        `${context}/events/one.ts`,
        `export class ${names.event} {}\n`,
    );
    write(
        repository,
        "src/locale.ts",
        `export function ${names.provider}(locale: string): EnvironmentProviders {\n    return makeEnvironmentProviders([{ provide: LOCALE, useValue: locale }]);\n}\n\n` +
            `export function ${names.reader}(): string {\n    return inject(LOCALE);\n}\n`,
    );
    return repository;
}

function shapeFaults(repository: string): string[] {
    return checkRepository(repository, REGISTER).faults.filter((fault) =>
        fault.startsWith("src/"),
    );
}

verifies(
    "theShapeOfANameTellsItsKind",
    () => {
        const { classes } = readRegister(REGISTER);
        for (const name of SHAPES) expect(Object.keys(classes)).toContain(name);
        const repository = shapes({
            command: "PublishListing",
            query: "ListListings",
            event: "ListingPublished",
            provider: "provideLocale",
            reader: "injectLocale",
        });
        const report = checkRepository(repository, REGISTER);
        for (const name of SHAPES)
            expect(report.counts[name]?.members, name).toBe(1);
        expect(shapeFaults(repository)).toEqual([]);
    },
    () => {
        const repository = shapes({
            command: "ListingPublished",
            query: "ListingsQuery",
            event: "PublishListing",
            provider: "speakItalian",
            reader: "currentLocale",
        });
        const faults = shapeFaults(repository).join("\n");
        for (const name of [
            "ListingPublished",
            "ListingsQuery",
            "PublishListing",
            "speakItalian",
            "currentLocale",
        ])
            expect(faults, name).toContain(name);
        const report = checkRepository(repository, REGISTER);
        for (const name of SHAPES)
            expect(report.counts[name]?.faults, name).toBe(1);
    },
);
