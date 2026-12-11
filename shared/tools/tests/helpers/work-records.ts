// Records and repositories of the tests of the work tools.
import { mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";

import type { RecordText } from "../../../core/src/work.ts";

export function record(
    stem = "2026-12-01-a-record",
    state = "open",
    extra = "",
    body = "## Description\n\nDo it.\n\n## Log\n\n- 2026-12-01T00:00Z opened\n",
): RecordText {
    return [
        stem,
        `---\ntype: work-item\nstate: ${state}\nowner: platform\n` +
            'author: platform / instance-1 (sonnet) from .github\ncreated: "' +
            stem.slice(0, 10) +
            `"\nsatisfies: none\nsatisfies-reason: "none"\nvalue: 3\ntime-criticality: 2\nrisk-reduction: 2\nsize: 1\n${extra}links: []\ntouches: []\n---\n\n# A record\n\n${body}`,
    ];
}

export function tempDir(prefix = "tools-"): string {
    return mkdtempSync(join(tmpdir(), prefix));
}

export function makeRepo(
    root: string,
    files: Readonly<Record<string, string>> = {},
    records: readonly RecordText[] = [],
): string {
    mkdirSync(join(root, "work"), { recursive: true });
    for (const [name, content] of Object.entries(files)) {
        mkdirSync(dirname(join(root, name)), { recursive: true });
        writeFileSync(join(root, name), content);
    }
    for (const [stem, content] of records)
        writeFileSync(join(root, "work", `${stem}.md`), content);
    return root;
}
