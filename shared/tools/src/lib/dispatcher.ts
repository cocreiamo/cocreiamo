// The local dispatcher of the factory: it wakes agents on the founder's machine.
//
// It reads the local state that the one observer keeps (`.cache/gh/state.json`) and derives events
// from it; for each event of a kind that the policy names a role for, and only while the founder has
// turned the dispatcher on, it starts one agent, in its own scope of the user's service manager under
// a memory limit, with an environment and a home folder of its own that hold no route to a
// credential of the forge. It reads nothing else: where it learns what happened is the file of the
// observer, never the platform (`dispatcherNeverPollsTheForge`).
//
// Everything between reading the ledger and writing it runs under one lock, so that two dispatchers
// never start one event twice nor pass the concurrency (`concurrentDispatchersNeverExceedTheLimits`);
// agents that run are counted from the service manager's active scopes, never from a process number.
//
// The agent runtime is a port: the policy (`policy/factory.toml`) names the runtime and holds the
// command of its adapter; the dispatcher knows no runtime. Preparing the work of an agent is the step
// of the port of TASK-356: here an agent starts in an empty folder with a prompt that names its role
// and the event. The file system is still readable by absolute path: the dedicated home is not an
// isolation (TASK-373 holds the open decision).
//
// The numbers of the limits are in the model (`dispatcherWakesOneRunPerEvent`,
// `agentIsLaunchedUnderMemoryCap`); a test compares the policy with them.
import { spawn, spawnSync } from "../../../core/src/process.ts";
import {
    closeSync,
    existsSync,
    mkdirSync,
    openSync,
    readdirSync,
    readFileSync,
    renameSync,
    lstatSync,
    unlinkSync,
    writeFileSync,
    writeSync,
} from "node:fs";
import { join } from "node:path";

import {
    FileError,
    parseJsonText,
    parseTomlText,
} from "../../../core/src/index.ts";

// The names of the environment that an agent is given from the dispatcher's own. A list of what is
// allowed, never the environment less a list of what is forbidden; the home folder and the few names
// below it are set, never copied (`agentStepHoldsNoForgeToken`).
export const ALLOWED_ENVIRONMENT = [
    "PATH",
    "USER",
    "LOGNAME",
    "SHELL",
    "LANG",
    "LC_ALL",
    "TERM",
    "TMPDIR",
    "TZ",
] as const;
// What only the command that asks the service manager for a scope is given: the bus it talks to.
// The agent never has them: they lead to the session's keyring and key agents.
export const LAUNCHER_ENVIRONMENT = [
    "PATH",
    "LANG",
    "LC_ALL",
    "XDG_RUNTIME_DIR",
    "DBUS_SESSION_BUS_ADDRESS",
] as const;
const FORBIDDEN_NAME =
    /TOKEN|SECRET|(^|_)PAT$|PASSWORD|PASSWD|CREDENTIAL|API_KEY|_KEY$|^SSH_AUTH_SOCK$|^GPG_AGENT_INFO$|^GIT_ASKPASS$|^ANTHROPIC_|^XDG_RUNTIME_DIR$|^DBUS_SESSION_BUS_ADDRESS$/i;
const FORBIDDEN_VALUE =
    /gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|bearer\s+\S{16,}/i;
// Files and folders of a home that lead to a credential of a forge or of a key.
export const HOME_ROUTES = [
    ".ssh",
    ".gnupg",
    ".netrc",
    ".git-credentials",
    ".config/gh/hosts.yml",
    ".config/git/credentials",
    ".config/glab-cli",
    ".local/share/keyrings",
    ".aws",
    ".docker/config.json",
] as const;
const HOME_SCAN_FILES = 2000;
const HOME_SCAN_BYTES = 200_000;
// What of the state may reach a prompt: an identifier, never free text.
const SAFE = /^[A-Za-z0-9][A-Za-z0-9_.:/-]{0,79}$/;
const AGENT_BRANCH = "agent/";
const FAILED = ["FAILURE", "ERROR"];
const SCOPE_PREFIX = "factory-agent-";

export type Environment = Readonly<Record<string, string | undefined>>;

