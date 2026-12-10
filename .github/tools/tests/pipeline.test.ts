import { commandRunner } from "../../../shared/core/src/process.ts";
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { describe, expect, test } from "vitest";

import {
    handoverChangedOutput,
    isNotEmpty,
    summaryFoundOutput,
} from "../src/pipeline.ts";
import { describeImage, digestOf, nameOf } from "../src/release.ts";
import { trivyArguments } from "../src/trivy.ts";
import { scanTargets, targetsOutput } from "../src/zap.ts";

const digest = `sha256:${"a".repeat(64)}`;

describe("the summary the plan wrote", () => {
    test("is found when the file has content, and not when it is empty or absent (the companion)", () => {
        const folder = mkdtempSync(join(tmpdir(), "summary-"));
        writeFileSync(join(folder, "full.md"), "x");
        writeFileSync(join(folder, "empty.md"), "");
        expect(summaryFoundOutput(join(folder, "full.md"))).toBe(
            "found=true\n",
        );
        expect(summaryFoundOutput(join(folder, "empty.md"))).toBe(
            "found=false\n",
        );
        expect(isNotEmpty(join(folder, "absent.md"))).toBe(false);
        rmSync(folder, { recursive: true });
    });
});

const git = (directory: string, ...args: string[]): void => {
    const result = commandRunner.run("git", ["-C", directory, ...args], {
        env: {
            ...process.env,
            GIT_AUTHOR_NAME: "t",
            GIT_AUTHOR_EMAIL: "t@example.invalid",
            GIT_COMMITTER_NAME: "t",
            GIT_COMMITTER_EMAIL: "t@example.invalid",
        },
    });
    if (result.status !== 0)
        throw new Error(`git ${args.join(" ")} failed: ${result.stderr}`);
};

describe("a handover", () => {
    test("is changed when the last commit touches its folder, and not when it touches another", () => {
        const directory = mkdtempSync(join(tmpdir(), "handover-"));
        const created = commandRunner.run("git", [
            "init",
            "-q",
            "-b",
            "main",
            directory,
        ]);
        if (created.status !== 0)
            throw new Error(`git init failed: ${created.stderr}`);
        mkdirSync(join(directory, "secrets/handovers"), { recursive: true });
        writeFileSync(join(directory, "secrets/handovers/a"), "1");
        writeFileSync(join(directory, "other"), "1");
        git(directory, "add", "-A");
        git(directory, "commit", "-q", "-m", "first");
        writeFileSync(join(directory, "other"), "2");
        git(directory, "commit", "-q", "-am", "second");
        expect(handoverChangedOutput(directory)).toBe("");
        writeFileSync(join(directory, "secrets/handovers/a"), "2");
        git(directory, "commit", "-q", "-am", "third");
        expect(handoverChangedOutput(directory)).toBe("changed=true\n");
        rmSync(directory, { recursive: true, force: true });
    });
});

describe("the image of a release", () => {
    test("is described by the digest of the source and the name of the target without its tag", () => {
        const source = `ghcr.io/cocreiamo/candidates/app@${digest}`;
        expect(digestOf(source)).toBe(digest);
        expect(nameOf("ghcr.io/cocreiamo/app:1.2.3")).toBe(
            "ghcr.io/cocreiamo/app",
        );
        expect(describeImage(source, "ghcr.io/cocreiamo/app:1.2.3")).toBe(
            `digest=${digest}\nname=ghcr.io/cocreiamo/app\n`,
        );
    });

    test("is refused when the source has no digest or the target is not the organization's (the companion)", () => {
        expect(() => digestOf("ghcr.io/cocreiamo/app:latest")).toThrow(
            /by its digest/,
        );
        expect(() => nameOf("docker.io/library/app:1")).toThrow(
            /of the organization/,
        );
    });
});

describe("the scan of the infrastructure", () => {
    test("runs the image it is given on the workspace, and reports in SARIF", () => {
        const args = trivyArguments(
            "ghcr.io/aquasecurity/trivy@sha256:x",
            "/work/space",
        );
        expect(args.slice(0, 7)).toEqual([
            "run",
            "--rm",
            "--volume",
            "/work/space:/work",
            "--workdir",
            "/work",
            "ghcr.io/aquasecurity/trivy@sha256:x",
        ]);
        expect(args).toContain("sarif");
        expect(args.at(-1)).toBe("infrastructure");
    });
});

describe("the targets of the scan of the sites", () => {
    test("are the audiences of the Workers and the URLs of the sites, sorted and without repeats", () => {
        expect(
            scanTargets(
                "https://b.example https://a.example https://b.example",
                ["https://w.example"],
            ),
        ).toEqual([
            "https://a.example",
            "https://b.example",
            "https://w.example",
        ]);
        expect(targetsOutput(undefined)).toBe(
            'targets=["https://cache.cocreiamo.com","https://status.cocreiamo.com"]\n',
        );
    });

    test("refuse a URL that is not https with a plain host and path (the companion)", () => {
        expect(() => scanTargets("http://a.example", [])).toThrow(
            /not an https URL/,
        );
        expect(() => scanTargets("https://a.example/?q=1", [])).toThrow(
            /not an https URL/,
        );
    });
});
