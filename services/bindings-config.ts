// For the vitest configuration of a Worker (it runs in Node): what the tests of
// the bindings need to know and the Workers runtime cannot read, the
// declaration of the bindings in wrangler.jsonc and the names the code reads
// from its environment. See bindings-test.js.
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

/** The JSON of a document with comments and trailing commas. */
export function stripJsonc(text: string): string {
    let out = "";
    for (let i = 0, inString = false; i < text.length; i++) {
        const c = text[i] ?? "";
        if (inString) {
            out += c;
            if (c === "\\") out += text[++i];
            else if (c === '"') inString = false;
        } else if (c === '"') {
            inString = true;
            out += c;
        } else if (text.startsWith("//", i)) {
            i = text.indexOf("\n", i) - 1;
            if (i < 0) break;
        } else if (text.startsWith("/*", i)) {
            i = text.indexOf("*/", i) + 1;
        } else out += c;
    }
    return out.replace(/,(\s*[}\]])/g, "$1");
}

/**
 * The bindings of a Worker as the tests need them: its declaration and the
 * names its code reads from `env`. `directory` is the folder of the Worker.
 */
export function bindingsOf(directory: string): { DECLARED_BINDINGS: unknown; USED_ENVIRONMENT: string[] } {
    const declared: unknown = JSON.parse(stripJsonc(readFileSync(join(directory, "wrangler.jsonc"), "utf8")));
    const used = new Set<string>();
    for (const file of readdirSync(join(directory, "src")).filter((name) => name.endsWith(".ts"))) {
        for (const match of readFileSync(join(directory, "src", file), "utf8").matchAll(/\benv\.([A-Z][A-Z0-9_]*)/g))
            used.add(match[1] ?? "");
    }
    return { DECLARED_BINDINGS: declared, USED_ENVIRONMENT: [...used].toSorted() };
}
