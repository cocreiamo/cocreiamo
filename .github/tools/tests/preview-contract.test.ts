// The reusable workflows of the previews are written by hand, so their inputs and secrets are declared in CUE and compared with the files here.
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

import { parse } from "yaml";
import { describe, expect, test } from "vitest";

import { previewWorkflows } from "../src/generated/preview.ts";

interface Workflow {
    on: {
        workflow_call: {
            inputs: Record<string, { type: string; default?: unknown }>;
            secrets?: Record<string, unknown>;
        };
    };
}

const root = resolve(import.meta.dirname, "../../..");
const text = (file: string): string =>
    readFileSync(resolve(root, file), "utf8");

describe("the reusable workflows of the previews", () => {
    for (const declared of previewWorkflows) {
        const workflow = parse(text(declared.file)) as Workflow;
        const call = workflow.on.workflow_call;

        test(`${declared.file} takes the declared inputs and secrets`, () => {
            expect(Object.keys(call.inputs).toSorted()).toEqual(
                Object.keys(declared.inputs).toSorted(),
            );
            for (const [name, input] of Object.entries(declared.inputs)) {
                expect(call.inputs[name]?.type, name).toBe(input.type);
                expect(call.inputs[name]?.default, name).toEqual(
                    "default" in input ? input.default : undefined,
                );
            }
            expect(Object.keys(call.secrets ?? {}).toSorted()).toEqual(
                [...declared.secrets].toSorted(),
            );
            const read = [
                ...text(declared.file).matchAll(
                    /\$\{\{\s*secrets\.([A-Z0-9_]+)\s*\}\}/g,
                ),
            ].map((match) => match[1]);
            expect([...new Set(read)].toSorted()).toEqual(
                [...declared.secrets].toSorted(),
            );
        });

        test(`${declared.file} detects an input the file does not take (the companion)`, () => {
            const missing = Object.keys(call.inputs).slice(1);
            expect(missing.toSorted()).not.toEqual(
                Object.keys(declared.inputs).toSorted(),
            );
        });
    }
});
