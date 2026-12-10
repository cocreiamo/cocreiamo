// The commands that write to the platform: findings, verdict, close comment
// (skills/judging-a-lot/SKILL.md, references/templates/lot-close-comment.md). They run against a
// recording stand-in for the platform's command line: it answers from files and records each call
// and its input.
import {
    mkdirSync,
    mkdtempSync,
    existsSync,
    readFileSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { describe, expect, test, vi } from "vitest";

import {
    CLOSE_KEYS,
    OPEN_LISTED,
    closeCommentFaults,
    newSideLines,
    parseCommand,
    realGh,
    run as runCommand,
    UsageError,
    verdictCallFaults,
} from "../../core/src/lots.ts";
import { StandIns } from "./helpers/standins.ts";

vi.setConfig({ testTimeout: 60000 });

const STAND_IN = `case "$*" in
  *"repo view"*) echo '{"nameWithOwner":"o/r"}';;
  *"pr view"*) cat "$FAKE_DIR/head.json";;
  *"pr list"*) cat "$FAKE_DIR/open.json";;
  *"/commits"*) cat "$FAKE_DIR/commits.json";;
  *"--paginate"*) cat "$FAKE_DIR/files.json";;
  *"--input -"*) cat > "$FAKE_DIR/input"; echo "https://example.test/review";;
  *"--body-file -"*) cat > "$FAKE_DIR/input";;
  *) echo "https://example.test/status";;
esac`;
const FULL_SHA = "0123456789abcdef0123456789abcdef01234567";
const OTHER_SHA = "fedcba9876543210fedcba9876543210fedcba98";
const PATCH = "@@ -1,2 +1,3 @@\n a\n+b\n c\n";
const REPOSITORY = ["--repository", "o/r"];

interface Result {
    readonly code: number;
    readonly stdout: string;
    readonly stderr: string;
}

interface Platform {
    readonly dir: string;
    readonly run: (...args: string[]) => Result;
    readonly calls: () => string[];
    readonly input: () => string;
    readonly hasInput: () => boolean;
}

interface Setup {
    head?: string;
    patches?: Record<string, string>;
    commits?: string[];
    others?: [number, string][];
}

function freshDir(): string {
    return mkdtempSync(join(tmpdir(), "lots-review-"));
}

/** A directory with the stand-in `gh` first on the path; the commits of the pull request default to the judged one and the head; the open pull requests are this one (number 7) and the others. */
function platform(setup: Setup = {}): Platform {
    const dir = freshDir();
    const head = setup.head ?? FULL_SHA;
    const stand = new StandIns(dir);
    stand.add("gh", STAND_IN);
    const opened = [
        { number: 7, headRefOid: head },
        ...(setup.others ?? []).map(([number, sha]) => ({
            number,
            headRefOid: sha,
        })),
    ];
    stand.file("open.json", JSON.stringify(opened));
    stand.file(
        "commits.json",
        JSON.stringify([
            (setup.commits ?? [FULL_SHA, head]).map((sha) => ({ sha })),
        ]),
    );
    stand.file("head.json", JSON.stringify({ headRefOid: head }));
    stand.file(
        "files.json",
        JSON.stringify([
            Object.entries(setup.patches ?? {}).map(([filename, patch]) => ({
                filename,
                patch,
            })),
        ]),
    );
    const gh = realGh(stand.env);
    return {
        dir,
        run: (...args) => {
            const out: string[] = [];
            const err: string[] = [];
            let code: number;
            try {
                code = runCommand(parseCommand(args, "."), gh, {
                    out: (l) => out.push(l),
                    err: (l) => err.push(l),
                });
            } catch (error) {
                code = error instanceof UsageError ? 2 : 1;
                err.push(
                    error instanceof Error ? error.message : String(error),
                );
            }
            return { code, stdout: out.join("\n"), stderr: err.join("\n") };
        },
        calls: () => stand.calls("gh"),
        input: () => readFileSync(join(dir, "input"), "utf8"),
        hasInput: () => existsSync(join(dir, "input")),
    };
}

function write(dir: string, name: string, text: string): string {
    const path = join(dir, name);
    writeFileSync(path, text);
    return path;
}

function posted(p: Platform): {
    commit_id: string;
    event: string;
    body: string;
    comments: { line: number; body: string }[];
} {
    return JSON.parse(p.input());
}

const wrote = (calls: string[], word: string): string[] =>
    calls.filter((c) => c.includes(word));

describe("findings of a judge are one review", () => {
    test("test_findings_posted_as_one_review", () => {
        const p = platform({
            patches: { "a.md": PATCH, mod: "-Subproject commit 1" },
        });
        const findings = write(
            p.dir,
            "findings",
            "blocking a.md:2 the rule is skipped when the input is empty\n" +
                "note a.md:90 when the line is outside the diff nothing is shown\n" +
                "question mod:1 if the pointer moves the check is blind\n",
        );
        const result = p.run(
            "post-findings",
            "7",
            FULL_SHA,
            findings,
            ...REPOSITORY,
        );
        expect(result.code, result.stdout + result.stderr).toBe(0);
        const review = posted(p);
        expect(review.event).toBe("COMMENT");
        expect(review.commit_id).toBe(FULL_SHA);
        expect(review.comments.map((c) => c.line)).toEqual([2]);
        expect(review.comments[0]?.body.startsWith("blocking a.md:2 ")).toBe(
            true,
        );
        expect(review.body).toContain("a.md:90");
        expect(review.body).toContain("mod:1");
        expect(wrote(p.calls(), "reviews")).toHaveLength(1);

        const empty = platform();
        const none = write(empty.dir, "findings", "");
        const result2 = empty.run(
            "post-findings",
            "7",
            FULL_SHA,
            none,
            ...REPOSITORY,
        );
        expect(result2.code, result2.stdout + result2.stderr).toBe(0);
        expect(posted(empty).comments).toEqual([]);
        expect(posted(empty).body.startsWith("0 findings")).toBe(true);
    });

    test("test_findings_posted_as_one_review_detects_violation", () => {
        const p = platform({ patches: { "a.md": PATCH } });
        const findings = write(
            p.dir,
            "findings",
            "blocking a.md:2 this is wrong\n",
        );
        const result = p.run(
            "post-findings",
            "7",
            FULL_SHA,
            findings,
            ...REPOSITORY,
        );
        expect(result.code).toBe(1);
        expect(result.stdout).toContain("state the scenario");
        expect(wrote(p.calls(), "reviews")).toEqual([]);
        expect(newSideLines(PATCH)).toEqual(new Set([1, 2, 3]));
        write(p.dir, "findings", "note a.md:2 when it moves it is said\n");
        const short = p.run(
            "post-findings",
            "7",
            "0123456",
            findings,
            ...REPOSITORY,
        );
        expect(short.code).toBe(1);
        expect(short.stdout).toContain("full 40-digit");
        const huge = write(
            p.dir,
            "huge",
            `note a.md:${"9".repeat(5000)} when the line is huge it is refused\n`,
        );
        const wide = p.run("post-findings", "7", FULL_SHA, huge, ...REPOSITORY);
        expect(wide.code).toBe(1);
        expect(wide.stderr).toBe("");
    });

    test("a head that moved after the judgement puts every finding in the body and exits 1", () => {
        const p = platform({ head: OTHER_SHA, patches: { "a.md": PATCH } });
        const findings = write(
            p.dir,
            "findings",
            "note a.md:2 when the head moves the line may not exist\n",
        );
        const result = p.run(
            "post-findings",
            "7",
            FULL_SHA,
            findings,
            ...REPOSITORY,
        );
        expect(result.code).toBe(1);
        expect(result.stderr).toContain("judged again");
        const review = posted(p);
        expect(review.commit_id).toBe(FULL_SHA);
        expect(review.comments).toEqual([]);
        expect(review.body).toContain("a.md:2");
        expect(review.body).toContain("The head moved");
        expect(review.body).not.toContain("Outside the diff");
    });
});

describe("the verdict is set on the full head sha", () => {
    test("test_verdict_set_on_the_full_head_sha", () => {
        const p = platform();
        const result = p.run(
            "set-verdict",
            "7",
            FULL_SHA,
            "success",
            "no blocking",
            ...REPOSITORY,
        );
        expect(result.code, result.stdout + result.stderr).toBe(0);
        const statuses = wrote(p.calls(), "statuses");
        expect(statuses).toHaveLength(1);
        expect(statuses[0]).toContain(`statuses/${FULL_SHA}`);
        expect(statuses[0]).toContain("context=judge/verdict");
        expect(statuses[0]).toContain("state=success");
    });

    test("test_verdict_set_on_the_full_head_sha_detects_violation", () => {
        const p = platform({ head: OTHER_SHA });
        const moved = p.run(
            "set-verdict",
            "7",
            FULL_SHA,
            "success",
            "x",
            ...REPOSITORY,
        );
        expect(moved.code).toBe(1);
        expect(moved.stderr).toContain("judged again");
        const statuses = wrote(p.calls(), "statuses");
        expect(statuses).toHaveLength(1);
        expect(statuses[0]).toContain(`statuses/${FULL_SHA}`);
        expect(statuses[0]).not.toContain(OTHER_SHA);
        const short = p.run(
            "set-verdict",
            "7",
            "0123456",
            "success",
            "x",
            ...REPOSITORY,
        );
        expect(short.code).toBe(1);
        expect(short.stdout).toContain("full 40-digit");
        expect(wrote(p.calls(), "statuses")).toHaveLength(1);

        expect(verdictCallFaults("success", "x", FULL_SHA)).toEqual([]);
        expect(verdictCallFaults("maybe", "x", FULL_SHA)).not.toEqual([]);
        expect(verdictCallFaults("success", "", FULL_SHA)).not.toEqual([]);
        expect(verdictCallFaults("success", "a\nb", FULL_SHA)).not.toEqual([]);
        expect(
            verdictCallFaults("success", "x".repeat(141), FULL_SHA),
        ).not.toEqual([]);
        expect(verdictCallFaults("success", "x", "0123456")).not.toEqual([]);
    });

    test("a sha that is not a commit of the pull request is refused by both commands and nothing is posted", () => {
        const p = platform({ head: FULL_SHA, commits: [FULL_SHA] });
        const findings = write(
            p.dir,
            "findings",
            "note a.md:2 when it is another lot nothing is posted\n",
        );
        for (const judged of [OTHER_SHA, "a".repeat(40), "0".repeat(40)]) {
            const verdict = p.run(
                "set-verdict",
                "7",
                judged,
                "success",
                "x",
                ...REPOSITORY,
            );
            const review = p.run(
                "post-findings",
                "7",
                judged,
                findings,
                ...REPOSITORY,
            );
            expect(verdict.code).toBe(1);
            expect(review.code).toBe(1);
            expect(verdict.stdout).toContain("not a commit of pull request 7");
        }
        expect(
            p
                .calls()
                .filter((c) => c.includes("statuses") || c.includes("reviews")),
        ).toEqual([]);
    });

    test("the head of another open pull request is refused even among this one's commits", () => {
        const p = platform({
            commits: [FULL_SHA, OTHER_SHA],
            others: [[8, OTHER_SHA]],
        });
        const stacked = p.run(
            "set-verdict",
            "7",
            OTHER_SHA,
            "success",
            "x",
            ...REPOSITORY,
        );
        expect(stacked.code).toBe(1);
        expect(stacked.stdout).toContain("lots are not stacked");
        expect(wrote(p.calls(), "statuses")).toEqual([]);
    });

    test("a full list of 250 commits is said to be cut short and the head is accepted though the list lacks it", () => {
        const listed = Array.from({ length: 250 }, (_, n) =>
            (n + 1).toString(16).padStart(40, "0"),
        );
        const p = platform({ head: FULL_SHA, commits: listed });
        const unknown = p.run(
            "set-verdict",
            "7",
            OTHER_SHA,
            "success",
            "x",
            ...REPOSITORY,
        );
        expect(unknown.code).toBe(1);
        expect(unknown.stdout).toContain("at most 250 commits");
        expect(wrote(p.calls(), "statuses")).toEqual([]);
        const head = p.run(
            "set-verdict",
            "7",
            FULL_SHA,
            "success",
            "x",
            ...REPOSITORY,
        );
        expect(head.code, head.stdout + head.stderr).toBe(0);
    });

    test("a full list of open pull requests is said to be cut short", () => {
        const crowd: [number, string][] = Array.from(
            { length: OPEN_LISTED },
            (_, n) => [100 + n, (100 + n).toString(16).padStart(40, "0")],
        );
        const p = platform({ others: crowd });
        const refused = p.run(
            "set-verdict",
            "7",
            FULL_SHA,
            "success",
            "x",
            ...REPOSITORY,
        );
        expect(refused.code).toBe(1);
        expect(refused.stdout).toContain("cut at 200");
        expect(wrote(p.calls(), "statuses")).toEqual([]);
    });

    test("the proof mode writes the proof context and the real mode never does", () => {
        const p = platform();
        const proof = p.run(
            "set-verdict",
            "7",
            FULL_SHA,
            "pending",
            "x",
            "--proof",
            ...REPOSITORY,
        );
        expect(proof.code, proof.stdout + proof.stderr).toBe(0);
        const real = p.run(
            "set-verdict",
            "7",
            FULL_SHA,
            "pending",
            "x",
            ...REPOSITORY,
        );
        expect(real.code, real.stdout + real.stderr).toBe(0);
        const [first = "", second = ""] = wrote(p.calls(), "statuses");
        expect(first).toContain("context=judge/proof");
        expect(first).not.toContain("judge/verdict");
        expect(second).toContain("context=judge/verdict");
        expect(second).not.toContain("judge/proof");
    });
});

function numbers(changes: Record<string, string | number> = {}): string {
    const values = {
        ...Object.fromEntries(CLOSE_KEYS.map((k) => [k, 0])),
        ...changes,
    };
    return Object.entries(values)
        .map(([k, v]) => `${k}: ${String(v)}\n`)
        .join("");
}

describe("the close comment carries only numbers", () => {
    test("test_close_comment_posts_only_numbers", () => {
        const p = platform();
        const file = write(p.dir, "numbers", numbers({ tokens_author: 12 }));
        const result = p.run("close", "7", file, ...REPOSITORY);
        expect(result.code, result.stdout + result.stderr).toBe(0);
        const body = p.input();
        expect(closeCommentFaults(body)).toEqual([]);
        expect(body).toContain("tokens_author: 12");
    });

    test("test_close_comment_posts_only_numbers_detects_violation", () => {
        const p = platform();
        const bad = [
            `${numbers()}note: /home/x\n`,
            numbers().replace("rework_rounds: 0", "rework_rounds: many"),
            numbers().replace("rework_rounds: 0", "rework_rounds: ²"),
            numbers().replace(
                "rework_rounds: 0",
                `rework_rounds: ${"9".repeat(5000)}`,
            ),
            numbers().replace("rework_rounds: 0\n", ""),
            `${numbers()}tokens_author: 3\n`,
        ];
        for (const text of bad) {
            const result = p.run(
                "close",
                "7",
                write(p.dir, "numbers", text),
                ...REPOSITORY,
            );
            expect(result.code, text.slice(0, 60)).toBe(1);
            expect(result.stderr).toBe("");
        }
        expect(p.hasInput()).toBe(false);
        const wide = `\`\`\`lot-close\n${numbers().replace("rework_rounds: 0", "rework_rounds: ²")}\`\`\``;
        expect(
            closeCommentFaults(wide).some((f) => f.includes("whole number")),
        ).toBe(true);
    });

    test("a pull request argument that is not its number never reaches the platform", () => {
        const p = platform();
        const file = write(p.dir, "f", "");
        for (const bad of [
            "--edit-last",
            "-1",
            "https://example.test/o/r/pull/7",
            "7a",
            "",
        ]) {
            for (const command of [
                ["post-findings", bad, FULL_SHA, file],
                ["set-verdict", bad, FULL_SHA, "success", "x"],
                ["close", bad, file],
            ]) {
                expect(
                    p.run(...command, ...REPOSITORY).code,
                    command.join(" "),
                ).not.toBe(0);
            }
        }
        expect(p.calls()).toEqual([]);
    });
});

describe("the binary", () => {
    test("exits 2 on a wrong command line and 0 on a close through the stand-in", () => {
        const dir = freshDir();
        mkdirSync(join(dir, "x"));
        const stand = new StandIns(dir);
        stand.add("gh", STAND_IN);
        const bin = join(import.meta.dirname, "../src/bin/lots-tool.ts");
        expect(
            stand.run([process.execPath, bin, "close", "7a", "f"]).status,
        ).toBe(2);
        const file = write(dir, "numbers", numbers());
        const closed = stand.run([
            process.execPath,
            bin,
            "close",
            "7",
            file,
            "--repository",
            "o/r",
        ]);
        expect(closed.status, closed.stderr).toBe(0);
        expect(closed.stdout).toContain("close comment posted on 7");
    });
});
