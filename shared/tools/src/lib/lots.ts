// The lots of parallel work: a lot is a pull request (skills/running-a-lot/SKILL.md,
// skills/judging-a-lot/SKILL.md). Pure logic and typed models; the platform's command line
// is a parameter (`Gh`), so a test feeds a recording stand-in.
import { spawnSync } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { FileError } from "../../../core/src/index.ts";

export const VERDICT_CONTEXT = "judge/verdict";
export const PROOF_CONTEXT = "judge/proof";
const NOT_CHECKS: readonly string[] = [VERDICT_CONTEXT, PROOF_CONTEXT];
export const COMMITS_LISTED = 250;
export const OPEN_LISTED = 200;
export const VERDICT_STATES = ["pending", "failure", "success"] as const;

export interface Limits {
    readonly maxReadyNotMerged: number;
}
export const LIMITS: Limits = { maxReadyNotMerged: 6 };

export const FLOW = "skills/running-a-lot/SKILL.md";
export const FLOW_POINTERS = [
    "references/templates/brief.md",
    "roles/author.md",
    "roles/reviewer.md",
] as const;

export const TEMPLATES: Readonly<Record<string, readonly string[]>> = {
    "references/templates/brief.md": [
        "Lot",
        "Tasks it closes",
        "Owned paths",
        "Forbidden paths",
        "Decisions taken",
        "Known and assumed",
        "Options considered",
        "Reserved identifiers",
        "Effort and stop",
        "Before you design a guard",
        "Verification",
        "Report",
    ],
    "references/templates/lot-pull-request.md": [
        "Tasks closed",
        "Reserved identifiers",
        "Effort and stop",
        "Decisions taken",
        "Done",
        "Ran",
        "Only read",
        "Denials",
        "Deviations from the brief",
        "Requests outside the paths",
        "Coverage removed or weakened",
        "Learnings",
    ],
    "references/templates/lot-close-comment.md": ["Form"],
    "references/templates/judge-review.md": [
        "Questions of the lot pass",
        "Questions of the wave pass",
        "Finding form",
        "Verdict",
    ],
    "references/templates/wave-design-note.md": [
        "Names",
        "Shared declarations",
        "Patterns",
        "Choices that cross lots",
    ],
};
export const COVERAGE_LINE = "Coverage removed or weakened: none | what, why";

const AGENTS = ["author", "judge", "fixer"] as const;
export const CLOSE_KEYS: readonly string[] = [
    ...AGENTS.flatMap((agent) =>
        ["tokens", "seconds", "tool_uses"].map((kind) => `${kind}_${agent}`),
    ),
    "verification_rounds",
    "rework_rounds",
    "findings_blocking",
    "findings_question",
    "findings_note",
    "findings_confirmed",
];
export const BLOCK = /```lot-close\n([\s\S]*?)```/;
const FINDING = /^(blocking|question|note) (\S+):([0-9]{1,9}) (.+)$/;
const SCENARIO = /\b(when|if)\b/i;
const HEAD_SHA = /^[0-9a-f]{40}$/;
const COUNT = /^[0-9]{1,12}$/;
export const PULL_REQUEST = /^[0-9]{1,9}$/;
const HUNK = /^@@ -\d+(?:,\d+)? \+(\d+)(?:,\d+)? @@/;
const LINE_BREAK = /\r\n|[\n\r]/;

/** The lines of a text, as a reader of files splits them: no empty line at the end. */
export function linesOf(text: string): string[] {
    const found = text.split(LINE_BREAK);
    if (found.at(-1) === "") found.pop();
    return found;
}

function partition(line: string): [string, string] {
    const at = line.indexOf(": ");
    return at < 0 ? [line, ""] : [line.slice(0, at), line.slice(at + 2)];
}

/** The headings a template carries, once and in order, and the line it holds; each fault says what to add. */
export function templateFaults(
    name: string,
    text: string,
    headings: readonly string[],
    line?: string,
): string[] {
    const all = linesOf(text);
    const found = all
        .filter((h) => h.startsWith("## "))
        .map((h) => h.slice(3).trim());
    const faults = headings
        .filter((h) => !found.includes(h))
        .map((h) => `${name}: add the heading '## ${h}'`);
    if (
        faults.length === 0 &&
        (found.length !== headings.length ||
            found.some((h, i) => h !== headings[i]))
    ) {
        faults.push(
            `${name}: keep the headings once and in this order: ${JSON.stringify(headings)}`,
        );
    }
    if (line !== undefined && !all.includes(line))
        faults.push(`${name}: add the line '${line}'`);
    return faults;
}

