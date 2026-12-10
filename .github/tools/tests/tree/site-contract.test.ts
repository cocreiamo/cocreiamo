// The reusable workflow of the sites is written by hand (it runs in repositories that have no task runner), so
// what its callers rely on, its inputs and its secrets, is declared in CUE once and compared with the file here.
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

import { parse } from "yaml";
import { describe, expect, test } from "vitest";

import { siteWorkflow } from "../../src/generated/site.ts";

interface Workflow {
    on: {
        workflow_call: {
            inputs: Record<string, { type: string; default?: unknown }>;
        };
    };
    jobs: Record<string, { steps: { with?: Record<string, string> }[] }>;
}

const root = resolve(import.meta.dirname, "../../../..");
const workflow = parse(
    readFileSync(resolve(root, siteWorkflow.file), "utf8"),
) as Workflow;
const declared = workflow.on.workflow_call.inputs;

describe("the reusable workflow of the sites", () => {
    test("takes the inputs the declaration says, with their types and defaults", () => {
        expect(Object.keys(declared).toSorted()).toEqual(
            Object.keys(siteWorkflow.inputs).toSorted(),
        );
        for (const [name, input] of Object.entries(siteWorkflow.inputs)) {
            expect(declared[name]?.type, name).toBe(input.type);
            expect(declared[name]?.default, name).toEqual(
                "default" in input ? input.default : undefined,
            );
        }
    });

    test("reads the secrets the declaration says and no other", () => {
        const text = readFileSync(resolve(root, siteWorkflow.file), "utf8");
        const read = [
            ...text.matchAll(/\$\{\{\s*secrets\.([A-Z0-9_]+)\s*\}\}/g),
        ].map((match) => match[1]);
        expect([...new Set(read)].toSorted()).toEqual(
            [...siteWorkflow.secrets].toSorted(),
        );
    });

    test("detects an input the file does not take (the companion)", () => {
        const missing = { ...declared };
        delete missing["attest"];
        expect(Object.keys(missing).toSorted()).not.toEqual(
            Object.keys(siteWorkflow.inputs).toSorted(),
        );
    });
});
