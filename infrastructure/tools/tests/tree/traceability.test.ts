// Traceability between the requirements model and the tests. The model is read through the JSON
// export of the SysML v2 Pilot Implementation, never by parsing the text ourselves.
import { join } from "node:path";

import { expect, test } from "vitest";

import { parseTomlText } from "../../../../shared/core/src/index.ts";
import {
    renderPending,
    namesOfTests,
    titlesOf,
} from "../../src/generate/pending.ts";
import {
    exportModel,
    identifier,
    isRequirement,
    moments,
    verifications,
    type Model,
} from "../../src/model.ts";
import {
    companionFaults,
    momentFaults,
    SUFFIX,
    traceFaults,
    unverified,
    type Mark,
} from "../../src/repository/trace.ts";
import { holds, rejects, specOf } from "../support.ts";
import { filesUnder, INFRASTRUCTURE, inFolder, read } from "./support.ts";

const model = exportModel();
const found = verifications(model);
const names = new Set(found.keys());
const tests = namesOfTests(INFRASTRUCTURE, names);
const pending = new Set(
    (
        parseTomlText("pending.toml", inFolder("tests/pending.toml")) as {
            pending: string[];
        }
    ).pending,
);

test("test_every_requirement_verified", () => {
    expect(
        [...model.values()].some((e) => isRequirement(model, e)),
        "no requirement",
    ).toBe(true);
    expect(
        unverified(
            model,
            new Set([...found.values()].flatMap((ids) => [...ids])),
        ),
    ).toEqual([]);
    expect(traceFaults(names, tests, pending)).toEqual([]);
    // The list is generated, so it is also exactly the computed one.
    expect(
        inFolder("tests/pending.toml"),
        "tests/pending.toml is out of date: run `mise run generate`",
    ).toBe(renderPending(names, tests));
});

test("test_every_requirement_verified_detects_violation", () => {
    const written = [...tests][0] ?? "";
    // A state in which every verification is a test or is listed, whatever the file says now.
    const listed = new Set([...names].filter((n) => !tests.has(n)));
    // With no verification at all, every requirement is reported.
    expect(unverified(model, new Set()).length).toBeGreaterThan(0);
    expect(
        traceFaults(new Set([...names, "test_not_written"]), tests, listed),
    ).toEqual(["verifications with no test: test_not_written"]);
    expect(
        traceFaults(
            new Set([...names].filter((n) => n !== written)),
            tests,
            listed,
        ),
    ).toEqual([`tests that verify nothing: ${written}`]);
    expect(traceFaults(names, tests, new Set([...listed, written]))).toEqual([
        `written tests listed as pending: ${written}`,
    ]);
    expect(
        traceFaults(
            names,
            tests,
            new Set([...listed, "test_not_in_the_model"]),
        ),
    ).toEqual(["pending entries not in the model: test_not_in_the_model"]);
});

// Every requirement names its moment.
const marksOf = (m: Model): Mark[] =>
    moments(m).map(({ owner, named }) => ({
        kind: owner["@type"],
        name: owner.declaredName ?? "",
        id: owner["@id"],
        named,
    }));
const numbered = (m: Model): Record<string, string> =>
    Object.fromEntries(
        [...m.values()]
            .filter(
                (e) =>
                    isRequirement(m, e) &&
                    m.get(e.owner?.["@id"] ?? "")?.["@type"] !==
                        "RequirementUsage",
            )
            .map((e) => [e["@id"], identifier(e) ?? ""]),
    );
const marks = marksOf(model);
const all = numbered(model);
const [first, ...rest] = marks as [Mark, ...Mark[]];
const moment = specOf({
    check: (input: Mark[]) => momentFaults(input, all),
    conforming: marks,
    violating: [
        { input: rest, violations: "any" },
        {
            input: [...marks, first],
            violations: [`${first.name} is marked twice`],
        },
        {
            input: [{ ...first, kind: "PartUsage" }, ...rest],
            violations: [`${first.name}: marked, and not a requirement`],
        },
        {
            input: [{ ...first, named: new Set(["someday"]) }, ...rest],
            violations: "any",
        },
        {
            input: [{ ...first, named: new Set<string>() }, ...rest],
            violations: "any",
        },
    ],
});
test("test_every_requirement_names_its_moment", () => {
    expect(Object.keys(all).length, "no requirement found").toBeGreaterThan(0);
    holds(moment)();
});
test("test_every_requirement_names_its_moment_detects_violation", () => {
    rejects(moment)();
    const only = marks.filter(
        (m) => m.named.size === 1 && m.named.has("commit"),
    );
    expect(
        momentFaults(only, Object.fromEntries(only.map((m) => [m.id, m.name]))),
    ).toEqual(["a moment has no requirement"]);
});

// Every check has been seen failing: each test has a companion, and a companion has its test.
const written = filesUnder(join(INFRASTRUCTURE, "tools", "tests"))
    .filter((f) => f.endsWith(".test.ts"))
    .flatMap((f) => titlesOf(read(f)))
    .filter((name) => name.startsWith("test_"));
const seen = specOf({
    check: companionFaults,
    conforming: written,
    violating: [
        {
            input: [...written, "test_alone"],
            violations: ["test_alone: no companion shows it failing"],
        },
        {
            input: [...written, `test_nothing${SUFFIX}`],
            violations: [`test_nothing${SUFFIX}: the companion of no test`],
        },
    ],
});
test("test_every_check_seen_failing", () => {
    expect(written.length, "no test found").toBeGreaterThan(0);
    holds(seen)();
});
test("test_every_check_seen_failing_detects_violation", rejects(seen));