/** The judge's template names the context of the verdict, the one declared here. */
export function verdictFaults(text: string): string[] {
    const wanted = `Verdict context: ${VERDICT_CONTEXT}`;
    return linesOf(text).includes(wanted)
        ? []
        : [`references/templates/judge-review.md: add the line '${wanted}'`];
}

/** The close comment of a lot: one fenced block with exactly the keys, each a count; nothing else that could carry a path, an identifier or a private text. */
export function closeCommentFaults(text: string): string[] {
    const match = BLOCK.exec(text);
    if (match?.[1] === undefined)
        return ["add a fenced block opened with ```lot-close"];
    const found = new Map<string, number>();
    const faults: string[] = [];
    for (const line of linesOf(match[1])) {
        const [key, value] = partition(line);
        if (!COUNT.test(value)) {
            faults.push(
                `'${line.slice(0, 40)}': write 'key: <count>' with a whole number`,
            );
        } else found.set(key, Number(value));
    }
    for (const k of CLOSE_KEYS)
        if (!found.has(k)) faults.push(`add the key ${k}`);
    for (const k of found.keys())
        if (!CLOSE_KEYS.includes(k))
            faults.push(`remove the key ${k}: it is not one of the form`);
    return faults;
}

/** A finding: `<blocking|question|note> <file>:<line> <the scenario in which it breaks>`. */
export function findingFaults(line: string): string[] {
    const match = FINDING.exec(line);
    if (match === null) {
        return [
            `write '<blocking|question|note> <file>:<line> <what breaks, and when>': ${line.slice(0, 40)}`,
        ];
    }
    if (!SCENARIO.test(match[4] ?? "")) {
        return [
            `state the scenario in which it breaks, with 'when' or 'if': ${line.slice(0, 40)}`,
        ];
    }
    return [];
}

/** The lines of the judge's template that are findings, marked by `finding:`. */
export function exampleFindings(text: string): string[] {
    return linesOf(text)
        .filter((t) => t.startsWith("finding: "))
        .map((t) => t.slice("finding: ".length));
}

/** The brief and the roles point to the flow of a lot, in the first lines after their front matter. */
export function flowFaults(name: string, text: string): string[] {
    const body = text.replace(/^---\n[\s\S]*?\n---\n/, "");
    if (linesOf(body).slice(0, 12).join("\n").includes(FLOW)) return [];
    return [`${name}: point to '${FLOW}' in the first lines`];
}

/** A repository that carries any part of the flow carries all of it: the skill exists and each of the brief and the three roles exists and points to it. */
export function flowRepositoryFaults(root: string): string[] {
    const carried = [FLOW, ...FLOW_POINTERS].filter((n) =>
        existsSync(join(root, n)),
    );
    if (carried.length === 0) return [];
    const faults = FLOW_POINTERS.filter((n) => !carried.includes(n)).map(
        (n) => `${n}: missing, the flow of a lot is carried in full`,
    );
    if (!carried.includes(FLOW))
        faults.push(`${FLOW}: missing, the pointers lead nowhere`);
    for (const name of FLOW_POINTERS) {
        if (carried.includes(name))
            faults.push(
                ...flowFaults(name, readFileSync(join(root, name), "utf8")),
            );
    }
    return faults;
}

export function checkRepository(root: string): {
    faults: string[];
    read: number;
} {
    const faults = flowRepositoryFaults(root);
    let read = 0;
    for (const [name, headings] of Object.entries(TEMPLATES)) {
        const path = join(root, name);
        if (!existsSync(path)) continue;
        read += 1;
        const text = readFileSync(path, "utf8");
        const line = name.endsWith("lot-pull-request.md")
            ? COVERAGE_LINE
            : undefined;
        faults.push(...templateFaults(name, text, headings, line));
        if (name.endsWith("judge-review.md")) {
            faults.push(...verdictFaults(text));
            for (const finding of exampleFindings(text))
                faults.push(
                    ...findingFaults(finding).map((f) => `${name}: ${f}`),
                );
        }
        if (name.endsWith("lot-close-comment.md"))
            faults.push(
                ...closeCommentFaults(text).map((f) => `${name}: ${f}`),
            );
    }
    return { faults, read };
}

// ---- the platform's answers, typed ----

