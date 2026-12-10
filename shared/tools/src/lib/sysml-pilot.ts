// Running the SysML v2 Pilot Implementation: the library unpacked, its directories aliased, a process run.
import { spawnSync } from "../../../core/src/process.ts";
import { mkdtempSync, readdirSync, rmSync, symlinkSync } from "node:fs";
import { tmpdir } from "node:os";
import { basename, dirname, join } from "node:path";

const TIMEOUT_MS = 300_000;

/** Unpacks the pilot's library and returns its directory. The exporter looks some library files up by URL-encoded path, and the directories of the library have spaces in their names (GAP-002): each such directory gets an alias with the encoded name. */
export function unpackLibrary(archive: string, into: string): string {
    const done = spawnSync("tar", ["-xf", archive, "-C", into], {
        encoding: "utf8",
    });
    if (done.status !== 0)
        throw new Error(`cannot unpack ${archive}: ${done.stderr}`);
    const library = join(into, "sysml.library");
    for (const directory of directoriesUnder(library))
        if (basename(directory).includes(" "))
            symlinkSync(
                basename(directory),
                join(
                    dirname(directory),
                    basename(directory).replaceAll(" ", "%20"),
                ),
            );
    return library;
}

function directoriesUnder(root: string): string[] {
    const found: string[] = [];
    for (const entry of readdirSync(root, { withFileTypes: true })) {
        if (!entry.isDirectory()) continue;
        const path = join(root, entry.name);
        found.push(path, ...directoriesUnder(path));
    }
    return found;
}

export interface PilotRun {
    /** The output of both streams. */
    readonly output: string;
    /** Whether it finished in time and cleanly. */
    readonly finished: boolean;
}

export function run(
    command: readonly string[],
    options: { cwd?: string; stdin?: string } = {},
): PilotRun {
    const [program, ...args] = command;
    if (program === undefined) throw new Error("no command to run");
    const done = spawnSync(program, args, {
        encoding: "utf8",
        timeout: TIMEOUT_MS,
        maxBuffer: 256 * 1024 * 1024,
        ...(options.cwd === undefined ? {} : { cwd: options.cwd }),
        ...(options.stdin === undefined ? {} : { input: options.stdin }),
    });
    const output = `${done.stdout ?? ""}${done.stderr ?? ""}`;
    return { output, finished: done.error === undefined && done.status === 0 };
}

/** The pilot's output without the lines of its logger and its loading. */
export function quiet(output: string): string {
    return output
        .split(/\r?\n/)
        .filter((line) => !/^(log4j|Reading )/.test(line))
        .join("\n");
}

/** Runs `body` in a temporary directory that is removed after. */
export function withWorkDirectory<T>(body: (directory: string) => T): T {
    const directory = mkdtempSync(join(tmpdir(), "sysml-"));
    try {
        return body(directory);
    } finally {
        rmSync(directory, { recursive: true, force: true });
    }
}