// ---- the policy and the switch ----------------------------------------------------------------

export interface LocalPolicy {
    readonly where: string;
    readonly runtime: string;
    readonly concurrency: number;
    readonly memory_max_megabytes: number;
    readonly start_grace_seconds: number;
    readonly poll_seconds: number;
    readonly roles: Readonly<Record<string, string>>;
}

export interface Policy {
    readonly local: LocalPolicy;
    readonly runtime: Readonly<Record<string, { readonly command: string[] }>>;
}

function record(
    file: string,
    field: string,
    value: unknown,
): Record<string, unknown> {
    if (value === null || typeof value !== "object" || Array.isArray(value))
        throw new FileError(file, field, "must be a table");
    return value as Record<string, unknown>;
}

function number(file: string, field: string, value: unknown): number {
    if (typeof value !== "number")
        throw new FileError(file, field, "must be a number");
    return value;
}

function text(file: string, field: string, value: unknown): string {
    if (typeof value !== "string")
        throw new FileError(file, field, "must be a string");
    return value;
}

/** Reads and validates `policy/factory.toml`. */
export function loadPolicy(file: string): Policy {
    let source: string;
    try {
        source = readFileSync(file, "utf8");
    } catch (error) {
        throw new FileError(
            file,
            "",
            `cannot be read: ${(error as Error).message}`,
        );
    }
    const root = record(file, "", parseTomlText(file, source));
    const local = record(file, "local", root["local"]);
    const roles = record(file, "local.roles", local["roles"] ?? {});
    const runtimes = record(file, "runtime", root["runtime"]);
    return {
        local: {
            where: text(file, "local.where", local["where"]),
            runtime: text(file, "local.runtime", local["runtime"]),
            concurrency: number(
                file,
                "local.concurrency",
                local["concurrency"],
            ),
            memory_max_megabytes: number(
                file,
                "local.memory_max_megabytes",
                local["memory_max_megabytes"],
            ),
            start_grace_seconds: number(
                file,
                "local.start_grace_seconds",
                local["start_grace_seconds"],
            ),
            poll_seconds: number(
                file,
                "local.poll_seconds",
                local["poll_seconds"],
            ),
            roles: Object.fromEntries(
                Object.entries(roles).map(([kind, role]) => [
                    kind,
                    text(file, `local.roles.${kind}`, role),
                ]),
            ),
        },
        runtime: Object.fromEntries(
            Object.entries(runtimes).map(([name, table]) => {
                const command = record(file, `runtime.${name}`, table)[
                    "command"
                ];
                if (
                    !Array.isArray(command) ||
                    command.some((c) => typeof c !== "string")
                )
                    throw new FileError(
                        file,
                        `runtime.${name}.command`,
                        "must be a list of strings",
                    );
                return [name, { command: command as string[] }];
            }),
        ),
    };
}

/** Set unless the founder has turned the dispatcher on: no mark, a mark that cannot be read or that says something else all leave it set. */
export function killSwitchSet(cache: string): boolean {
    try {
        return readFileSync(join(cache, "on"), "utf8").trim() !== "on";
    } catch {
        return true;
    }
}

export function turnOn(cache: string): void {
    mkdirSync(cache, { recursive: true });
    writeFileSync(join(cache, "on"), "on\n");
}

export function turnOff(cache: string): void {
    try {
        unlinkSync(join(cache, "on"));
    } catch {
        // already off
    }
}

function sleep(milliseconds: number): void {
    Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, milliseconds);
}

function alive(pid: number): boolean {
    try {
        process.kill(pid, 0);
        return true;
    } catch (error) {
        return (error as NodeJS.ErrnoException).code === "EPERM";
    }
}

/**
 * Takes the one lock of the dispatchers of a machine, or returns undefined when another process
 * holds it: the lock is a file created exclusively that holds the pid of its owner, and a lock whose
 * owner no longer runs is taken over. The function returned releases it.
 */
