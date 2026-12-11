// The hooks of an agent session that stand between it and an irreversible act, a lost heavy run and a heavy
// local verification, and the check of the default licence: each is a table of refused and allowed commands
// (or files) and the companion that feeds the same check a stand-in that answers the opposite.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { afterEach, beforeEach, describe, expect, test } from "vitest";

import { fitness } from "../../../core/src/testing.ts";
import { doorHook, doorHookOf } from "../../src/lib/hook-door.ts";
import { heavyRunHook } from "../../src/lib/hook-heavy-run.ts";
import {
    BREAK_GLASS,
    refuseHeavyLocalRun,
} from "../../src/lib/hook-local-heavy.ts";
import { refuseHookBypass } from "../../src/lib/hook-bypass.ts";
import { licenceFaults } from "../../src/lib/licence-default.ts";
import { readDoors } from "../../src/lib/standards.ts";
import {
    allMismatched,
    cases,
    inverted,
    mismatches,
    refusedBy,
    type Table,
} from "../helpers/hook-judging.ts";

const ROOT = join(import.meta.dirname, "../../../..");

function companion(table: Table) {
    return {
        input: { ...table, judge: inverted(table.judge) },
        violations: allMismatched(table.refused, table.allowed),
    };
}

// ---- a one-way door is refused without a decision of the founder for the session ----------

const DOORS = readDoors(
    "one-way-doors.toml",
    readFileSync(join(ROOT, "shared/standards/one-way-doors.toml"), "utf8"),
);
const decided = (fields: Record<string, string | string[]>) => () => [fields];
const GRANT = {
    words: "«sì, cancella»",
    authorises: ["delete:session"],
    status: "decided",
};

const DOOR_REFUSED = [
    "gh repo edit org/repo --visibility public",
    "gh release create v1",
    "podman push localhost/image registry.example/org/image:1",
    "tofu apply -auto-approve",
    "gh release delete v1",
    "gh api -X DELETE repos/org/repo/branches/main/protection",
    "gh api --method=patch repos/org/repo -f description=x",
    "git push origin --delete feat/x",
    "kubectl apply -f x.yaml",
    "cd x && gh release create v2",
    "bash -c 'tofu apply'",
];
const DOOR_ALLOWED = [
    "git status",
    "git commit -m 'document gh release create and tofu apply'",
    "echo gh repo edit --visibility public",
    "grep -r 'tofu apply' .",
    "gh pr create --title t --body 'never run tofu apply here'",
    "gh pr view 3",
    "git push origin feat/x",
    "gh api repos/org/repo/issues/3/labels -X POST -f labels[]=x",
];

const doors = table0();
function table0(): Table {
    return {
        judge: refusedBy(
            doorHook(
                () => DOORS,
                () => [],
            ),
        ),
        refused: cases(DOOR_REFUSED),
        allowed: cases(DOOR_ALLOWED),
    };
}

describe("a one-way door needs a decision for the session", () => {
    test("test_door_command_is_refused_without_session_decision_by_the_decisions_of_the_repository", () => {
        const real = refusedBy(doorHookOf(ROOT));
        for (const command of ["gh release create v1", "tofu apply"])
            expect(real(command), command).toBe(true);
        expect(real("git status")).toBe(false);
    });

    test("a decision that carries the founder's words and the door opens it, and nothing else does", () => {
        const opens = refusedBy(doorHook(() => DOORS, decided(GRANT)));
        expect(opens("gh release delete v1")).toBe(false);
        expect(opens("gh release create v1")).toBe(true);
        const noWords = refusedBy(
            doorHook(() => DOORS, decided({ ...GRANT, words: "" })),
        );
        expect(noWords("gh release delete v1")).toBe(true);
        const awaiting = refusedBy(
            doorHook(
                () => DOORS,
                decided({ ...GRANT, status: "awaiting-confirmation" }),
            ),
        );
        expect(awaiting("gh release delete v1")).toBe(true);
        const forPath = refusedBy(
            doorHook(
                () => DOORS,
                decided({ ...GRANT, authorises: ["delete:ci.yml"] }),
            ),
        );
        expect(forPath("gh release delete v1")).toBe(true);
    });

    test("the refusal names the door and says what to do, on one line", () => {
        const reason = doorHook(
            () => DOORS,
            () => [],
        ).judge([{ words: ["gh", "release", "create", "v1"], inLoop: false }]);
        expect(reason).toContain("publish");
        expect(reason).toContain("publish:session");
        expect(reason?.split("\n")).toHaveLength(1);
    });
});

