// The requirements as a set: concerns, assumptions, records of verifications that are no test,
// duplicates, thresholds and the baseline (requirements/requirements-model.md, rules 16 to 21). The
// logic is in src/lib/set-tool.ts, a function of its inputs; each companion test feeds it a
// deliberately wrong input. The `holds` side reads the model of the repository.
import { commandRunner } from "../../../core/src/process.ts";
import {
    existsSync,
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
    assumptions,
    characteristics,
    concerns,
    framedConcerns,
    requirementDocs,
    thresholds,
    verificationMethods,
    verifications,
    type Assumption,
    type Concern,
    type Quantity,
} from "../../../core/src/sysml.ts";
import * as st from "../../src/lib/set-tool.ts";
import { MONOREPO, ROOT, model } from "../helpers/model.ts";

// The first build of the model waits on Bazel, which the files that need it share: its own limit, not a test's.
beforeAll(() => void model(), 900_000);

const TODAY = new Date("2026-12-06T00:00:00Z");
const WORDS = "The founder wants this to hold";
const ONE = new Map<string, Concern>([
    ["c", { doc: WORDS, stakeholders: ["Founder"] }],
]);
const set = <T>(...items: T[]): Set<T> => new Set(items);
const map = <V>(entries: Record<string, V>): Map<string, V> =>
    new Map(Object.entries(entries));
const quantity = (value: string, unit: string | null = null): Quantity => ({
    value,
    unit,
});
const requirementsDir = join(ROOT, "requirements");
const decisions = join(MONOREPO, "architecture", "decisions");

/** The task on the real model, the model already built by `model()`. */
function runSet(): { status: number; errors: string[] } {
    model();
    const errors: string[] = [];
    const status = st.runCheck(
        ROOT,
        "requirements",
        decisions,
        null,
        new Date(),
        () => undefined,
        (line) => errors.push(line),
        { build: false },
    );
    return { status, errors };
}

// ---- everyConcernIsFramedByARequirement -----------------------------------------------

verifies(
    "everyConcernIsFramedByARequirement",
    () => {
        const declared = concerns(model());
        expect(declared.size, "the model holds no concern").toBeGreaterThan(0);
        expect(st.concernFaults(declared, framedConcerns(model()))).toEqual([]);
        for (const concern of declared.values())
            expect(concern.stakeholders).toEqual([concern.stakeholders[0]]);
    },
    () => {
        const framed = (...names: (string | null)[]) => map({ r: names });
        expect(st.concernFaults(ONE, framed("c"))).toEqual([]);
        expect(
            st.concernFaults(ONE, framed(null)),
            "framed by nothing real",
        ).not.toEqual([]);
        expect(st.concernFaults(ONE, new Map()), "no requirement").not.toEqual(
            [],
        );
        const only = (change: Partial<Concern>) =>
            map({ c: { ...(ONE.get("c") as Concern), ...change } });
        expect(
            st.concernFaults(only({ stakeholders: [] }), framed("c")),
        ).not.toEqual([]);
        expect(
            st.concernFaults(only({ stakeholders: [undefined] }), framed("c")),
        ).not.toEqual([]);
        expect(
            st.concernFaults(only({ doc: "Too short" }), framed("c")),
        ).not.toEqual([]);
    },
);

// ---- everyRequirementFramesAConcern ---------------------------------------------------

verifies(
    "everyRequirementFramesAConcern",
    () => {
        const unframed = st.readUnframed(
            join(requirementsDir, st.UNFRAMED_FILE),
        );
        expect(unframed).not.toBeNull();
        const docs = requirementDocs(model());
        expect(
            st.framingFaults(
                new Set(docs.keys()),
                framedConcerns(model()),
                new Set(unframed),
            ),
        ).toEqual([]);
        const result = runSet();
        expect(result.status, result.errors.join("\n")).toBe(0);
    },
    () => {
        const faults = (framed: (string | null)[], unframed: string[] = []) =>
            st.framingFaults(set("r"), map({ r: framed }), new Set(unframed));
        expect(faults(["c"])).toEqual([]);
        expect(faults([], ["r"])).toEqual([]);
        expect(faults([]), "a new requirement frames nothing").not.toEqual([]);
        expect(faults([null]), "`frame concern x;` declares one").not.toEqual(
            [],
        );
        expect(faults(["c"], ["r"]), "frames and is still listed").not.toEqual(
            [],
        );
        expect(
            st.framingFaults(set("r"), map({ r: ["c"] }), set("gone")),
            "listed, not a requirement",
        ).not.toEqual([]);
    },
);

