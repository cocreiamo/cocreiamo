// Stand-ins for the tools a script calls: they sit first on the path and record every call, so a
// test of a refusal shows "the command went on" and nothing real ever runs
// (skills/writing-fitness-functions/SKILL.md, rule 16).
import { spawnSync } from "../../../core/src/process.ts";
import {
    chmodSync,
    existsSync,
    mkdirSync,
    readFileSync,
    writeFileSync,
} from "node:fs";
import { basename, join } from "node:path";

const RECORD = `printf '%s\\n' "$*" >> "$FAKE_DIR/$(basename "$0").calls"\n`;

export interface Run {
    readonly status: number | null;
    readonly stdout: string;
    readonly stderr: string;
}

export interface RunOptions {
    readonly input?: string;
    readonly cwd?: string;
    readonly env?: Readonly<Record<string, string>>;
}

/** A directory of fake commands. `add(name, body)` writes a shell script that records its arguments to `<name>.calls` and then runs `body`. */
export class StandIns {
    readonly dir: string;
    readonly bin: string;
    readonly env: Record<string, string>;

    constructor(directory: string) {
        this.dir = directory;
        this.bin = join(directory, "bin");
        mkdirSync(this.bin, { recursive: true });
        const inherited: Record<string, string> = {};
        for (const [key, value] of Object.entries(process.env)) {
            if (value !== undefined && key !== "BASH_ENV" && key !== "ENV")
                inherited[key] = value;
        }
        this.env = {
            ...inherited,
            FAKE_DIR: directory,
            PATH: `${this.bin}:${process.env["PATH"] ?? ""}`,
        };
    }

    add(name: string, body = ""): string {
        const path = join(this.bin, name);
        writeFileSync(path, `#!/bin/bash\n${RECORD}${body}\n`);
        chmodSync(path, 0o755);
        return path;
    }

    /** The recorded argument lines of `name`, one per call. */
    calls(name: string): string[] {
        const path = join(this.dir, `${basename(name)}.calls`);
        return existsSync(path)
            ? readFileSync(path, "utf8")
                  .split("\n")
                  .filter((l, i, all) => l !== "" || i < all.length - 1)
            : [];
    }

    file(name: string, text = ""): void {
        writeFileSync(join(this.dir, name), text);
    }

    run(command: readonly string[], options: RunOptions = {}): Run {
        const [program, ...args] = command;
        if (program === undefined) throw new Error("run: empty command");
        const result = spawnSync(program, args, {
            encoding: "utf8",
            ...(options.input === undefined ? {} : { input: options.input }),
            ...(options.cwd === undefined ? {} : { cwd: options.cwd }),
            env: { ...this.env, ...options.env },
        });
        return {
            status: result.status,
            stdout: result.stdout,
            stderr: result.stderr,
        };
    }
}