fitness("doorCommandIsRefusedWithoutSessionDecision", {
    check: mismatches,
    conforming: doors,
    violating: companion(doors),
});

// ---- a push is refused while a heavy run of the branch is in progress ------------------------

const RUN = "https://github.com/org/repo/actions/runs/1";
const seen: (string | undefined)[] = [];
const building = heavyRunHook((branch) => {
    seen.push(branch);
    return [RUN];
});
const idle = heavyRunHook(() => []);

const PUSH_REFUSED = [
    "git push",
    "git push origin feat/x",
    "git push -u origin HEAD",
    "git push origin HEAD:refs/heads/feat/x",
    "cd x && git push",
    "gh pr ready --undo",
    "gh pr ready 12 --undo",
    "gh pr convert-to-draft 12",
    "bash -c 'git push'",
];
const PUSH_ALLOWED = [
    "git push --dry-run",
    "git status",
    "git pull",
    "gh pr ready 12",
    "gh pr view 12",
    "gh pr checks 12",
];
const pushes: Table = {
    judge: refusedBy(building),
    refused: cases(PUSH_REFUSED),
    allowed: cases(PUSH_ALLOWED),
};

describe("a push waits for the heavy run of its branch", () => {
    test("test_a_push_is_refused_while_a_heavy_run_of_the_branch_is_in_progress_naming_the_run", () => {
        const reason = building.judge([
            { words: ["git", "push", "origin", "feat/x"], inLoop: false },
        ]);
        expect(reason).toContain(RUN);
        expect(seen.at(-1)).toBe("feat/x");
    });

    test("with no heavy run in progress every command passes", () => {
        const judge = refusedBy(idle);
        for (const command of [...PUSH_REFUSED, ...PUSH_ALLOWED])
            expect(judge(command), command).toBe(false);
    });
});

fitness("aPushIsRefusedWhileAHeavyRunOfTheBranchIsInProgress", {
    check: mismatches,
    conforming: pushes,
    violating: companion(pushes),
});

// ---- an agent session runs no heavy verification locally -----------------------------------------

const LOCAL_REFUSED = [
    "vitest",
    "npx vitest",
    "npx vitest run",
    "vitest run --coverage",
    "vitest run shared/tools/tests",
    "npx vitest related --run",
    "npm test",
    "pnpm run test",
    "pnpm exec vitest",
    "mise run check",
    "mise run typed:check",
    "mise run test",
    "mise run //shared:check",
    "mise run //shared:test",
    "mise run bazel:test",
    "mise exec -- vitest",
    "mise exec -- bazel test //...",
    "bazel build //...",
    "bazel test //shared/tools:all",
    "bazelisk build //x",
    "bazel run //shared/tools:hooks_test",
    "bazel --output_base=/tmp/x build //...",
    "cd shared/tools && npx vitest",
    "bash -c 'vitest run'",
];
const LOCAL_ALLOWED = [
    "npx vitest related shared/tools/src/lib/hooks.ts --run",
    "vitest related a.ts b.ts --run",
    "vitest run shared/tools/tests/tree/hooks.test.ts",
    "npx vitest run shared/tools/tests/a.test.ts shared/tools/tests/b.test.ts",
    "tsc --noEmit -p shared/tools",
    "npx tsc --noEmit -p shared/tools",
    "bazel query //...",
    "bazel info workspace",
    "bazel run //tools:format",
    "mise run format",
    "mise run generate",
    "mise run licenses:check",
    "git status",
    "npm install",
];
const local: Table = {
    judge: refusedBy(refuseHeavyLocalRun),
    refused: cases(LOCAL_REFUSED),
    allowed: cases(LOCAL_ALLOWED),
};

