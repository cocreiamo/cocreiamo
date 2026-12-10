import {
    frontMatterList,
    gapFaults,
    gapRecords,
} from "../../src/repository/gaps.ts";
import { test } from "vitest";

import { holds, rejects, specOf } from "../support.ts";
import { repositoryTexts } from "./support.ts";

const files = repositoryTexts();
const records = gapRecords(files);
const first = records.get("GAP-001")?.[0] ?? "";
const firstText = files[`work/${first}.md`] ?? "";
// Put together here, so that this file names no gap that does not exist.
const unknown = `GAP-${String(records.size + 900).padStart(3, "0")}`;
const touched = [...records.values()]
    .flatMap(([stem, text]) =>
        frontMatterList(text, "touches").map((path) => [stem, path] as const),
    )
    .find(([, path]) => path in files);
const [, touchedPath = ""] = touched ?? [];

const without = Object.fromEntries(
    Object.entries(files).filter(([k]) => k !== `work/${first}.md`),
);
const withoutTouched = Object.fromEntries(
    Object.entries(files).filter(([k]) => k !== touchedPath),
);

const spec = specOf({
    check: gapFaults,
    conforming: files,
    violating: [
        {
            input: without,
            violations: "any",
        },
        {
            input: {
                ...files,
                [`work/${first}.md`]: firstText.replace(
                    "- Impact: ",
                    "- Impact:",
                ),
            },
            violations: [`${first}: field Impact is missing or empty`],
        },
        {
            input: { ...files, "new.tf": `# ${unknown}: not registered\n` },
            violations: [`new.tf: ['${unknown}'] not in work/`],
        },
        {
            input: { ...files, [touchedPath]: "no id here\n" },
            violations: "any",
        },
        { input: withoutTouched, violations: "any" },
    ],
});

test("test_every_gap_registered", holds(spec));
test("test_every_gap_registered_detects_violation", rejects(spec));
