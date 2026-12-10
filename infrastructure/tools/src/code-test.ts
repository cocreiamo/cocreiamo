// The tests of every unit against simulated providers: no credential, nothing touched. A unit is a
// directory with a tests/ directory of *.tftest.hcl files. Each is tested as plain OpenTofu, without
// Terragrunt: no backend, no state, no sign-in. What OpenTofu downloads goes to .cache/. The units
// are tested at the same time, each with its own directory for what OpenTofu downloads, and its
// output is printed whole when it ends. The plugin cache is written by one init at a time.
import { spawn } from "../../../shared/core/src/process.ts";
import { mkdirSync, readdirSync } from "node:fs";
import { availableParallelism } from "node:os";
import { join, relative } from "node:path";
import { prepareFolders } from "./pipeline/context.ts";

export interface Outcome {
    readonly status: number;
    readonly output: string;
}

/** Runs one OpenTofu command in a unit with its own data directory; resolves with its status and everything it printed. */
export type Tofu = (unit: string, args: readonly string[]) => Promise<Outcome>;

function* walk(directory: string): Generator<string> {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        if (entry.name === ".cache") continue;
        const path = join(directory, entry.name);
        if (entry.isDirectory()) yield* walk(path);
        else yield path;
    }
}

/** The units that have tests: the folder above each `tests/` that holds a *.tftest.hcl file. */
export function unitsWithTests(root: string): string[] {
    const units = new Set<string>();
    for (const file of walk(root)) {
        if (!file.endsWith(".tftest.hcl")) continue;
        const folder = relative(root, join(file, ".."));
        units.add(folder.replace(/(^|\/)tests$/, "") || ".");
    }
    return [...units].toSorted();
}

/** Runs the callbacks one after the other, whatever the order they are asked in. */
export class Queue {
    private tail: Promise<unknown> = Promise.resolve();
    run<T>(job: () => Promise<T>): Promise<T> {
        const result = this.tail.then(job, job);
        this.tail = result.catch(() => undefined);
        return result;
    }
}

export async function testUnit(
    unit: string,
    tofu: Tofu,
    plugins: Queue,
): Promise<Outcome> {
    const init = await plugins.run(() =>
        tofu(unit, [
            "init",
            "-backend=false",
            "-input=false",
            "-lockfile=readonly",
        ]),
    );
    // The detail of a successful init is not printed; that of a failed one is.
    if (init.status !== 0) return init;
    return tofu(unit, ["test"]);
}

/** Tests every unit with at most `concurrency` at a time; prints each output whole; returns the exit code. */
export async function testUnits(
    units: readonly string[],
    tofu: Tofu,
    print: (text: string) => void,
    concurrency: number = availableParallelism(),
): Promise<number> {
    const plugins = new Queue();
    let next = 0;
    let failed = false;
    async function worker(): Promise<void> {
        for (;;) {
            const unit = units[next++];
            if (unit === undefined) return;
            const outcome = await testUnit(unit, tofu, plugins);
            print(outcome.output);
            if (outcome.status !== 0) failed = true;
        }
    }
    await Promise.all(Array.from({ length: Math.max(1, concurrency) }, worker));
    return failed ? 1 : 0;
}

/** The real `tofu`: the unit's data goes to `<root>/.cache/tofu/<unit>`. */
export function realTofu(root: string): Tofu {
    return (unit, args) =>
        new Promise((resolve) => {
            const data = join(
                root,
                ".cache",
                "tofu",
                unit.replace(/^\.\//, ""),
            );
            mkdirSync(data, { recursive: true });
            prepareFolders(process.env);
            const child = spawn(
                "tofu",
                [`-chdir=${join(root, unit)}`, ...args],
                {
                    env: { ...process.env, TF_DATA_DIR: data },
                    stdio: ["ignore", "pipe", "pipe"],
                },
            );
            const chunks: Buffer[] = [];
            child.stdout.on("data", (chunk: Buffer) => chunks.push(chunk));
            child.stderr.on("data", (chunk: Buffer) => chunks.push(chunk));
            child.on("error", (error) =>
                resolve({
                    status: 127,
                    output: `tofu could not start: ${error.message}\n`,
                }),
            );
            child.on("close", (status) =>
                resolve({
                    status: status ?? 1,
                    output: Buffer.concat(chunks).toString("utf8"),
                }),
            );
        });
}
