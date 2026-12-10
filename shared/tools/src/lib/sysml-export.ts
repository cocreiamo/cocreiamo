// The action that exports a model to JSON with the pilot's stand-alone exporter.
//
// The exporter reads a directory, every .sysml file in it at any depth, as one model; packages are
// resolved across files whatever their order. GAP-003, GAP-004: it names its output by cutting the
// input path at the first dot, so it is given a bare directory name and run from the directory that holds it.
import { copyFileSync, existsSync, mkdirSync } from "node:fs";
import { dirname, join, resolve } from "node:path";

import { quiet, run, unpackLibrary, withWorkDirectory } from "./sysml-pilot.ts";

const LIBRARIES = ["Kernel Libraries", "Systems Library", "Domain Libraries"];

/** `<source>=<path in the model>`: where a file is and where the model puts it. */
export function splitPair(pair: string): {
    source: string;
    destination: string;
} {
    const at = pair.indexOf("=");
    if (at < 0) throw new Error(`${pair} is not <source>=<path in the model>`);
    return { source: pair.slice(0, at), destination: pair.slice(at + 1) };
}

export function exportModel(
    exporter: string,
    library: string,
    out: string,
    files: readonly string[],
): number {
    return withWorkDirectory((work) => {
        const unpacked = unpackLibrary(library, work);
        for (const pair of files) {
            const { source, destination } = splitPair(pair);
            const target = join(work, "model", destination);
            mkdirSync(dirname(target), { recursive: true });
            copyFileSync(source, target);
        }
        const { output, finished } = run(
            [resolve(exporter), "-l", unpacked, "model", ...LIBRARIES],
            { cwd: work },
        );
        const produced = join(work, "model.json");
        if (!finished || !existsSync(produced)) {
            console.error(quiet(output));
            console.error(
                "model_export: the pilot implementation did not produce the JSON",
            );
            return 1;
        }
        copyFileSync(produced, out);
        return 0;
    });
}
