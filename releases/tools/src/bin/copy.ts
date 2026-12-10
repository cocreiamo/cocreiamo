// `mise run copy -- <source image by digest> <target image and tag>`
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

import { release, parseRoutes } from "../copy.ts";
import { skopeo } from "../skopeo.ts";

const [source, target] = process.argv.slice(2);
if (source === undefined || target === undefined) {
    console.error(
        "usage: copy <source image, by digest> <target image and tag>",
    );
    process.exitCode = 2;
} else {
    const routes = parseRoutes(
        readFileSync(resolve(import.meta.dirname, "../../../routes"), "utf8"),
    );
    let outcome;
    try {
        outcome = release(source, target, routes, skopeo);
    } catch (error) {
        console.error(error instanceof Error ? error.message : String(error));
        process.exitCode = 1;
    }
    if (outcome !== undefined) {
        for (const line of outcome.out) console.log(line);
        for (const line of outcome.err) console.error(line);
        process.exitCode = outcome.code;
    }
}