export function tryLock(cache: string): (() => void) | undefined {
    mkdirSync(cache, { recursive: true });
    const path = join(cache, "lock");
    for (let attempt = 0; attempt < 3; attempt++) {
        try {
            const handle = openSync(path, "wx");
            writeSync(handle, `${String(process.pid)}\n`);
            closeSync(handle);
            return () => {
                try {
                    unlinkSync(path);
                } catch {
                    // already gone
                }
            };
        } catch (error) {
            if ((error as NodeJS.ErrnoException).code !== "EEXIST") throw error;
        }
        const owner = Number.parseInt(readFileSync(path, "utf8").trim(), 10);
        if (Number.isNaN(owner) || alive(owner)) return undefined;
        try {
            unlinkSync(path);
        } catch {
            // taken over by another process in the meantime
        }
    }
    return undefined;
}

/** The one lock of the dispatchers of a machine: held from the reading of the ledger to its writing; waits for it. */
export function locked<T>(cache: string, body: () => T): T {
    let release = tryLock(cache);
    while (release === undefined) {
        sleep(50);
        release = tryLock(cache);
    }
    try {
        return body();
    } finally {
        release();
    }
}

// ---- events -----------------------------------------------------------------------------------

export interface PullRequestState {
    readonly number?: number;
    readonly state?: string;
    readonly head_ref?: string;
    readonly head_sha?: string;
    readonly checks?: { readonly state?: string };
}

/** The state of the observer: the pull requests it saw and the events it may keep for what a pull request does not say. */
export interface ObserverState {
    readonly prs?: Readonly<Record<string, PullRequestState>>;
    readonly events?: readonly unknown[];
}

export interface FactoryEvent {
    readonly id: string;
    readonly kind: string;
    readonly subject: string;
}

function object(value: unknown): Record<string, unknown> | undefined {
    return value !== null && typeof value === "object" && !Array.isArray(value)
        ? (value as Record<string, unknown>)
        : undefined;
}

function pullRequestOf(value: unknown): PullRequestState {
    const pr = object(value) ?? {};
    const checks = object(pr["checks"]);
    return {
        ...(typeof pr["number"] === "number" ? { number: pr["number"] } : {}),
        ...(typeof pr["state"] === "string" ? { state: pr["state"] } : {}),
        ...(typeof pr["head_ref"] === "string"
            ? { head_ref: pr["head_ref"] }
            : {}),
        ...(typeof pr["head_sha"] === "string"
            ? { head_sha: pr["head_sha"] }
            : {}),
        ...(checks !== undefined && typeof checks["state"] === "string"
            ? { checks: { state: checks["state"] } }
            : {}),
    };
}

/** The state of the observer in `file`, or undefined when there is none or it cannot be read. */
export function readObserverState(file: string): ObserverState | undefined {
    try {
        const parsed = object(parseJsonText(file, readFileSync(file, "utf8")));
        if (parsed === undefined) return undefined;
        const prs = object(parsed["prs"]);
        return {
            ...(prs === undefined
                ? {}
                : {
                      prs: Object.fromEntries(
                          Object.entries(prs).map(([key, pr]) => [
                              key,
                              pullRequestOf(pr),
                          ]),
                      ),
                  }),
            ...(Array.isArray(parsed["events"])
                ? { events: parsed["events"] as unknown[] }
                : {}),
        };
    } catch {
        return undefined;
    }
}

/**
 * The events of a state of the observer, each part an identifier. Two sources: the pull requests of an
 * agent whose checks failed (the observer's `prs`), and `events` that the observer may keep for what
 * a pull request does not say (a label, an answer). Whatever is not an identifier is dropped.
 */
export function eventsOf(state: ObserverState): FactoryEvent[] {
    const found: Record<string, unknown>[] = [];
    for (const pr of Object.values(state.prs ?? {})) {
        const head = pr.head_ref ?? "";
        if (
            pr.state === "OPEN" &&
            head.startsWith(AGENT_BRANCH) &&
            FAILED.includes(pr.checks?.state ?? "") &&
            pr.number !== undefined &&
            pr.head_sha !== undefined
        ) {
            found.push({
                id: `checks-failed:${String(pr.number)}:${pr.head_sha}`,
                kind: "checks-failed",
                subject: `pr-${String(pr.number)}`,
            });
        }
    }
    for (const event of state.events ?? []) {
        const entry = object(event);
        if (entry !== undefined) found.push(entry);
    }
    const events: FactoryEvent[] = [];
    for (const event of found) {
        const id = event["id"];
        const kind = event["kind"];
        const subject = event["subject"];
        if (
            typeof id === "string" &&
            typeof kind === "string" &&
            typeof subject === "string" &&
            [id, kind, subject].every((part) => SAFE.test(part))
        )
            events.push({ id, kind, subject });
    }
    return events;
}

