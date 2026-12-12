import { describe, expect, test } from "vitest";

import { fitness } from "../../../core/src/testing.ts";
import { declaredText, type TextFile } from "../../src/lib/tracked-text.ts";
import { userContentFaults } from "../../src/lib/user-content-logs.ts";
import { MONOREPO } from "../helpers/tree-roots.ts";

// Written in pieces so that this file holds no log call of its own.
const consoleLog = ["console", "log"].join(".");
const loggerInfo = ["logger", "info"].join(".");
const file = (text: string): TextFile => ({ name: "a.ts", text });
const faults = (text: string): string[] => userContentFaults(file(text));

describe("what a log call may take", () => {
    test("metadata passes", () => {
        expect(
            faults(`${consoleLog}("served", response.status, traceId);`),
        ).toEqual([]);
        expect(faults(`${consoleLog}(\`failed: \${error.name}\`);`)).toEqual(
            [],
        );
        expect(
            faults(
                `${consoleLog}(request.method, request.headers.get("cf-ray"));`,
            ),
        ).toEqual([]);
        expect(
            userContentFaults({ name: "a.md", text: `${consoleLog}(body)` }),
        ).toEqual([]);
    });

    test("content is refused, however it is handed over", () => {
        expect(faults(`${consoleLog}(request);`)).toHaveLength(1);
        expect(
            faults(`${loggerInfo}("got", await request.json());`),
        ).toHaveLength(1);
        expect(
            faults(`${consoleLog}(\`body \${JSON.stringify(body)}\`);`),
        ).toHaveLength(1);
        expect(
            faults(`${consoleLog}(JSON.stringify(input.messages));`),
        ).toHaveLength(1);
        expect(
            faults(`${consoleLog}(\n    "prompt",\n    prompt,\n);`),
        ).toHaveLength(1);
        expect(faults(`${consoleLog}(await request.formData());`)).toHaveLength(
            1,
        );
    });
});

fitness("noLogCallCarriesUserContent", {
    check: (files: readonly TextFile[]) => files.flatMap(userContentFaults),
    conforming: declaredText(MONOREPO, [
        "**/*.{js,cjs,mjs,jsx,ts,cts,mts,tsx,py}",
        // A glob does not enter a folder whose name starts with a dot, such as .github/.
        ".*/**/*.{js,cjs,mjs,jsx,ts,cts,mts,tsx,py}",
    ]),
    violating: {
        input: [
            file(
                `export default {\n    async fetch(request) {\n        ${consoleLog}("in", await request.text());\n    },\n};\n`,
            ),
        ],
        violations: [
            "a.ts:3: console.log logs request.text(); log the error type, the status and the trace id instead",
        ],
    },
});