/** A check run or a commit status in the rollup of a pull request (`gh pr list --json statusCheckRollup`). */
export interface RollupEntry {
    readonly name?: string;
    readonly context?: string;
    readonly conclusion?: string;
    readonly state?: string;
    readonly status?: string;
    readonly detailsUrl?: string;
    readonly targetUrl?: string;
}

export interface PullRequest {
    readonly number: number;
    readonly isDraft: boolean;
    readonly baseRefName: string;
    readonly files: readonly string[];
    readonly statusCheckRollup: readonly RollupEntry[];
}

function record(value: unknown, where: string): Record<string, unknown> {
    if (typeof value !== "object" || value === null || Array.isArray(value))
        throw new FileError("gh", where, "is not an object");
    return Object.fromEntries(Object.entries(value));
}

function list(value: unknown, where: string): unknown[] {
    if (!Array.isArray(value))
        throw new FileError("gh", where, "is not a list");
    return value;
}

function needText(
    obj: Record<string, unknown>,
    key: string,
    where: string,
): string {
    const value = obj[key];
    if (typeof value !== "string")
        throw new FileError("gh", `${where}.${key}`, "is not a string");
    return value;
}

function maybeText(
    obj: Record<string, unknown>,
    key: string,
): string | undefined {
    const value = obj[key];
    return typeof value === "string" ? value : undefined;
}

function parseJson(text: string, what: string): unknown {
    if (text.trim() === "") throw new FileError("gh", what, "answered nothing");
    try {
        return JSON.parse(text) as unknown;
    } catch {
        throw new FileError("gh", what, "did not answer JSON");
    }
}

function rollupEntry(value: unknown, where: string): RollupEntry {
    const obj = record(value, where);
    const entry: Record<string, string> = {};
    for (const key of [
        "name",
        "context",
        "conclusion",
        "state",
        "status",
        "detailsUrl",
        "targetUrl",
    ]) {
        const text = maybeText(obj, key);
        if (text !== undefined) entry[key] = text;
    }
    return entry;
}

export function readPullRequests(json: string): PullRequest[] {
    return list(parseJson(json, "pr list"), "pr list").map((value, i) => {
        const where = `[${String(i)}]`;
        const obj = record(value, where);
        const number = obj["number"];
        const draft = obj["isDraft"];
        if (typeof number !== "number")
            throw new FileError("gh", `${where}.number`, "is not a number");
        if (typeof draft !== "boolean")
            throw new FileError("gh", `${where}.isDraft`, "is not a boolean");
        return {
            number,
            isDraft: draft,
            baseRefName: needText(obj, "baseRefName", where),
            files: list(obj["files"], `${where}.files`).map((f, j) =>
                needText(
                    record(f, `${where}.files[${String(j)}]`),
                    "path",
                    where,
                ),
            ),
            statusCheckRollup: list(
                obj["statusCheckRollup"] ?? [],
                `${where}.statusCheckRollup`,
            ).map((e, j) =>
                rollupEntry(e, `${where}.statusCheckRollup[${String(j)}]`),
            ),
        };
    });
}

/** The bodies of the comments that carry a close block, over merged pull requests (`gh pr list --json comments`). */
export function readCloseComments(json: string): string[] {
    return list(parseJson(json, "pr list"), "pr list").flatMap((pr, i) =>
        list(
            record(pr, `[${String(i)}]`)["comments"],
            `[${String(i)}].comments`,
        )
            .map((c) =>
                needText(record(c, "comment"), "body", `[${String(i)}]`),
            )
            .filter((body) => body.includes("```lot-close")),
    );
}

// ---- status ----

/** pass, fail or pending for a check run or a commit status of the platform. */
export function bucket(entry: RollupEntry): "pass" | "fail" | "pending" {
    const value = entry.conclusion || entry.state || "";
    if (
        (entry.status ?? "COMPLETED") !== "COMPLETED" &&
        entry.state === undefined
    )
        return "pending";
    if (["SUCCESS", "NEUTRAL", "SKIPPED"].includes(value)) return "pass";
    if (
        [
            "FAILURE",
            "ERROR",
            "TIMED_OUT",
            "CANCELLED",
            "STARTUP_FAILURE",
        ].includes(value)
    )
        return "fail";
    return "pending";
}

type Verdict = "success" | "failure" | "pending";

