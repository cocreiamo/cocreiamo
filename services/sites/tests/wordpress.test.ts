import { describe, expect, test } from "vitest";

import {
    SECRETS,
    branchName,
    buildPlan,
    deployPlan,
    packPlan,
    packedFiles,
    parseBoolean,
    parsePhase,
    quotedPath,
    type Secrets,
} from "../src/wordpress.ts";

const secrets = Object.fromEntries(SECRETS.map((name) => [name, `${name.toLowerCase()}-value`])) as Secrets;
const input = {
    theme: "wp-content/themes/t",
    secrets: { ...secrets, DEPLOY_PATH: "/srv/site" },
    composer: true,
    branch: "main",
    keyFile: "/k",
};

describe("aWordPressThemeIsBuiltLintedAndPackedFromItsLockFile", () => {
    test("test_a_wordpress_theme_is_built_linted_and_packed_from_its_lock_file", () => {
        const steps = buildPlan({ project: "wp", theme: "t", phpFiles: ["a.php", "inc/b.php"] });
        expect(steps.map((s) => [s.program, s.args[0]])).toEqual([
            ["npm", "ci"],
            ["npm", "run"],
            ["php", "-l"],
            ["php", "-l"],
        ]);
        expect(steps.every((s) => s.cwd === "wp/t")).toBe(true);
        const pack = packPlan({ project: "wp", theme: "t", output: "/o.tgz", scripts: ["a.min.js"] });
        expect(pack.args).toEqual(["czf", "/o.tgz", "t/theme/style.css", "t/theme/style-editor.css", "t/theme/js/a.min.js"]);
        expect(packedFiles("t", [])).toHaveLength(2);
    });
    test("test_a_wordpress_theme_is_built_linted_and_packed_from_its_lock_file_detects_violation", () => {
        expect(() => packPlan({ project: "wp", theme: "t", output: "/o", scripts: [] })).toThrow(/scripts/);
    });
});

describe("aWordPressDeployRunsItsStepsOnEachSideOfTheCopy", () => {
    test("test_a_wordpress_deploy_runs_its_steps_on_each_side_of_the_copy", () => {
        const before = deployPlan("before", input);
        expect(before.map((s) => s.label)).toEqual(["Pull the sources on the server", "Install the PHP dependencies on the server"]);
        expect(before[0]?.args.at(-1)).toContain("git reset --hard origin/main");
        expect(before[1]?.input).toContain("composer install");
        expect(deployPlan("before", { ...input, composer: false })).toHaveLength(1);
        const after = deployPlan("after", input);
        expect(after).toHaveLength(1);
        expect(after[0]?.args.at(-1)).toContain("wp cache flush");
        expect(JSON.stringify(before)).not.toContain("server_ssh_key-value");
    });
    test("test_a_wordpress_deploy_runs_its_steps_on_each_side_of_the_copy_detects_violation", () => {
        expect(() => quotedPath("a'b")).toThrow(/DEPLOY_PATH/);
        expect(() => quotedPath("")).toThrow(/DEPLOY_PATH/);
        expect(() => branchName("main; rm -rf /")).toThrow(/branch/);
        expect(() => parsePhase("during")).toThrow(/phase/);
        expect(() => parseBoolean("composer", "yes")).toThrow(/composer/);
        expect(parseBoolean("composer", "false")).toBe(false);
        expect(parsePhase("after")).toBe("after");
    });
});
