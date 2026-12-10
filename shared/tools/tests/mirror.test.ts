// The mirror of a component and the import of its pull requests, run against stand-ins for `java`
// (Copybara), `gh` and the jar, in a real git repository.
import { rmSync } from "node:fs";
import { join, resolve } from "node:path";
import { afterEach, beforeEach, describe, expect, test } from "vitest";

import { gitTokenEnvironment } from "../src/lib/run.ts";
import { git, scratch } from "./helpers/scratch-repo.ts";
import { StandIns } from "./helpers/standins.ts";

const MIRROR = resolve(
    import.meta.dirname,
    "..",
    "src",
    "bin",
    "components-update-mirror.ts",
);
const IMPORTS = resolve(
    import.meta.dirname,
    "..",
    "src",
    "bin",
    "components-update-imports.ts",
);

let directory = "";
let repo = "";
let stand: StandIns;

beforeEach(() => {
    directory = scratch();
    repo = join(directory, "repo");
    git(directory, "init", "-q", "-b", "main", repo);
    stand = new StandIns(join(directory, "stand"));
    stand.add("copybara_deploy.jar");
    stand.add(
        "java",
        'exit "$(cat "$FAKE_DIR/java_exit" 2>/dev/null || echo 0)"',
    );
    stand.file("java_exit", "0\n");
});
afterEach(() => {
    rmSync(directory, { recursive: true, force: true });
});

const runMirror = (token?: string) =>
    stand.run([process.execPath, MIRROR, "anima"], {
        cwd: repo,
        env: token === undefined ? {} : { MIRROR_TOKEN: token },
    });

function stubGh(state: string, comments: string): void {
    stand.add(
        "gh",
        `case "$*" in
  "pr list --repo cocreiamo/anima --label import"*) echo '[{"number":5}]';;
  "pr list --repo cocreiamo/cocreiamo --head import/anima-pr-5 --state all --json state") echo '[{"state":"${state}"}]';;
  "pr list --repo cocreiamo/cocreiamo --head import/anima-pr-5 --state all --json url") echo '[{"url":"https://example.invalid/1"}]';;
  "pr view 5 --repo cocreiamo/anima --json comments") echo '${comments}';;
esac`,
    );
}

const runImports = (token = "t") =>
    stand.run([process.execPath, IMPORTS, "anima"], {
        cwd: repo,
        env: { MIRROR_TOKEN: token },
    });
const writes = () =>
    stand.calls("gh").filter((call) => /^pr (close|comment)/.test(call));

describe("the token reaches git through the environment", () => {
    test("the header is the token in basic authorization, and the count is the next free index", () => {
        const env = gitTokenEnvironment("t0k", { GIT_CONFIG_COUNT: "2" });
        expect(env).toEqual({
            GIT_CONFIG_KEY_2: "http.https://github.com/.extraheader",
            GIT_CONFIG_VALUE_2: `Authorization: basic ${Buffer.from("x-access-token:t0k").toString("base64")}`,
            GIT_CONFIG_COUNT: "3",
        });
        expect(gitTokenEnvironment("t0k", {})["GIT_CONFIG_COUNT"]).toBe("1");
    });
});

describe("components:update-mirror", () => {
    test("mirrors the whole snapshot, with the committer and the output root", () => {
        const result = runMirror();
        expect(result.status, result.stderr).toBe(0);
        const [call] = stand.calls("java");
        expect(call).toContain("migrate");
        expect(call).toContain(
            "copy.bara.sky anima --force --git-committer-name Cocreiamo Mirror",
        );
        expect(call).toContain("--output-root");
    });

    test("an exit of 4 from Copybara is nothing to push, and any other failure is the exit of the task", () => {
        stand.file("java_exit", "4\n");
        const nothing = runMirror();
        expect(nothing.status).toBe(0);
        expect(nothing.stdout).toContain(
            "anima: nothing to push, the mirror already holds the same files",
        );
        stand.file("java_exit", "3\n");
        expect(runMirror().status).toBe(3);
    });
});

describe("components:update-imports", () => {
    test("a pull request merged in the monorepo is closed on the mirror, and Copybara does not run", () => {
        stubGh("MERGED", '{"comments":[]}');
        expect(runImports().status).toBe(0);
        expect(writes()).toHaveLength(1);
        expect(writes()[0]).toContain(
            "pr close 5 --repo cocreiamo/anima --comment Merged in the monorepo as https://example.invalid/1",
        );
        expect(stand.calls("java")).toEqual([]);
    });

    test("an imported pull request is announced once", () => {
        stubGh("OPEN", '{"comments":[]}');
        expect(runImports().status).toBe(0);
        expect(stand.calls("java")).toHaveLength(1);
        expect(writes()[0]).toContain(
            "pr comment 5 --repo cocreiamo/anima --body <!-- imported-into-the-monorepo -->",
        );
        const announced =
            '{"comments":[{"body":"<!-- imported-into-the-monorepo -->\\nx"}]}';
        stand.file("java_exit", "4\n");
        stubGh("OPEN", announced);
        const before = writes().length;
        expect(runImports().status).toBe(0);
        expect(writes()).toHaveLength(before);
    });

    test("a failed import is reported and does not stop the others", () => {
        stubGh("OPEN", '{"comments":[]}');
        stand.file("java_exit", "2\n");
        const result = runImports();
        expect(result.status).toBe(0);
        expect(result.stderr).toContain(
            "cocreiamo/anima#5: the import failed with 2",
        );
        expect(writes()).toEqual([]);
    });

    test("without the token the command stops before it reads anything", () => {
        stubGh("OPEN", '{"comments":[]}');
        const result = stand.run([process.execPath, IMPORTS, "anima"], {
            cwd: repo,
            env: { MIRROR_TOKEN: "" },
        });
        expect(result.status).toBe(1);
        expect(result.stderr).toContain("MIRROR_TOKEN");
        expect(stand.calls("gh")).toEqual([]);
    });
});
