// The fakes of the tests of the pipeline: a context whose programs and network are scripted and
// whose calls are recorded, and a throwaway tree. Nothing real ever starts (shared/skills/writing-fitness-functions, rule 16).
import { mkdirSync, mkdtempSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";

import { test } from "vitest";

import type { Doors } from "../../src/pipeline/classify.ts";
import type {
    Context,
    ExecOptions,
    ExecResult,
} from "../../src/pipeline/context.ts";

export interface Call {
    readonly program: string;
    readonly args: readonly string[];
    readonly line: string;
    readonly options: ExecOptions;
    /** The environment of the context when the program was started. */
    readonly env: Record<string, string | undefined>;
}

export type Responder = (call: Call) => Partial<ExecResult> | undefined;

export interface Fetched {
    readonly url: string;
    readonly init: RequestInit | undefined;
}

export interface Fake {
    readonly context: Context;
    readonly root: string;
    readonly calls: Call[];
    readonly fetched: Fetched[];
    readonly printed: string[];
    readonly errors: string[];
    callsOf(program: string): string[];
    write(name: string, text?: string): string;
    read(name: string): string;
}

export interface FakeOptions {
    readonly env?: Record<string, string | undefined>;
    readonly respond?: Responder;
    readonly answer?: (
        url: string,
        init: RequestInit | undefined,
    ) => { status?: number; body: unknown };
    readonly now?: Date;
    readonly root?: string;
}

export function tree(): string {
    return mkdtempSync(join(tmpdir(), "pipeline-"));
}

/** A context over a throwaway root; `respond` scripts the programs, `answer` the network. */
export function fake(options: FakeOptions = {}): Fake {
    const root = options.root ?? tree();
    const calls: Call[] = [];
    const fetched: Fetched[] = [];
    const printed: string[] = [];
    const errors: string[] = [];
    const env: Record<string, string | undefined> = {
        GOOGLE_OAUTH_ACCESS_TOKEN: "already-signed-in",
        ...options.env,
    };
    const context: Context = {
        root,
        cwd: root,
        env,
        exec(program, args, execOptions = {}) {
            const call: Call = {
                program,
                args,
                line: [program, ...args].join(" "),
                options: execOptions,
                env: { ...env },
            };
            calls.push(call);
            // The key service decrypts to an empty set of credentials unless the case says otherwise.
            const standIn: Partial<ExecResult> =
                program === "sops" && args[0] === "decrypt"
                    ? { stdout: "{}" }
                    : {};
            const given = options.respond?.(call) ?? standIn;
            return { status: 0, stdout: "", stderr: "", ...given };
        },
        fetch: (input, init) => {
            const url = String(input);
            fetched.push({ url, init });
            const given = options.answer?.(url, init) ?? { body: {} };
            return Promise.resolve(
                new Response(JSON.stringify(given.body), {
                    status: given.status ?? 200,
                }),
            );
        },
        out: (line) => printed.push(line),
        err: (line) => errors.push(line),
        now: () => options.now ?? new Date("2026-12-09T10:20:30Z"),
    };
    return {
        context,
        root,
        calls,
        fetched,
        printed,
        errors,
        callsOf: (program) =>
            calls.filter((c) => c.program === program).map((c) => c.line),
        write(name, text = "") {
            const path = join(root, name);
            mkdirSync(dirname(path), { recursive: true });
            writeFileSync(path, text);
            return path;
        },
        read: (name) => readFileSync(join(root, name), "utf8"),
    };
}

/** Registers a test and its companion: the first feeds the check what is right, the second what is wrong (rule 6 of writing-fitness-functions). */
export function variant(
    name: string,
    holds: () => void | Promise<void>,
    detects: () => void | Promise<void>,
): void {
    test(name, holds);
    test(`${name}_detects_violation`, detects);
}

export const MARKER = "marker-91c2e4-never-public";
export const OPAQUE = "opaque-value-31b7";

/** The doors of the cases: the shape of doors.toml with the few types the cases need. */
export const DOORS: Doors = {
    reversible: ["cloudflare_dns_record", "cloudflare_r2_bucket"],
    doors: {
        github_actions_secret: "a secret of a repository is a credential",
        github_repository_ruleset:
            "the rules of a protected branch are the gate of every change",
    },
    door_addresses: [],
    door_units: ["bootstrap"],
    approval: { enabled: false },
    control: {
        paths: [
            ".sops.yaml",
            "apps/**",
            "bootstrap/**",
            "doors.toml",
            "tools/src/**",
            "mise.lock",
            "mise.toml",
            "root.hcl",
            "secrets/**",
        ],
        root_paths: [
            ".github/actions/**",
            ".github/workflows/**",
            "mise.lock",
            "mise.toml",
        ],
    },
    verdict: {
        context: "judge/verdict",
        reviewer_app: "cocreiamo-ai-reviewer",
    },
};

export const doorsToml = (enabled: boolean): string =>
    [
        'reversible = ["cloudflare_dns_record"]',
        "door_addresses = []",
        'door_units = ["bootstrap"]',
        `[approval]\nenabled = ${String(enabled)}`,
        '[control]\npaths = ["doors.toml"]\nroot_paths = []',
        '[verdict]\ncontext = "judge/verdict"\nreviewer_app = "cocreiamo-ai-reviewer"',
        '[doors]\ngithub_actions_secret = "a credential"',
    ].join("\n") + "\n";