/** The verdict status on the head commit of a pull request, or undefined. */
export function verdictOf(pr: PullRequest): Verdict | undefined {
    for (const entry of pr.statusCheckRollup) {
        if (entry.context === VERDICT_CONTEXT) {
            const b = bucket(entry);
            return b === "pass"
                ? "success"
                : b === "fail"
                  ? "failure"
                  : "pending";
        }
    }
    return undefined;
}

export type LotState =
    "draft" | "ready" | "in-review" | "findings" | "approved";

/** The state of a lot is the state of its pull request. */
export function prState(pr: PullRequest): LotState {
    if (pr.isDraft) return "draft";
    const verdict = verdictOf(pr);
    if (verdict === undefined) return "ready";
    return verdict === "pending"
        ? "in-review"
        : verdict === "failure"
          ? "findings"
          : "approved";
}

export function failingChecks(pr: PullRequest): [string, string][] {
    return pr.statusCheckRollup
        .filter(
            (e) =>
                bucket(e) === "fail" && !NOT_CHECKS.includes(e.context ?? ""),
        )
        .map((e) => [
            e.name || e.context || "",
            e.detailsUrl || e.targetUrl || "",
        ]);
}

/** [pull request, pull request, file] where two open pull requests of the same base change one file. */
export function sharedFiles(
    prs: readonly PullRequest[],
): [number, number, string][] {
    const found: [number, number, string][] = [];
    prs.forEach((first, index) => {
        for (const second of prs.slice(index + 1)) {
            if (first.baseRefName !== second.baseRefName) continue;
            const both = first.files
                .filter((f) => second.files.includes(f))
                .toSorted();
            for (const path of new Set(both))
                found.push([first.number, second.number, path]);
        }
    });
    return found;
}

/** A new lot launched while more than the limit of pull requests are ready, reviewed and not merged; lots being written are not limited. */
export function capacityFaults(
    prs: readonly PullRequest[],
    limits: Limits = LIMITS,
): string[] {
    const waiting = prs.filter((pr) => !pr.isDraft);
    if (waiting.length > limits.maxReadyNotMerged) {
        return [
            `${String(waiting.length)} pull requests are ready or reviewed and not merged, over ${String(limits.maxReadyNotMerged)}; judge, fix and merge before launching a lot`,
        ];
    }
    return [];
}

export type StatusRow = readonly [
    number,
    LotState,
    string,
    string,
    string,
    string,
];

/** (pull request, state, base, checks, failing checks with links, verdict). */
export function statusRows(prs: readonly PullRequest[]): StatusRow[] {
    return prs.map((pr) => {
        const found = pr.statusCheckRollup.filter(
            (e) => !NOT_CHECKS.includes(e.context ?? ""),
        );
        const failing = failingChecks(pr);
        const pending = found.filter((e) => bucket(e) === "pending").length;
        const passing = found.length - failing.length - pending;
        return [
            pr.number,
            prState(pr),
            pr.baseRefName,
            `${String(passing)} pass, ${String(pending)} pending, ${String(failing.length)} fail`,
            failing.map(([name, link]) => `${name} ${link}`).join("; "),
            verdictOf(pr) ?? "none",
        ];
    });
}

export interface CostTotals {
    readonly lots: number;
    readonly not_well_formed: number;
    readonly [key: string]: number;
}

/** The sum of every key over the close comments, and their number; a comment that is not well formed is counted apart. */
export function costTotals(comments: readonly string[]): CostTotals {
    const totals = new Map<string, number>(CLOSE_KEYS.map((k) => [k, 0]));
    let counted = 0;
    let rejected = 0;
    for (const text of comments) {
        const block = BLOCK.exec(text)?.[1];
        if (closeCommentFaults(text).length > 0 || block === undefined) {
            rejected += 1;
            continue;
        }
        counted += 1;
        for (const line of linesOf(block)) {
            const [key, value] = partition(line);
            totals.set(key, (totals.get(key) ?? 0) + Number(value));
        }
    }
    return {
        lots: counted,
        not_well_formed: rejected,
        ...Object.fromEntries(totals),
    };
}

// ---- the platform's command line ----

/** The platform's command line: arguments and standard input in, standard output out; throws with a message that says what failed. */
export type Gh = (args: readonly string[], input?: string) => string;

export interface Io {
    readonly out: (line: string) => void;
    readonly err: (line: string) => void;
}

