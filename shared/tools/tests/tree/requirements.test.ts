// The trace, the language, the attributes, the view and the applicability of the requirements
// (requirements/requirements-model.md, rules 11 and 13 to 15). The logic is in src/lib, a function of
// its inputs; each companion feeds it a deliberately wrong input. The `holds` side reads the model of
// the repository, exported by the pilot (tests/helpers/model.ts).
import { commandRunner } from "../../../core/src/process.ts";
import {
    copyFileSync,
    mkdirSync,
    mkdtempSync,
    readFileSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { beforeAll, expect } from "vitest";

import { verifies } from "../../../core/src/testing.ts";
import {
    findings,
    languageFaults,
    readAllow,
    type CheckedEntry,
} from "../../src/lib/language.ts";
import {
    adrNumbers,
    attributeFaults,
    PRIORITIES,
    riskIds,
    run as runTrace,
    sourceFaults,
    STABILITIES,
    STATUSES,
    TYPES,
    verificationFaults,
    workFaults,
    type Marker,
} from "../../../core/src/trace.ts";
import {
    characteristics,
    enumerationValues,
    kebabToCamel,
    namesInDirectory,
    requirementDocs,
    requirementNames,
    sources,
    verifications,
} from "../../../core/src/sysml.ts";
import { describeSource, render, select } from "../../src/lib/view.ts";
import { pair } from "../helpers/pair.ts";
import { MONOREPO, ROOT, model } from "../helpers/model.ts";

// The first build of the model waits on Bazel, which the files that need it share: its own limit, not a test's.
beforeAll(() => void model(), 900_000);
import { readRecords } from "../../../core/src/work.ts";

const BIN = (name: string): string =>
    join(import.meta.dirname, "../../src/bin", `${name}.ts`);
const tool = (name: string, ...args: string[]) =>
    commandRunner.run(process.execPath, [BIN(name), ...args], {
        cwd: ROOT,
        env: { ...process.env, MISE_PROJECT_ROOT: ROOT },
    });
const temp = (): string => mkdtempSync(join(tmpdir(), "req-"));
const set = (...v: string[]): Set<string> => new Set(v);
const map = <T>(entries: Record<string, T>): Map<string, T> =>
    new Map(Object.entries(entries));

// ---- requirementTextAvoidsVagueLanguage -----------------------------------------------

const GOOD = "A tool shall fault a text that a test cannot decide.";
const rules = (text: string): Set<string> =>
    new Set(findings(text).map((f) => f.rule));
const entry = (
    e: CheckedEntry["entry"],
    faults: string[] = [],
): CheckedEntry => ({ entry: e, faults });

verifies(
    "requirementTextAvoidsVagueLanguage",
    () => {
        const allow = readAllow(
            join(ROOT, "requirements", "language-allow.toml"),
        );
        expect(languageFaults(requirementDocs(model()), allow)).toEqual([]);
        expect(findings(GOOD)).toEqual([]);
        const result = tool("language-tool");
        expect(result.status, result.stdout + result.stderr).toBe(0);
    },
    () => {
        const path = join(temp(), "allow.toml");
        expect(readAllow(path)).toEqual([]);
        writeFileSync(
            path,
            '[[allow]]\nrequirement = "a"\nrule = "vague"\nreason = "too short"\n',
        );
        const [short] = readAllow(path);
        expect(short?.faults.length).toBeGreaterThan(0);
        expect(short?.entry.rule).toBe("vague");
        const fast = new Map([["a", "The tool shall be fast."]]);
        expect(languageFaults(fast, readAllow(path)).length).toBeGreaterThan(0);
        writeFileSync(
            path,
            '[[allow]]\nrequirement = "a"\nrule = "nonsense"\nreason = "x y z w"\n',
        );
        expect(readAllow(path)[0]?.faults.length).toBeGreaterThan(0);

        expect(rules("The tool shall be fast.")).toEqual(set("vague"));
        expect(rules("The tool shall run, if possible, daily.")).toEqual(
            set("escape"),
        );
        expect(rules("The tool shall run, as appropriate.")).toEqual(
            set("escape", "vague"),
        );
        expect(rules("The tool shall list the TBD items.")).toEqual(
            set("undetermined"),
        );
        expect(rules("The tool lists the items.")).toEqual(set("no-shall"));
        expect(rules("The tool shall list and shall count the items.")).toEqual(
            set("many-shall"),
        );
        expect(rules("An item shall be listed.")).toEqual(set("passive"));
        expect(rules("An item shall not be deleted.")).toEqual(set("passive"));
        expect(rules("An item shall be listed by the tool.")).toEqual(set());
        expect(rules("The tool shall be a fault on a bad item.")).toEqual(
            set(),
        );
        expect(
            rules("The tool shall read the\n * multi-line\n * text."),
        ).toEqual(set());
        // A whole word only: "customer" holds no vague term.
        expect(rules("The tool shall list a customer.")).toEqual(set());
        expect(languageFaults(fast, []).length).toBeGreaterThan(0);
        const lifted = {
            requirement: "a",
            rule: "vague",
            reason: "The speed is stated by a number held elsewhere",
        };
        expect(languageFaults(fast, [entry(lifted)])).toEqual([]);
        expect(
            languageFaults(fast, [entry({ ...lifted, term: "fast" })]),
        ).toEqual([]);
        expect(
            languageFaults(fast, [entry({ ...lifted, term: "easy" })]).length,
            "wrong term",
        ).toBeGreaterThan(0);
        const good = new Map([["a", GOOD]]);
        expect(
            languageFaults(good, [entry(lifted)]).length,
            "stale entry",
        ).toBeGreaterThan(0);
        expect(
            languageFaults(good, [entry({ ...lifted, requirement: "z" })])
                .length,
        ).toBeGreaterThan(0);
    },
);

// ---- everyRequirementHasSource ---------------------------------------------------------

const DECISION: Marker = {
    kind: "decision",
    decision: "2026-11-28-one-way-doors",
};
const CLAUSE: Marker = {
    kind: "clause",
    standard: "ISO/IEC/IEEE 29148:2018",
    clause: "5.2.5",
};
const sourceOf = (
    found: Record<string, Marker[]>,
    requirements = ["R1"],
    adrs: Set<string> | null = null,
) => sourceFaults(set(...requirements), map(found), adrs);

verifies(
    "everyRequirementHasSource",
    () => {
        const names = new Set([...model().values()].map((e) => e.declaredName));
        for (const n of [
            "Source",
            "Applicability",
            "Example",
            "ApplicabilityKind",
        ])
            expect(names.has(n), n).toBe(true);
        expect(
            sourceFaults(
                new Set(requirementDocs(model()).keys()),
                sources(model()),
            ).faults,
        ).toEqual([]);
        const result = tool("trace-tool");
        expect(result.status, result.stdout + result.stderr).toBe(0);
    },
    () => {
        const none = { faults: [], warnings: [] };
        expect(sourceOf({ R1: [DECISION] })).toEqual(none);
        expect(sourceOf({ R1: [CLAUSE] })).toEqual(none);
        expect(
            sourceOf({ R1: [{ kind: "stakeholder", stakeholder: "SR-12" }] }),
        ).toEqual(none);
        const bad = (found: Record<string, Marker[]>, why: string): void => {
            expect(sourceOf(found).faults.length, why).toBeGreaterThan(0);
        };
        bad({}, "no source");
        bad({ R1: [{ kind: "opinion" }] }, "no such kind");
        bad({ R1: [{ kind: "clause", clause: "5.2.5" }] }, "no standard");
        bad({ R1: [{ ...CLAUSE, clause: "The system shall" }] }, "text");
        for (const number of ["A.2", "A.2.1", "A2", "5.2.5(b)", "6.4.11"])
            expect(
                sourceOf({ R1: [{ ...CLAUSE, clause: number }] }),
                number,
            ).toEqual(none);
        const uuid = "f6f7737f-25a9-4317-8de2-09bf59f29b5b";
        expect(
            sourceOf({ R1: [{ ...CLAUSE, clause: uuid }] }),
            "an activity id",
        ).toEqual(none);
        bad({ R1: [{ ...CLAUSE, clause: uuid.slice(0, -1) }] }, "a cut id");
        for (const number of ["A.", ".2", "AA.2", "A.2.", "A..2"])
            bad({ R1: [{ ...CLAUSE, clause: number }] }, number);
        const adr: Marker = { kind: "adr", adr: "0015" };
        expect(sourceOf({ R1: [adr] })).toEqual(none);
        expect(sourceOf({ R1: [adr] }, ["R1"], set("0015"))).toEqual(none);
        expect(
            sourceOf({ R1: [adr] }, ["R1"], set("0001")).faults.length,
            "no such ADR",
        ).toBeGreaterThan(0);
        bad({ R1: [{ kind: "adr", adr: "15" }] }, "not four digits");
        bad({ R1: [{ kind: "adr" }] }, "no adr");
        bad(
            { R1: [{ ...adr, decision: "2026-11-28-one-way-doors" }] },
            "a field of another kind",
        );
        bad(
            { R1: [{ kind: "decision", decision: "one-way-doors" }] },
            "not an id",
        );
        bad({ R1: [{ kind: "decision" }] }, "no decision");
        bad(
            { R1: [{ ...DECISION, standard: "ISO" }] },
            "a field of another kind",
        );
        bad({ R1: [DECISION], R9: [DECISION] }, "not a requirement");
        const unknown = sourceOf({
            R1: [{ kind: "decision", decision: "unknown" }],
        });
        expect(unknown.faults).toEqual([]);
        expect(unknown.warnings.length).toBeGreaterThan(0);

        const root = temp();
        expect(adrNumbers(root, "docs/adr")).toBeNull();
        const folder = join(root, "docs", "adr");
        mkdirSync(folder, { recursive: true });
        for (const name of ["0015-cache.md", "README.md", "15-short.md"])
            writeFileSync(join(folder, name), "x");
        expect(adrNumbers(root, "docs/adr")).toEqual(set("0015"));
    },
);

// ---- the model directory is a parameter; fixtures exported by the pilot --------------------

const FIXTURE = (source: string): string => `package Fixture {
    private import Traceability::*;
    requirement <'R1'> thing {
        doc /* A thing shall hold. */
        ${source}
    }
}
`;
const FIXTURE_SOURCE =
    '@Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }';
const ADR_SOURCE = '@Source { kind = SourceKind::adr; adr = "0015"; }';

function fixtureModel(source: string): string {
    const directory = join(temp(), "other-model");
    mkdirSync(directory, { recursive: true });
    copyFileSync(
        join(ROOT, "requirements", "traceability.sysml"),
        join(directory, "traceability.sysml"),
    );
    writeFileSync(join(directory, "thing.sysml"), FIXTURE(source));
    return directory;
}

pair(
    "a_source_is_read_from_a_fixture_model",
    () => {
        expect(
            runTrace(MONOREPO === ROOT ? ROOT : ROOT, {
                modelDir: fixtureModel(FIXTURE_SOURCE),
            }),
        ).toBe(0);
    },
    () => {
        expect(runTrace(ROOT, { modelDir: fixtureModel("") })).toBe(1);
        const adrModel = fixtureModel(ADR_SOURCE);
        expect(
            runTrace(ROOT, { modelDir: adrModel, adrDir: "no-such-directory" }),
        ).toBe(0);
        const folder = mkdtempSync(join(ROOT, ".cache-adr-"));
        try {
            writeFileSync(join(folder, "0001-other.md"), "x");
            expect(
                runTrace(ROOT, {
                    modelDir: adrModel,
                    adrDir: folder.slice(ROOT.length + 1),
                }),
            ).toBe(1);
            writeFileSync(join(folder, "0015-cache.md"), "x");
            expect(
                runTrace(ROOT, {
                    modelDir: adrModel,
                    adrDir: folder.slice(ROOT.length + 1),
                }),
            ).toBe(0);
        } finally {
            commandRunner.run("rm", ["-rf", folder]);
        }
    },
);

// ---- everyVerificationNamesRequirement ------------------------------------------------

const NAMES = set("modelValid", "R1");

verifies(
    "everyVerificationNamesRequirement",
    () => {
        expect(
            verificationFaults(
                verifications(model()),
                requirementNames(model()),
            ),
        ).toEqual([]);
    },
    () => {
        expect(verificationFaults(map({ test_a: set("R1") }), NAMES)).toEqual(
            [],
        );
        expect(
            verificationFaults(map({ test_a: set() }), NAMES).length,
        ).toBeGreaterThan(0);
        expect(
            verificationFaults(map({ test_a: set("R9") }), NAMES).length,
        ).toBeGreaterThan(0);
    },
);

// ---- everyWorkItemSatisfiesRequirement ------------------------------------------------

const RECORD = (front: string, type = "work-item"): string => `---
type: ${type}
state: open
owner: enabling
author: enabling / instance-1 (sonnet) from .github
created: "2026-12-03"
${front}
---

# A title

## Description

Text.

## Log

- 2026-12-03T00:00Z opened
`;
const STEM = "2026-12-03-a-title";
const workRecordFaults = (front: string, type?: string) =>
    workFaults([[STEM, RECORD(front, type)]], NAMES);

verifies(
    "everyWorkItemSatisfiesRequirement",
    () => {
        const records = readRecords(MONOREPO).filter(([, text]) =>
            text.includes("\nscope: shared\n"),
        );
        expect(records.length, "no work record").toBeGreaterThan(0);
        expect(workFaults(records, requirementNames(model()))).toEqual([]);
    },
    () => {
        expect(workRecordFaults("satisfies: [modelValid]")).toEqual([]);
        expect(workRecordFaults("satisfies: [modelValid, R1]")).toEqual([]);
        expect(
            workRecordFaults(
                'satisfies: none\nsatisfies-reason: "a platform setting"',
            ),
        ).toEqual([]);
        expect(workRecordFaults("").length).toBeGreaterThan(0);
        expect(workRecordFaults("satisfies: none").length).toBeGreaterThan(0);
        expect(workRecordFaults("satisfies: [gone]").length).toBeGreaterThan(0);
        expect(
            workRecordFaults("satisfies: modelValid").length,
        ).toBeGreaterThan(0);
        expect(workRecordFaults("", "problem-report")).toEqual([]);
    },
);

// ---- requirementsCarryTheirAttributes -------------------------------------------------

const WHY = "Because the founder decided it";
const ATTR: Marker = { type: "quality", rationale: WHY };

verifies(
    "requirementsCarryTheirAttributes",
    () => {
        const names = new Set(requirementDocs(model()).keys());
        const found = characteristics(model());
        expect(
            attributeFaults(names, found, riskIds(ROOT, "risks"), true),
        ).toEqual([]);
        for (const held of found.values())
            for (const fields of held)
                expect(
                    (TYPES as readonly (string | null | undefined)[]).includes(
                        fields["type"],
                    ),
                ).toBe(true);
        const result = tool("trace-tool", "--require-attributes");
        expect(result.status, result.stdout + result.stderr).toBe(0);
        expect(namesInDirectory(ROOT, "no-such-directory")).toEqual(set());
        expect(kebabToCamel("every-requirement-has-source")).toBe(
            "everyRequirementHasSource",
        );
    },
    () => {
        const faults = (
            fields: Marker | null,
            required = false,
            risks: Set<string> | null = null,
        ): string[] =>
            attributeFaults(
                set("r"),
                fields === null ? new Map() : map({ r: [fields] }),
                risks,
                required,
            );
        const bad = (
            fields: Marker,
            why: string,
            required = false,
            risks: Set<string> | null = null,
        ): void => {
            expect(faults(fields, required, risks).length, why).toBeGreaterThan(
                0,
            );
        };
        expect(faults(ATTR, true)).toEqual([]);
        expect(
            faults(null),
            "an old requirement passes without the opt-in",
        ).toEqual([]);
        expect(
            faults(null, true).length,
            "the opt-in needs the attributes",
        ).toBeGreaterThan(0);
        bad({ type: "quality" }, "no rationale", true);
        bad({ rationale: WHY }, "no type", true);
        bad({ ...ATTR, rationale: "Too short" }, "rationale of two words");
        bad({ ...ATTR, type: "wish" }, "no such type");
        for (const [name, values] of [
            ["type", TYPES],
            ["priority", PRIORITIES],
            ["stability", STABILITIES],
            ["status", STATUSES],
        ] as const) {
            for (const value of values)
                expect(
                    faults({ ...ATTR, [name]: value }),
                    `${name} ${value}`,
                ).toEqual([]);
            bad({ ...ATTR, [name]: "nonsense" }, `no such ${name}`);
        }
        bad({ ...ATTR, risk: "Risk 1" }, "not an id");
        expect(
            faults({ ...ATTR, risk: "leaked-key" }),
            "nothing to look in",
        ).toEqual([]);
        expect(
            faults({ ...ATTR, risk: "leaked-key" }, false, set("leaked-key")),
        ).toEqual([]);
        bad(
            { ...ATTR, risk: "leaked-key" },
            "no such record",
            false,
            set("other"),
        );
        expect(
            attributeFaults(set("r"), map({ r: [ATTR], x: [ATTR] })).length,
            "not a requirement",
        ).toBeGreaterThan(0);
        expect(
            attributeFaults(set("r"), map({ r: [ATTR, ATTR] })).length,
            "two markers",
        ).toBeGreaterThan(0);
        const root = temp();
        expect(riskIds(root, "risks")).toBeNull();
        mkdirSync(join(root, "risks"));
        writeFileSync(join(root, "risks", "README.md"), "x");
        writeFileSync(join(root, "risks", "leaked-key.md"), "x");
        expect(riskIds(root, "risks")).toEqual(set("leaked-key"));
        const stakeholder = join(temp(), "model", "stakeholder");
        mkdirSync(stakeholder, { recursive: true });
        writeFileSync(
            join(stakeholder, "assumptions-fit-one-person.sysml"),
            "x",
        );
        expect(
            namesInDirectory(
                join(stakeholder, "..", ".."),
                "model/stakeholder",
            ),
        ).toEqual(set("assumptionsFitOnePerson"));
    },
);

// ---- requirementViewIsGeneratedFromTheModel -------------------------------------------

verifies(
    "requirementViewIsGeneratedFromTheModel",
    () => {
        const out = join(temp(), "view.md");
        const result = tool("view-tool", "--output", out);
        expect(result.status, result.stdout + result.stderr).toBe(0);
        const text = readFileSync(out, "utf8");
        expect(
            text.startsWith("# System requirements specification (view)"),
        ).toBe(true);
        for (const name of requirementDocs(model()).keys())
            expect(text).toContain(`### ${name}`);
        expect(text).toContain("- Rationale:");
        expect(text).toContain("- Verified by:");
        expect(
            render("T", new Map(), new Map(), new Map(), new Map()).startsWith(
                "# T",
            ),
        ).toBe(true);
    },
    () => {
        const docs = new Map([
            ["a", "A tool shall work."],
            ["b", "A tool shall rest."],
            ["c", "x shall y."],
        ]);
        const text = render(
            "T",
            docs,
            map<Marker[]>({
                a: [{ kind: "decision", decision: "2026-01-01-x" }],
            }),
            map<Marker[]>({
                a: [{ type: "quality", rationale: WHY, priority: "essential" }],
                b: [{ type: "functional" }],
            }),
            map({ test_a: set("a") }),
        );
        expect(text.indexOf("Functional requirements")).toBeLessThan(
            text.indexOf("Quality requirements"),
        );
        expect(text.indexOf("Quality requirements")).toBeLessThan(
            text.indexOf("no type"),
        );
        expect(text).toContain("- Sources: decision 2026-01-01-x");
        expect(text).toContain("- Verified by: test_a");
        expect(text).toContain("- Priority: essential");
        expect(text.split("no type")[1]).toContain("### c");
        expect(select(docs, set("a"), "strs")).toEqual(
            new Map([["a", "A tool shall work."]]),
        );
        expect(new Set(select(docs, set("a"), "syrs").keys())).toEqual(
            set("b", "c"),
        );
        expect(
            describeSource({ kind: "clause", standard: "S", clause: "1.2" }),
        ).toBe("S clause 1.2");
    },
);

// ---- applicabilityKindsAreFour ---------------------------------------------------------

verifies(
    "applicabilityKindsAreFour",
    () => {
        expect(enumerationValues(model(), "ApplicabilityKind")).toEqual(
            set("applies", "tailored", "notApplicable", "toDecide"),
        );
        expect(enumerationValues(model(), "RequirementType")).toEqual(
            new Set(TYPES),
        );
        expect(enumerationValues(model(), "Priority")).toEqual(
            new Set(PRIORITIES),
        );
        expect(enumerationValues(model(), "Stability")).toEqual(
            new Set(STABILITIES),
        );
        expect(enumerationValues(model(), "RequirementStatus")).toEqual(
            new Set(STATUSES),
        );
    },
    () => {
        expect(enumerationValues(new Map(), "ApplicabilityKind")).toBeNull();
        expect(sources(new Map())).toEqual(new Map());
    },
);