// ---- theListOfUnframedRequirementsOnlyShrinks -----------------------------------------

verifies(
    "theListOfUnframedRequirementsOnlyShrinks",
    () => {
        const docs = requirementDocs(model());
        const framed = framedConcerns(model());
        const path = join(requirementsDir, st.UNFRAMED_FILE);
        const held = st.readUnframed(path) as string[];
        expect(st.nextUnframed(new Set(docs.keys()), framed, held)).toEqual(
            held,
        );
        expect(readFileSync(path, "utf8")).toBe(st.renderUnframed(held));
        for (const name of held) {
            expect(docs.has(name)).toBe(true);
            expect((framed.get(name) ?? []).some((n) => n)).toBe(false);
        }
        const folder = mkdtempSync(join(tmpdir(), "set-"));
        const other = join(folder, "unframed.toml");
        expect(st.readUnframed(other)).toBeNull();
        writeFileSync(other, st.renderUnframed(["a", "b"]));
        expect(st.readUnframed(other)).toEqual(["a", "b"]);
    },
    () => {
        expect(st.growthFaults(["a", "b"], ["a"], "f")).toEqual([]);
        expect(st.growthFaults(["a"], ["a", "b"], "f")).not.toEqual([]);
        expect(st.growthFaults(null, ["a", "b"], "f"), "no earlier").toEqual(
            [],
        );
        const framed = map({ a: ["c"] });
        expect(st.nextUnframed(set("a", "b", "n"), framed, ["a", "b"])).toEqual(
            ["b"],
        );
        expect(st.nextUnframed(set("a", "b", "n"), framed, null)).toEqual([
            "b",
            "n",
        ]);
        expect(
            st.nextUnframed(set("a", "n"), new Map(), ["a"]),
            "a new one is not added",
        ).toEqual(["a"]);
    },
);

// ---- anAssumptionIsAStatementAndNeverARequirement -------------------------------------

verifies(
    "anAssumptionIsAStatementAndNeverARequirement",
    () => {
        const held = assumptions(model());
        expect([...held.values()].some((a) => a.length > 0)).toBe(true);
        expect(st.assumptionFaults(held)).toEqual([]);
    },
    () => {
        const faults = (docs: string[], names: string[] = []) => {
            const held: Assumption[] = docs.map((doc, at) => ({
                name: names[at],
                doc,
            }));
            return st.assumptionFaults(map({ r: held }));
        };
        expect(faults(["The base is reachable from the checkout"])).toEqual([]);
        expect(faults(["Too short"]), "two words").not.toEqual([]);
        expect(faults([""]), "no words").not.toEqual([]);
        expect(faults(["The tool shall run before the merge"])).not.toEqual([]);
        expect(faults(["The tool SHALL run before the merge"])).not.toEqual([]);
        expect(
            faults(["a b c d", "e f g h"], ["x", "x"]),
            "one name twice",
        ).not.toEqual([]);
        expect(faults(["a b c d", "e f g h"], ["x", "y"])).toEqual([]);
    },
);

// ---- aVerificationThatIsNotATestHasARecord --------------------------------------------

const RECORD = `---
requirement: r
method: inspection
date: 2026-12-01
result: pass
holds: The reviewer read the page and found it whole
---
Text.
`;