/** The real `gh`, run without a shell; `env` is added to the environment of this process. */
export function realGh(env?: Readonly<Record<string, string>>): Gh {
    return (args, input) => {
        const result = spawnSync("gh", [...args], {
            encoding: "utf8",
            ...(input === undefined ? {} : { input }),
            ...(env === undefined ? {} : { env: { ...process.env, ...env } }),
            maxBuffer: 256 * 1024 * 1024,
        });
        if (result.error !== undefined || result.status !== 0) {
            const why = result.error?.message ?? result.stderr.trim();
            throw new Error(
                `lots: gh ${args.slice(0, 2).join(" ")} failed: ${why.slice(0, 200)}`,
            );
        }
        return result.stdout;
    };
}

function withRepository(args: readonly string[], repository: string): string[] {
    return repository === "" ? [...args] : [...args, "-R", repository];
}

export function status(gh: Gh, io: Io, repository: string): number {
    const prs = readPullRequests(
        gh(
            withRepository(
                [
                    "pr",
                    "list",
                    "--limit",
                    "100",
                    "--json",
                    "number,isDraft,baseRefName,files,statusCheckRollup",
                ],
                repository,
            ),
        ),
    );
    const rows = statusRows(prs);
    for (const row of rows) io.out(row.join(" | "));
    for (const [first, second, path] of sharedFiles(prs))
        io.out(
            `WARN: pull requests ${String(first)} and ${String(second)} both change ${path}; merge one first`,
        );
    for (const fault of capacityFaults(prs)) io.out(`HOLD: ${fault}`);
    return rows.some((row) => row[4] !== "") ? 1 : 0;
}

export function cost(gh: Gh, io: Io, repository: string): number {
    const comments = readCloseComments(
        gh(
            withRepository(
                [
                    "pr",
                    "list",
                    "--state",
                    "merged",
                    "--limit",
                    "100",
                    "--json",
                    "comments",
                ],
                repository,
            ),
        ),
    );
    io.out(JSON.stringify(costTotals(comments), null, 2));
    return 0;
}

function repositoryOf(gh: Gh, repository: string): string {
    if (repository !== "") return repository;
    const out = record(
        parseJson(gh(["repo", "view", "--json", "nameWithOwner"]), "repo view"),
        "repo view",
    );
    return needText(out, "nameWithOwner", "repo view");
}

/** The full head commit, read from the platform now; never a short one. */
function headSha(gh: Gh, number: string, repository: string): string {
    const out = record(
        parseJson(
            gh([
                "pr",
                "view",
                number,
                "--json",
                "headRefOid",
                "-R",
                repository,
            ]),
            "pr view",
        ),
        "pr view",
    );
    const sha = maybeText(out, "headRefOid") ?? "";
    if (!HEAD_SHA.test(sha))
        throw new Error(
            `lots: the head commit '${sha.slice(0, 12)}' is not a full 40-digit hash`,
        );
    return sha;
}

export interface Finding {
    readonly kind: string;
    readonly path: string;
    readonly line: number;
    readonly what: string;
}

/** The findings of a file, one per line, and its faults. */
export function parseFindings(text: string): {
    findings: Finding[];
    faults: string[];
} {
    const findings: Finding[] = [];
    const faults: string[] = [];
    for (const line of linesOf(text)) {
        if (line.trim() === "") continue;
        const found = findingFaults(line);
        const match = FINDING.exec(line);
        if (found.length > 0 || match === null) {
            faults.push(...found);
            continue;
        }
        findings.push({
            kind: match[1] ?? "",
            path: match[2] ?? "",
            line: Number(match[3]),
            what: match[4] ?? "",
        });
    }
    return { findings, faults };
}

/** The line numbers of the new side that a patch shows. */
export function newSideLines(patch: string): Set<number> {
    const shown = new Set<number>();
    let current: number | undefined;
    for (const line of linesOf(patch)) {
        const hunk = HUNK.exec(line);
        if (hunk !== null) current = Number(hunk[1]);
        else if (
            current !== undefined &&
            !line.startsWith("-") &&
            !line.startsWith("\\")
        ) {
            shown.add(current);
            current += 1;
        }
    }
    return shown;
}

export interface InlineComment {
    readonly path: string;
    readonly line: number;
    readonly side: "RIGHT";
    readonly body: string;
}

export interface ReviewPayload {
    readonly commit_id: string;
    readonly event: "COMMENT";
    readonly body: string;
    readonly comments: readonly InlineComment[];
}

