// The test of a model: the pilot's interactive shell reads the files and no line may say ERROR: or WARNING:.
//
// GAP-001: the pilot has no command line. Its interactive shell reads a model on standard input and
// always exits 0, so the check is on what it prints. Each file is a cell of its own, numbered from 1
// in the order given, so a file may use what an earlier file declares and not what a later one does.
import { readFileSync, writeFileSync } from "node:fs";

import { quiet, run, unpackLibrary, withWorkDirectory } from "./sysml-pilot.ts";

/** The lines of the pilot's output that a model fails on. */
export function findingsOf(shown: string): string[] {
    return shown.split(/\r?\n/).filter((line) => /(ERROR|WARNING):/.test(line));
}

/** Which of the files (numbered from 1) the findings name: `(<n>.sysml `. */
export function filesNamed(shown: string, files: readonly string[]): string[] {
    const named: string[] = [];
    files.forEach((file, index) => {
        if (
            new RegExp(`(ERROR|WARNING):.*\\(${index + 1}\\.sysml `).test(shown)
        )
            named.push(`model_check: ${index + 1}.sysml is ${file}`);
    });
    return named;
}

export function checkModel(
    shell: string,
    library: string,
    files: readonly string[],
    out?: string,
): number {
    const cells = files
        .map((file) => `%\n${readFileSync(file, "utf8")}\n%\n`)
        .join("");
    const { output, finished } = withWorkDirectory((work) => {
        const unpacked = unpackLibrary(library, work);
        return run([shell, unpacked], { stdin: `${cells}%exit\n` });
    });
    const shown = quiet(output);
    console.log(shown);
    if (!finished) {
        console.error(
            "model_check: the pilot implementation failed or timed out",
        );
        return 1;
    }
    if (findingsOf(shown).length > 0) {
        for (const line of filesNamed(shown, files)) console.error(line);
        console.error("model_check: the model has errors or warnings");
        return 1;
    }
    if (out !== undefined) writeFileSync(out, `${shown}\n`);
    return 0;
}