verifies(
    "aVerificationThatIsNotATestHasARecord",
    () => {
        const methods = verificationMethods(model());
        expect(new Set(methods.keys())).toEqual(
            new Set(verifications(model()).keys()),
        );
        const records = st.readRecords(join(requirementsDir, "records"));
        expect(
            st.methodFaults(methods, verifications(model()), records, TODAY),
        ).toEqual([]);
        const folder = mkdtempSync(join(tmpdir(), "set-"));
        expect(st.readRecords(join(folder, "none")).size).toBe(0);
        writeFileSync(join(folder, "README.md"), "x");
        writeFileSync(join(folder, "inspection_r.md"), RECORD);
        expect(new Set(st.readRecords(folder).keys())).toEqual(
            set("inspection_r"),
        );
        const path = join(requirementsDir, st.INSPECTIONS_FILE);
        const held = st.readInspections(path) as string[];
        expect(held).not.toBeNull();
        expect(st.nextInspections(methods, records, held)).toEqual(held);
        expect(readFileSync(path, "utf8")).toBe(st.renderInspections(held));
        expect(
            st.methodFaults(
                methods,
                verifications(model()),
                records,
                TODAY,
                held,
            ),
        ).toEqual([]);
        const other = join(folder, st.INSPECTIONS_FILE);
        expect(st.readInspections(other)).toBeNull();
        writeFileSync(other, st.renderInspections(["inspection_a"]));
        expect(st.readInspections(other)).toEqual(["inspection_a"]);
    },
    () => {
        const faults = (
            text: string | null,
            name = "inspection_r",
            method = "inspection",
        ) =>
            st.methodFaults(
                map({ [name]: method }),
                map({ [name]: set("r") }),
                text === null ? new Map() : map({ [name]: text }),
                TODAY,
            );
        expect(faults(RECORD)).toEqual([]);
        expect(faults(null), "no record").not.toEqual([]);
        expect(faults("no front matter")).not.toEqual([]);
        expect(
            faults(RECORD.replace("result: pass", "result: fail")),
        ).not.toEqual([]);
        expect(
            faults(RECORD.replace("requirement: r", "requirement: z")),
        ).not.toEqual([]);
        expect(
            faults(RECORD.replace("method: inspection", "method: analysis")),
        ).not.toEqual([]);
        expect(faults(RECORD.replace("2026-12-01", "2027-01-01"))).not.toEqual(
            [],
        );
        expect(faults(RECORD.replace("2026-12-01", "yesterday"))).not.toEqual(
            [],
        );
        expect(
            faults(
                RECORD.replace(
                    "holds: The reviewer read the page and found it whole",
                    "holds: ok",
                ),
            ),
        ).not.toEqual([]);
        expect(faults(RECORD.replace("date: 2026-12-01\n", ""))).not.toEqual(
            [],
        );
        expect(faults(RECORD, "check_r"), "named like no method").not.toEqual(
            [],
        );
        expect(faults(RECORD, "inspection_r", "review")).not.toEqual([]);
        expect(
            faults(RECORD, "test_r", "test"),
            "a test with a record",
        ).not.toEqual([]);
        expect(
            st.methodFaults(
                map({ test_r: "test" }),
                map({ test_r: set("r") }),
                new Map(),
                TODAY,
            ),
        ).toEqual([]);
        expect(
            st.methodFaults(
                new Map(),
                new Map(),
                map({ inspection_gone: RECORD }),
                TODAY,
            ),
            "orphan record",
        ).not.toEqual([]);
        expect(st.frontMatter("---\na: b\n")).toBeNull();

        const listed = (
            pending: string[],
            records: Record<string, string> = {},
            name = "inspection_r",
            method = "inspection",
        ) =>
            st.methodFaults(
                map({ [name]: method }),
                map({ [name]: set("r") }),
                map(records),
                TODAY,
                pending,
            );
        expect(listed([]), "no record and not listed").not.toEqual([]);
        expect(listed(["inspection_r"]), "listed, so no record").toEqual([]);
        expect(listed(["inspection_r"], { inspection_r: RECORD })).not.toEqual(
            [],
        );
        expect(
            listed(["inspection_gone"], { inspection_r: RECORD }),
        ).not.toEqual([]);
        expect(listed(["test_r"], {}, "test_r", "test")).not.toEqual([]);
        expect(
            st.growthFaults(["a"], ["a", "b"], st.INSPECTIONS_FILE),
        ).not.toEqual([]);
        const methods = map({
            inspection_a: "inspection",
            inspection_b: "analysis",
            test_c: "test",
        });
        expect(st.nextInspections(methods, new Map(), null)).toEqual([
            "inspection_a",
            "inspection_b",
        ]);
        expect(
            st.nextInspections(methods, map({ inspection_a: RECORD }), null),
        ).toEqual(["inspection_b"]);
        expect(
            st.nextInspections(methods, new Map(), ["inspection_a"]),
        ).toEqual(["inspection_a"]);
    },
);

// ---- noTwoRequirementsStateTheSame ----------------------------------------------------

verifies(
    "noTwoRequirementsStateTheSame",
    () => {
        expect(st.duplicateFaults(requirementDocs(model()))).toEqual([]);
        const found = thresholds(model())
            .get("noTwoRequirementsStateTheSame")
            ?.get("maxStatementSimilarityPercent");
        expect(Number(found?.value)).toBe(st.SAME_PERCENT);
        expect(found?.unit).toBeNull();
    },
    () => {
        const a =
            "The tool shall list every open item of the repository by its name.";
        expect(
            st.duplicateFaults(map({ a, b: "The gate shall refuse a merge." })),
        ).toEqual([]);
        expect(
            st.duplicateFaults(
                map({ a, b: a.toUpperCase().replace(".", " ,") }),
            ),
            "same words",
        ).not.toEqual([]);
        expect(
            st.duplicateFaults(map({ a, b: a.replace("name", "names") })),
            "almost the same",
        ).not.toEqual([]);
        expect(
            st.duplicateFaults(map({ a, b: a, c: "The gate shall refuse." })),
        ).not.toEqual([]);
    },
);