export function unitName(eventId: string): string {
    return SCOPE_PREFIX + eventId.replace(/[^A-Za-z0-9_.-]/g, "-");
}

export function promptFor(event: FactoryEvent, role: string): string {
    return (
        `You are the ${role} of this repository, woken by the event ${event.kind} ` +
        `on ${event.subject}.\nThe files prepared for you come with the port of ` +
        "TASK-356 and are not in your working folder yet: say so in your result and " +
        "stop. You have no access to the platform that hosts the repository.\n"
    );
}

// ---- what an agent is given -------------------------------------------------------------------

/**
 * The environment of an agent: the allowed names of the source, a home of its own, and the
 * configuration that would lead elsewhere pointed at nothing (the platform's command line at an
 * empty folder, git at no global or system file, no prompt).
 */
export function buildEnv(
    source: Environment,
    home: string,
): Record<string, string> {
    const env: Record<string, string> = {};
    for (const name of ALLOWED_ENVIRONMENT) {
        const value = source[name];
        if (value !== undefined) env[name] = value;
    }
    env["HOME"] = home;
    env["GH_CONFIG_DIR"] = join(home, ".config", "gh");
    env["GIT_CONFIG_GLOBAL"] = "/dev/null";
    env["GIT_CONFIG_NOSYSTEM"] = "1";
    env["GIT_TERMINAL_PROMPT"] = "0";
    return env;
}

export function launcherEnv(source: Environment): Record<string, string> {
    const env: Record<string, string> = {};
    for (const name of LAUNCHER_ENVIRONMENT) {
        const value = source[name];
        if (value !== undefined) env[name] = value;
    }
    return env;
}

/** What in an environment may be a credential or the way to one: a name, or a value of any name. */
export function envFaults(env: Environment): string[] {
    const entries = Object.entries(env);
    return [
        ...entries
            .filter(([name]) => FORBIDDEN_NAME.test(name))
            .map(([name]) => `${name}: a name of a credential`),
        ...entries
            .filter(([, value]) => FORBIDDEN_VALUE.test(String(value)))
            .map(([name]) => `${name}: a value shaped like a token`),
    ];
}

/** What in a home folder is a route to a credential: a known file or folder, a git configuration with a credential helper, a file that holds a token. */
export function homeFaults(home: string): string[] {
    const found = HOME_ROUTES.filter((route) =>
        existsSync(join(home, route)),
    ).map((route) => `${route}: a route to a credential`);
    try {
        if (
            readFileSync(join(home, ".gitconfig"), "utf8")
                .toLowerCase()
                .includes("credential")
        )
            found.push(".gitconfig: a credential helper");
    } catch {
        // no configuration
    }
    // Only the files directly in the home and in its configuration folder are read for a token, never
    // what the runtime keeps below them (its transcripts grow without limit).
    for (const folder of [home, join(home, ".config")]) {
        let names: string[];
        try {
            names = readdirSync(folder).toSorted().slice(0, HOME_SCAN_FILES);
        } catch {
            continue;
        }
        for (const name of names) {
            const path = join(folder, name);
            try {
                if (!lstatSync(path).isFile()) continue;
                const content = readFileSync(path)
                    .subarray(0, HOME_SCAN_BYTES)
                    .toString("utf8");
                if (FORBIDDEN_VALUE.test(content))
                    found.push(`${path.slice(home.length + 1)}: a token`);
            } catch {
                continue;
            }
        }
    }
    return found;
}

/**
 * The command of an agent: a scope of the user's service manager with its memory limit, then, under
 * `env -i`, exactly the environment built for the agent and the command of the runtime that the
 * policy names.
 */