describe("an agent session leaves the heavy verification to CI", () => {
    let before: string | undefined;
    beforeEach(() => {
        before = process.env[BREAK_GLASS];
        delete process.env[BREAK_GLASS];
    });
    afterEach(() => {
        if (before === undefined) delete process.env[BREAK_GLASS];
        else process.env[BREAK_GLASS] = before;
    });

    test("test_an_agent_session_runs_only_the_tests_of_the_files_it_touched_with_a_message_to_push", () => {
        const reason = refuseHeavyLocalRun.judge([
            { words: ["mise", "run", "check"], inLoop: false },
        ]);
        expect(reason).toContain("let CI judge");
        expect(reason?.split("\n")).toHaveLength(1);
    });

    test("an owner lifts it with the break-glass of the session", () => {
        process.env[BREAK_GLASS] = "1";
        expect(refusedBy(refuseHeavyLocalRun)("mise run check")).toBe(false);
    });
});

fitness("anAgentSessionRunsOnlyTheTestsOfTheFilesItTouched", {
    check: mismatches,
    conforming: local,
    violating: companion(local),
});

// ---- a hook bypass is refused ----------------------------------------------------------------------

const BYPASS_REFUSED = [
    "git commit --no-verify -m x",
    "git commit -n -m x",
    "git commit -anm x",
    "git push --no-verify",
    "git -c core.hooksPath=/dev/null commit -m x",
    "git -c core.hooksPath=/tmp/none push",
    "git -c core.hookspath= commit -m x",
    "git config core.hooksPath /dev/null",
    "git config --global core.hooksPath ~/hooks",
    "LEFTHOOK=0 git commit -m x",
    "env LEFTHOOK=0 git commit -m x",
    "export LEFTHOOK=0",
    "lefthook uninstall",
    "GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=core.hooksPath GIT_CONFIG_VALUE_0=/dev/null git commit -m x",
    "export GIT_CONFIG_KEY_0=core.hookspath",
    "GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=user.name GIT_CONFIG_VALUE_0=x git commit -m x",
    "GIT_CONFIG_COUNT=0 git commit -m x",
    "GIT_CONFIG_GLOBAL=/dev/null git commit -m x",
    "GIT_CONFIG_GLOBAL=/tmp/gitconfig git commit -m x",
    "GIT_CONFIG_SYSTEM=/tmp/gitconfig git push",
    "export GIT_CONFIG_GLOBAL=/tmp/x",
    "env GIT_CONFIG_SYSTEM=/dev/null git commit -m x",
    "env GIT_CONFIG_KEY_1=core.hooksPath git commit -m x",
    "GIT_CONFIG_PARAMETERS=\"'core.hooksPath=/dev/null'\" git commit -m x",
    "echo exit 0 > .git/hooks/pre-commit",
    "echo x >> shared/lefthook.yml",
    "rm .git/hooks/pre-commit",
    "chmod -x .git/hooks/pre-commit",
    "sed -i s/a/b/ lefthook.yml",
    "mv lefthook.yml /tmp/x",
    "cp /dev/null .git/hooks/commit-msg",
    "tee .git/hooks/pre-push",
    "cd x && rm /repo/.git/hooks/post-merge",
    "cd x && git commit --no-verify -m y",
    "bash -c 'git commit --no-verify -m y'",
];
const BYPASS_ALLOWED = [
    "git commit -m x",
    "git commit -am 'a fix'",
    "git commit -m 'never use --no-verify'",
    "git push origin feat/x",
    "git -c user.name=x commit -m y",
    "git -c core.hooksPath=.git/hooks commit -m x",
    "git config core.hooksPath",
    "git config --unset core.hooksPath",
    "git config --get core.hooksPath",
    "LEFTHOOK=1 git commit -m x",
    "lefthook install",
    "echo LEFTHOOK=0",
    "GIT_AUTHOR_NAME=x git commit -m y",
    "cat .git/hooks/pre-commit",
    "ls .git/hooks",
    "cat shared/lefthook.yml",
    "echo x > notes.txt",
    "cp a.txt b.txt",
    "git diff -- shared/lefthook.yml",
];
const bypass: Table = {
    judge: refusedBy(refuseHookBypass),
    refused: cases(BYPASS_REFUSED),
    allowed: cases(BYPASS_ALLOWED),
};

