// The parser a hook needs is found as the tool itself, never as the shim of mise, which outside a
// repository that pins the tool has no version to run (the hooks run from any working directory).
import {
    chmodSync,
    mkdtempSync,
    rmSync,
    symlinkSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { afterAll, expect, test } from "vitest";

import { isMiseShim } from "../src/lib/shell-commands.ts";

const directory = mkdtempSync(join(tmpdir(), "shim-"));
afterAll(() => rmSync(directory, { recursive: true, force: true }));

test("a shim of mise is not taken for the tool", () => {
    const mise = join(directory, "mise");
    writeFileSync(mise, "#!/bin/sh\n");
    chmodSync(mise, 0o755);
    symlinkSync(mise, join(directory, "shfmt"));
    expect(isMiseShim(join(directory, "shfmt"))).toBe(true);

    const tool = join(directory, "real-shfmt");
    writeFileSync(tool, "#!/bin/sh\n");
    chmodSync(tool, 0o755);
    expect(isMiseShim(tool)).toBe(false);
    expect(isMiseShim(join(directory, "missing"))).toBe(false);
});