// ---- noTwoRequirementsSetDifferentValuesOfOneThreshold --------------------------------

verifies(
    "noTwoRequirementsSetDifferentValuesOfOneThreshold",
    () => {
        expect(st.thresholdFaults(thresholds(model()))).toEqual([]);
    },
    () => {
        const nested = (
            a: Record<string, Quantity>,
            b: Record<string, Quantity>,
        ) => map({ a: map(a), b: map(b) });
        const same = { maxTime: quantity("5", "s") };
        expect(st.thresholdFaults(nested(same, same))).toEqual([]);
        expect(
            st.thresholdFaults(nested(same, { maxTime: quantity("6", "s") })),
            "another value",
        ).not.toEqual([]);
        expect(
            st.thresholdFaults(nested(same, { maxTime: quantity("5", "ms") })),
            "another unit",
        ).not.toEqual([]);
        expect(
            st.thresholdFaults(
                nested({ minSize: quantity("5") }, { maxSize: quantity("4") }),
            ),
        ).not.toEqual([]);
        expect(
            st.thresholdFaults(
                nested({ minSize: quantity("4") }, { maxSize: quantity("5") }),
            ),
        ).toEqual([]);
        expect(
            st.thresholdFaults(
                nested(
                    { minSize: quantity("9", "s") },
                    { maxSize: quantity("5", "ms") },
                ),
            ),
        ).toEqual([]);
    },
);

// ---- aBaselinedRequirementMatchesItsDigest --------------------------------------------

const ENTRY: st.BaselineEntry = { digest: "d1", decision: "2026-12-06-yes" };

verifies(
    "aBaselinedRequirementMatchesItsDigest",
    () => {
        const facts = st.modelFacts(model());
        const status = st.statuses(
            new Map(
                [...facts.docs.keys()].map((n) => [
                    n,
                    facts.found.get(n) ?? [],
                ]),
            ),
        );
        const path = join(requirementsDir, st.BASELINE_FILE);
        const entries = st.readBaseline(path);
        expect(entries).not.toBeNull();
        expect(
            st.baselineFaults(
                status,
                facts.digests,
                entries as st.Baseline,
                st.decisionIds(decisions),
            ),
        ).toEqual([]);
        expect(st.renderBaseline(entries as st.Baseline)).toBe(
            readFileSync(path, "utf8"),
        );
        expect(new Set(facts.digests.keys())).toEqual(
            new Set(facts.docs.keys()),
        );
        for (const value of status.values())
            expect([
                ...st.METHODS,
                "proposed",
                "approved",
                "baselined",
            ]).toContain(value);
        expect(characteristics(model()).size).toBeGreaterThan(0);
    },
    () => {
        const ids = set("2026-12-06-yes");
        const faults = (
            status: string,
            digest: string,
            entries: Record<string, st.BaselineEntry>,
            known: Set<string> | null = ids,
        ) =>
            st.baselineFaults(
                map({ r: status }),
                map({ r: digest }),
                map(entries),
                known,
            );
        expect(faults("baselined", "d1", { r: ENTRY })).toEqual([]);
        expect(faults("approved", "d1", {})).toEqual([]);
        expect(faults("baselined", "d1", {}), "not listed").not.toEqual([]);
        expect(faults("baselined", "d2", { r: ENTRY }), "changed").not.toEqual(
            [],
        );
        expect(
            faults("approved", "d1", { r: ENTRY }),
            "not baselined",
        ).not.toEqual([]);
        expect(
            faults("baselined", "d1", { r: ENTRY }, set("2026-01-01-other")),
        ).not.toEqual([]);
        expect(faults("baselined", "d1", { r: ENTRY }, null)).toEqual([]);
        expect(
            faults("baselined", "d1", { r: { ...ENTRY, decision: null } }),
        ).not.toEqual([]);
        expect(
            faults("baselined", "d1", { r: { ...ENTRY, decision: "yes" } }),
        ).not.toEqual([]);

        const digest = (
            statement = "A tool shall work.",
            status = "proposed",
            frames: string[] = ["c"],
        ) =>
            st.requirementDigest(
                "r",
                map({ r: statement }),
                map({ r: map({ maxTime: quantity("5", "s") }) }),
                map({ r: [{ name: undefined, doc: "A condition holds" }] }),
                map({ r: frames }),
                map({ r: [{ kind: "decision" }] }),
                map({ r: [{ rationale: "Because it is so", status }] }),
            );
        expect(digest(), "the status is no part of the text").toBe(
            digest(undefined, "baselined"),
        );
        expect(digest()).toBe(digest("A  tool\n shall work."));
        expect(digest()).not.toBe(digest("A tool shall rest."));
        expect(digest()).not.toBe(digest(undefined, undefined, ["d"]));
    },
);