/** One review of type comment: a finding on a line the diff shows is an inline comment; one outside the diff, on a submodule or on a file not changed goes into the body with its path and line. When the head has moved after the judgement no line can be placed: every finding goes into the body, as judged. */
export function reviewPayload(
    sha: string,
    findings: readonly Finding[],
    patches: ReadonlyMap<string, string | undefined>,
    moved = false,
): ReviewPayload {
    if (moved) {
        const lines = findings
            .map((f) => `- ${f.kind} ${f.path}:${String(f.line)} ${f.what}`)
            .join("\n");
        return {
            commit_id: sha,
            event: "COMMENT",
            body: `The head moved after this was judged; ${String(findings.length)} findings as judged, not placed inline:\n${lines}`,
            comments: [],
        };
    }
    const inline: InlineComment[] = [];
    const outside: string[] = [];
    for (const { kind, path, line, what } of findings) {
        const text = `${kind} ${path}:${String(line)} ${what}`;
        const patch = patches.get(path);
        if (
            patch !== undefined &&
            patch !== "" &&
            !patch.includes("Subproject commit") &&
            newSideLines(patch).has(line)
        ) {
            inline.push({ path, line, side: "RIGHT", body: text });
        } else outside.push(text);
    }
    let body = `${String(findings.length)} findings, ${String(inline.length)} inline.`;
    if (outside.length > 0)
        body += `\n\nOutside the diff:\n${outside.map((t) => `- ${t}`).join("\n")}`;
    return { commit_id: sha, event: "COMMENT", body, comments: inline };
}

function judgedFaults(sha: string): string[] {
    return HEAD_SHA.test(sha)
        ? []
        : ["the judged commit is not a full 40-digit hash"];
}

function movedMessage(judged: string, head: string): string {
    return `lots: the head has moved from ${judged} to ${head}: recorded on the judged commit, and the lot must be judged again`;
}

function pages(gh: Gh, path: string, what: string): unknown[] {
    return list(
        parseJson(gh(["api", "--paginate", "--slurp", path]), what),
        what,
    ).flatMap((page) => list(page, what));
}

/** The commits of the pull request, as the platform lists them now. */
function pullCommits(gh: Gh, number: string, repository: string): Set<string> {
    return new Set(
        pages(
            gh,
            `repos/${repository}/pulls/${number}/commits?per_page=100`,
            "commits",
        ).map((c) => needText(record(c, "commit"), "sha", "commit")),
    );
}

/** The heads of the other open pull requests: lots are not stacked, so such a commit is never the judged one of this lot even if it is among its commits. */
function otherHeads(
    gh: Gh,
    number: string,
    repository: string,
): { heads: Set<string>; cut: boolean } {
    const opened = list(
        parseJson(
            gh([
                "pr",
                "list",
                "--state",
                "open",
                "--limit",
                String(OPEN_LISTED),
                "--json",
                "number,headRefOid",
                "-R",
                repository,
            ]),
            "pr list",
        ),
        "pr list",
    ).map((p) => {
        const obj = record(p, "pr");
        return {
            number: String(obj["number"]),
            head: needText(obj, "headRefOid", "pr"),
        };
    });
    return {
        heads: new Set(
            opened.filter((p) => p.number !== number).map((p) => p.head),
        ),
        cut: opened.length >= OPEN_LISTED,
    };
}

/** undefined when the judged sha is a commit of the pull request and not the head of another open one; else the message of the refusal, and nothing may be posted. The platform lists at most 250 commits of a pull request: when the list is full and does not hold the sha, the head (always a commit of the pull request) is compared, and the refusal says the list is cut short, not that the sha is wrong. */
export function refuseForeign(
    gh: Gh,
    number: string,
    judged: string,
    repository: string,
): string | undefined {
    const { heads, cut } = otherHeads(gh, number, repository);
    if (heads.has(judged))
        return `lots: ${judged} is the head of another open pull request; lots are not stacked: nothing posted`;
    if (cut)
        return `lots: the list of open pull requests is cut at ${String(OPEN_LISTED)}: whether ${judged} is the head of another cannot be verified, nothing posted`;
    const commits = pullCommits(gh, number, repository);
    if (commits.has(judged) || judged === headSha(gh, number, repository))
        return undefined;
    if (commits.size >= COMMITS_LISTED)
        return `lots: the platform lists at most ${String(COMMITS_LISTED)} commits of a pull request and ${judged} is not among them or its head: it cannot be verified, nothing posted`;
    return `lots: ${judged} is not a commit of pull request ${number} (another lot, the base or an unknown commit): nothing posted`;
}