export function launchCommand(
    policy: Policy,
    unit: string,
    agentEnv: Environment,
): string[] {
    const adapter = policy.runtime[policy.local.runtime]?.command;
    if (adapter === undefined)
        throw new Error(
            `the policy names the runtime ${policy.local.runtime}, which has no table`,
        );
    return [
        "systemd-run",
        "--user",
        "--scope",
        "--quiet",
        "--unit",
        unit,
        "-p",
        `MemoryMax=${String(policy.local.memory_max_megabytes)}M`,
        "--",
        "env",
        "-i",
        ...Object.entries(agentEnv)
            .toSorted(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0))
            .map(([name, value]) => `${name}=${String(value)}`),
        ...adapter,
    ];
}

/** Starts an agent and returns its pid: the prompt on its standard input, its output in a log of the dispatcher's cache. `env` is the launcher's. */
export type Launch = (
    command: readonly string[],
    env: Record<string, string>,
    prompt: string,
    cwd: string,
    log: string,
) => number;

export const start: Launch = (command, env, prompt, cwd, log) => {
    mkdirSync(cwd, { recursive: true });
    mkdirSync(join(log, ".."), { recursive: true });
    const promptFile = join(cwd, "prompt.txt");
    writeFileSync(promptFile, prompt);
    const input = openSync(promptFile, "r");
    const out = openSync(log, "a");
    try {
        const [program, ...args] = command;
        if (program === undefined) throw new Error("no command to start");
        const child = spawn(program, args, {
            env,
            cwd,
            stdio: [input, out, out],
            detached: true,
        });
        child.on("error", () => {
            // a program that cannot start is reported below, from its missing pid
        });
        if (child.pid === undefined)
            throw new Error(`${program} could not start`);
        child.unref();
        return child.pid;
    } finally {
        closeSync(input);
        closeSync(out);
    }
};

/** The names of the active scopes of the agents, from the user's service manager. A failure to ask throws: not knowing is not zero. */
export function activeScopes(): Set<string> {
    const done = spawnSync(
        "systemctl",
        [
            "--user",
            "list-units",
            "--type=scope",
            "--state=active",
            "--plain",
            "--no-legend",
            `${SCOPE_PREFIX}*`,
        ],
        { encoding: "utf8" },
    );
    if (done.error !== undefined) throw done.error;
    if (done.status !== 0)
        throw new Error(`systemctl failed with ${String(done.status)}`);
    return new Set(
        done.stdout
            .split("\n")
            .filter((line) => line.trim() !== "")
            .map((line) =>
                (line.trim().split(/\s+/)[0] ?? "").replace(/\.scope$/, ""),
            ),
    );
}

// ---- one reading of the state -----------------------------------------------------------------

export interface LedgerEntry {
    readonly unit?: string;
    readonly started_at?: number;
}

export type Ledger = Record<string, LedgerEntry>;

function readLedger(cache: string): Ledger {
    try {
        const parsed = object(
            JSON.parse(readFileSync(join(cache, "handled.json"), "utf8")),
        );
        if (parsed === undefined) return {};
        return Object.fromEntries(
            Object.entries(parsed).map(([id, entry]) => {
                const e = object(entry) ?? {};
                return [
                    id,
                    {
                        ...(typeof e["unit"] === "string"
                            ? { unit: e["unit"] }
                            : {}),
                        ...(typeof e["started_at"] === "number"
                            ? { started_at: e["started_at"] }
                            : {}),
                    },
                ];
            }),
        );
    } catch {
        return {};
    }
}

function writeLedger(cache: string, ledger: Ledger): void {
    const path = join(cache, "handled.json");
    const temporary = `${path}.tmp-${String(process.pid)}`;
    const sorted = Object.fromEntries(
        Object.entries(ledger).toSorted(([a], [b]) =>
            a < b ? -1 : a > b ? 1 : 0,
        ),
    );
    writeFileSync(temporary, JSON.stringify(sorted, null, 1));
    renameSync(temporary, path);
}