// ---- theBaselineChangesOnlyWithADecisionOfTheFounder ----------------------------------

const FOLDER = "architecture/decisions";

verifies(
    "theBaselineChangesOnlyWithADecisionOfTheFounder",
    () => {
        const result = runSet();
        expect(result.status, result.errors.join("\n")).toBe(0);
        expect(st.nextBaseline(new Map(), new Map(), null, null).size).toBe(0);
        expect(st.parseBaseline(st.renderBaseline(map({ r: ENTRY })))).toEqual(
            map({ r: ENTRY }),
        );
        const repository = mkdtempSync(join(tmpdir(), "set-git-"));
        mkdirSync(join(repository, "requirements"));
        const git = (...args: string[]) =>
            commandRunner.run(
                "git",
                [
                    "-c",
                    "commit.gpgsign=false",
                    "-c",
                    "user.name=t",
                    "-c",
                    "user.email=t@t",
                    ...args,
                ],
                { cwd: repository },
            );
        const file = join(repository, "requirements", "baseline.toml");
        git("init", "-q", "-b", "main");
        writeFileSync(file, st.renderBaseline(new Map()));
        git("add", ".");
        git("commit", "-q", "-m", "x");
        const base = st.baseRevision(repository, "main");
        expect(base).toBeTruthy();
        writeFileSync(file, st.renderBaseline(map({ r: ENTRY })));
        expect(st.textAt(repository, base as string, file)).toBeTruthy();
        expect(
            st.textAt(
                repository,
                base as string,
                join(repository, "requirements", "no.toml"),
            ),
        ).toBeNull();
        expect(
            st
                .changedPaths(repository, base as string)
                .has("requirements/baseline.toml"),
        ).toBe(true);
        expect(st.baseRevision(repository, "no-such-revision")).toBeNull();
        expect(existsSync(file)).toBe(true);
    },
    () => {
        const changed = set(
            `${FOLDER}/2026-12-06-yes.md`,
            "shared/requirements/baseline.toml",
        );
        const faults = (
            before: Record<string, st.BaselineEntry> | null,
            after: Record<string, st.BaselineEntry>,
            touched: Set<string>,
        ) =>
            st.baselineChangeFaults(
                before === null ? null : map(before),
                map(after),
                touched,
                FOLDER,
            );
        expect(faults({}, { r: ENTRY }, changed)).toEqual([]);
        expect(faults({}, { r: ENTRY }, set()), "no decision").not.toEqual([]);
        expect(faults({}, { r: ENTRY }, set(`${FOLDER}/other.md`))).not.toEqual(
            [],
        );
        expect(faults({ r: ENTRY }, { r: ENTRY }, set())).toEqual([]);
        expect(faults({ r: ENTRY }, {}, set()), "an entry leaves").not.toEqual(
            [],
        );
        expect(faults({ r: ENTRY }, {}, changed)).toEqual([]);
        expect(faults(null, { r: ENTRY }, set())).toEqual([]);
        expect(
            faults({ r: ENTRY }, { r: { ...ENTRY, digest: "d2" } }, set()),
            "a changed digest",
        ).not.toEqual([]);
        expect(() =>
            st.nextBaseline(
                map({ r: "baselined" }),
                map({ r: "d2" }),
                map({ r: ENTRY }),
                null,
            ),
        ).toThrow();
        expect(
            st.nextBaseline(
                map({ r: "baselined" }),
                map({ r: "d1" }),
                map({ r: ENTRY }),
                null,
            ),
        ).toEqual(map({ r: ENTRY }));
        expect(
            st.nextBaseline(
                map({ r: "baselined" }),
                map({ r: "d2" }),
                map({ r: ENTRY }),
                "2026-12-07-yes",
            ),
        ).toEqual(map({ r: { digest: "d2", decision: "2026-12-07-yes" } }));
    },
);