export function postFindings(
    gh: Gh,
    io: Io,
    number: string,
    judged: string,
    path: string,
    repository: string,
): number {
    const parsed = parseFindings(readFileSync(path, "utf8"));
    const faults = [...parsed.faults, ...judgedFaults(judged)];
    if (faults.length > 0) {
        for (const fault of faults) io.out(`lots: ${fault}`);
        return 1;
    }
    const repo = repositoryOf(gh, repository);
    const refusal = refuseForeign(gh, number, judged, repo);
    if (refusal !== undefined) {
        io.out(refusal);
        return 1;
    }
    const patches = new Map<string, string | undefined>();
    for (const f of pages(
        gh,
        `repos/${repo}/pulls/${number}/files?per_page=100`,
        "files",
    )) {
        const obj = record(f, "file");
        patches.set(needText(obj, "filename", "file"), maybeText(obj, "patch"));
    }
    const head = headSha(gh, number, repo);
    const moved = head !== judged;
    const payload = reviewPayload(judged, parsed.findings, patches, moved);
    io.out(
        gh(
            [
                "api",
                "-X",
                "POST",
                `repos/${repo}/pulls/${number}/reviews`,
                "--input",
                "-",
                "--jq",
                ".html_url",
            ],
            JSON.stringify(payload),
        ).trim(),
    );
    if (moved) io.err(movedMessage(judged, head));
    return moved ? 1 : 0;
}

export function verdictCallFaults(
    state: string,
    description: string,
    sha: string,
): string[] {
    const faults: string[] = [];
    if (!(VERDICT_STATES as readonly string[]).includes(state))
        faults.push(`the state is one of ${VERDICT_STATES.join(", ")}`);
    if (
        description.length === 0 ||
        [...description].length > 140 ||
        description.includes("\n")
    )
        faults.push("the description is one line of 1 to 140 characters");
    if (!HEAD_SHA.test(sha))
        faults.push("the head commit is not a full 40-digit hash");
    return faults;
}

export function setVerdict(
    gh: Gh,
    io: Io,
    number: string,
    sha: string,
    state: string,
    description: string,
    repository: string,
    proof = false,
): number {
    const context = proof ? PROOF_CONTEXT : VERDICT_CONTEXT;
    const faults = verdictCallFaults(state, description, sha);
    if (faults.length > 0) {
        for (const fault of faults) io.out(`lots: ${fault}`);
        return 1;
    }
    const repo = repositoryOf(gh, repository);
    const refusal = refuseForeign(gh, number, sha, repo);
    if (refusal !== undefined) {
        io.out(refusal);
        return 1;
    }
    const head = headSha(gh, number, repo);
    io.out(
        gh([
            "api",
            "-X",
            "POST",
            `repos/${repo}/statuses/${sha}`,
            "-f",
            `state=${state}`,
            "-f",
            `context=${context}`,
            "-f",
            `description=${description}`,
            "--jq",
            ".url",
        ]).trim(),
    );
    if (head !== sha) {
        io.err(movedMessage(sha, head));
        return 1;
    }
    return 0;
}

/** ({key: count}, faults) of a file of numbers: every line a known key with a whole number, every key once. */
export function numbersOf(text: string): {
    values: Map<string, number>;
    faults: string[];
} {
    const values = new Map<string, number>();
    const faults: string[] = [];
    for (const line of linesOf(text)) {
        if (line.trim() === "") continue;
        const [key, value] = partition(line);
        if (!CLOSE_KEYS.includes(key))
            faults.push(`'${key.slice(0, 30)}' is not a key of the form`);
        else if (!COUNT.test(value))
            faults.push(`${key}: write a whole number`);
        else if (values.has(key)) faults.push(`${key} is given twice`);
        else values.set(key, Number(value));
    }
    for (const k of CLOSE_KEYS)
        if (!values.has(k)) faults.push(`add the key ${k}`);
    return { values, faults };
}

export function closeBody(values: ReadonlyMap<string, number>): string {
    const lines = CLOSE_KEYS.map(
        (k) => `${k}: ${String(values.get(k) ?? 0)}\n`,
    ).join("");
    return `\`\`\`lot-close\n${lines}\`\`\`\n`;
}