describe("a hook is fixed, never bypassed", () => {
    let before: string | undefined;
    beforeEach(() => {
        before = process.env[BREAK_GLASS];
        delete process.env[BREAK_GLASS];
    });
    afterEach(() => {
        if (before === undefined) delete process.env[BREAK_GLASS];
        else process.env[BREAK_GLASS] = before;
    });

    test("test_a_hook_bypass_is_refused_to_an_agent_session_unless_an_owner_lifts_it", () => {
        process.env[BREAK_GLASS] = "1";
        expect(refusedBy(refuseHookBypass)("git commit --no-verify")).toBe(
            false,
        );
    });
});

fitness("aHookBypassIsRefusedToAnAgentSession", {
    check: mismatches,
    conforming: bypass,
    violating: companion(bypass),
});

// ---- a licence that is not the default declares its departure -----------------------------------

const REUSE = [
    "REUSE.toml",
    "anima/REUSE.toml",
    "releases/REUSE.toml",
    "www/REUSE.toml",
];
const real = new Map(
    REUSE.map(
        (path) => [path, readFileSync(join(ROOT, path), "utf8")] as const,
    ),
);
const annotation = (licence: string, precedence = "aggregate") =>
    `[[annotations]]\npath = "**"\nprecedence = "${precedence}"\nSPDX-FileCopyrightText = "x"\nSPDX-License-Identifier = ${licence}\n`;
const DECLARED =
    "# Departs from AGPL-3.0-or-later: this folder is released as a library.\n";

describe("the default licence", () => {
    test("test_a_repository_licence_that_is_not_the_default_declares_its_departure_in_the_file_that_states_it", () => {
        const files = (text: string) => new Map([["x/REUSE.toml", text]]);
        expect(licenceFaults(files(annotation('"AGPL-3.0-or-later"')))).toEqual(
            [],
        );
        expect(licenceFaults(files(DECLARED + annotation('"MIT"')))).toEqual(
            [],
        );
        expect(licenceFaults(files(annotation('"MIT"', "override")))).toEqual(
            [],
        );
        expect(licenceFaults(files(annotation('"MIT"')))).toHaveLength(1);
        expect(
            licenceFaults(files(annotation('["AGPL-3.0-or-later", "MIT"]'))),
        ).toHaveLength(1);
        expect(
            licenceFaults(
                files(
                    "# Departs from AGPL-3.0-or-later: no.\n" +
                        annotation('"MIT"'),
                ),
            ),
        ).toHaveLength(1);
    });
});

fitness("aRepositoryLicenceThatIsNotTheDefaultDeclaresItsDeparture", {
    check: licenceFaults,
    conforming: real,
    violating: {
        input: new Map([["lib/REUSE.toml", annotation('"Apache-2.0"')]]),
        violations: [
            'lib/REUSE.toml states Apache-2.0 and does not declare the departure from AGPL-3.0-or-later (a comment line "# Departs from AGPL-3.0-or-later: <reason>")',
        ],
    },
});