/** What a tick takes from outside; each has the real thing as its default, and a test feeds another. */
export interface Ports {
    readonly launch?: Launch;
    readonly scopes?: () => Iterable<string>;
    readonly environ?: Environment;
    readonly say?: (line: string) => void;
    /** The time in seconds. */
    readonly now?: () => number;
    readonly killSwitchSet?: (cache: string) => boolean;
    readonly buildEnv?: (
        source: Environment,
        home: string,
    ) => Record<string, string>;
    readonly launcherEnv?: (source: Environment) => Record<string, string>;
    readonly homeFaults?: (home: string) => string[];
}

/**
 * Reads a state once, under the lock. Returns the ids of the events whose agent was started.
 *
 * An event is written to the ledger, with the name of its scope, before its agent starts and is never
 * started again, whatever becomes of the agent: an agent that failed to start is reported, not
 * retried, so that the worst of a fault is one event without an agent. An agent counts as running
 * while its scope is active, and for the grace of the policy after its entry, while its scope may not
 * be there yet.
 */
export function tick(
    policy: Policy,
    state: ObserverState | undefined,
    cache: string,
    ports: Ports = {},
): string[] {
    const off = ports.killSwitchSet ?? killSwitchSet;
    if (off(cache) || state === undefined) return [];
    return locked(cache, () => tickLocked(policy, state, cache, ports));
}

function tickLocked(
    policy: Policy,
    state: ObserverState,
    cache: string,
    ports: Ports,
): string[] {
    const local = policy.local;
    const say = ports.say ?? ((line: string) => console.log(line));
    const launch = ports.launch ?? start;
    const now = ports.now ?? (() => Date.now() / 1000);
    const environ = ports.environ ?? process.env;
    const ledger = readLedger(cache);
    let active: Set<string>;
    try {
        active = new Set((ports.scopes ?? activeScopes)());
    } catch (error) {
        say(
            `the active scopes cannot be read (${(error as Error).name}): none started`,
        );
        return [];
    }
    const home = join(cache, "home");
    mkdirSync(join(home, ".config", "gh"), { recursive: true });
    const unsafe = (ports.homeFaults ?? homeFaults)(home);
    if (unsafe.length > 0) {
        say(
            `the home of the agents holds a route to a credential: none started: ${JSON.stringify(unsafe)}`,
        );
        return [];
    }
    const moment = now();
    // Every active scope of an agent counts, whoever's ledger it is in; an entry that has no active
    // scope yet counts for the grace after it. An entry of an older form (no unit, no time) counts for nothing.
    const young = new Set<string>();
    for (const entry of Object.values(ledger)) {
        if (
            entry.unit !== undefined &&
            moment - (entry.started_at ?? 0) < local.start_grace_seconds
        )
            young.add(entry.unit);
    }
    let running = new Set([...active, ...young]).size;
    const started: string[] = [];
    for (const event of eventsOf(state)) {
        const role = local.roles[event.kind];
        if (role === undefined || event.id in ledger) continue;
        if (running >= local.concurrency) break;
        const unit = unitName(event.id);
        ledger[event.id] = { unit, started_at: moment };
        writeLedger(cache, ledger);
        running += 1;
        let pid: number;
        try {
            pid = launch(
                launchCommand(
                    policy,
                    unit,
                    (ports.buildEnv ?? buildEnv)(environ, home),
                ),
                (ports.launcherEnv ?? launcherEnv)(environ),
                promptFor(event, role),
                join(cache, "runs", unit),
                join(cache, "logs", `${unit}.log`),
            );
        } catch (error) {
            say(`${event.id}: not started: ${(error as Error).name}`);
            continue;
        }
        started.push(event.id);
        say(`${event.id}: ${role} started as ${unit} (pid ${String(pid)})`);
    }
    return started;
}

/** The limits a policy must declare as positive numbers, with the ones it lacks. */
export function limitsMissing(
    local: Partial<Record<"memory_max_megabytes" | "concurrency", number>>,
): string[] {
    return (["memory_max_megabytes", "concurrency"] as const).filter(
        (key) => !((local[key] ?? 0) > 0),
    );
}