export function closeLot(
    gh: Gh,
    io: Io,
    number: string,
    path: string,
    repository: string,
): number {
    const { values, faults } = numbersOf(readFileSync(path, "utf8"));
    const body = faults.length === 0 ? closeBody(values) : "";
    if (body !== "") faults.push(...closeCommentFaults(body));
    if (faults.length > 0) {
        for (const fault of faults) io.out(`lots: ${fault}`);
        return 1;
    }
    const repo = repositoryOf(gh, repository);
    gh(["pr", "comment", number, "-R", repo, "--body-file", "-"], body);
    io.out(`lots: close comment posted on ${number}`);
    return 0;
}

// ---- the command line ----

export type Command =
    | { readonly name: "check"; readonly root: string }
    | { readonly name: "status" | "cost"; readonly repository: string }
    | {
          readonly name: "post-findings";
          readonly number: string;
          readonly judged: string;
          readonly file: string;
          readonly repository: string;
      }
    | {
          readonly name: "set-verdict";
          readonly number: string;
          readonly sha: string;
          readonly state: string;
          readonly text: string;
          readonly repository: string;
          readonly proof: boolean;
      }
    | {
          readonly name: "close";
          readonly number: string;
          readonly file: string;
          readonly repository: string;
      };

/** A wrong command line: the command exits with 2, as the usage of a command line tool does. */
export class UsageError extends Error {}

const ARITY: Readonly<Record<string, number>> = {
    "post-findings": 3,
    "set-verdict": 4,
    close: 2,
};

/** The command a command line asks for; throws UsageError. */
export function parseCommand(
    argv: readonly string[],
    defaultRoot: string,
): Command {
    let root = defaultRoot;
    let repository = "";
    let proof = false;
    const positional: string[] = [];
    for (let i = 0; i < argv.length; i += 1) {
        const arg = argv[i] ?? "";
        const next = (): string => {
            const value = argv[i + 1];
            if (value === undefined)
                throw new UsageError(`lots: ${arg} needs a value`);
            i += 1;
            return value;
        };
        if (arg === "--root") root = next();
        else if (arg === "--repository") repository = next();
        else if (arg === "--proof") proof = true;
        else if (arg.startsWith("--root=")) root = arg.slice(7);
        else if (arg.startsWith("--repository=")) repository = arg.slice(13);
        else if (arg.startsWith("-") && arg.length > 1 && !/^-\d+$/.test(arg))
            throw new UsageError(`lots: unrecognized argument ${arg}`);
        else positional.push(arg);
    }
    const [name, ...rest] = positional;
    const commands = [
        "check",
        "status",
        "cost",
        "post-findings",
        "set-verdict",
        "close",
    ];
    if (name === undefined || !commands.includes(name))
        throw new UsageError(
            `lots: the command is one of ${commands.join(", ")}`,
        );
    const wanted = ARITY[name] ?? 0;
    if (rest.length !== wanted)
        throw new UsageError(`lots: ${name} takes ${String(wanted)} arguments`);
    const [number = "", a = "", b = "", c = ""] = rest;
    if (wanted > 0 && !PULL_REQUEST.test(number))
        throw new UsageError(
            "lots: the pull request is its number, digits only",
        );
    switch (name) {
        case "post-findings":
            return { name, number, judged: a, file: b, repository };
        case "set-verdict":
            return {
                name,
                number,
                sha: a,
                state: b,
                text: c,
                repository,
                proof,
            };
        case "close":
            return { name, number, file: a, repository };
        case "status":
        case "cost":
            return { name, repository };
        default:
            return { name: "check", root };
    }
}

/** Runs a command; returns the exit code. */
export function run(command: Command, gh: Gh, io: Io): number {
    switch (command.name) {
        case "post-findings":
            return postFindings(
                gh,
                io,
                command.number,
                command.judged,
                command.file,
                command.repository,
            );
        case "set-verdict":
            return setVerdict(
                gh,
                io,
                command.number,
                command.sha,
                command.state,
                command.text,
                command.repository,
                command.proof,
            );
        case "close":
            return closeLot(
                gh,
                io,
                command.number,
                command.file,
                command.repository,
            );
        case "status":
            return status(gh, io, command.repository);
        case "cost":
            return cost(gh, io, command.repository);
        case "check": {
            const { faults, read } = checkRepository(command.root);
            for (const fault of faults) io.out(`lots: ${fault}`);
            if (faults.length > 0) {
                io.err(
                    `lots: ${String(faults.length)} faults, ${String(read)} templates read`,
                );
                return 1;
            }
            io.err(`lots: ok, ${String(read)} templates read`);
            return 0;
        }
    }
}
