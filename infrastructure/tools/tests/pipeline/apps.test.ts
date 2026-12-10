// A difference of an App is a failure, and of a merge setting a change.
import { expect } from "vitest";

import { appDifferences, checkApps } from "../../src/pipeline/apps.ts";
import { fake, variant } from "./support.ts";

const APP = {
    name: "demo",
    description: "A demo",
    default_permissions: { contents: "read", issues: "write" },
    default_events: ["push", "issues"],
};
const INSTALLATION = {
    app_slug: "demo",
    permissions: { issues: "write", contents: "read" },
    events: ["issues", "push"],
};
const PLATFORM_APP = {
    name: "demo",
    description: "A demo",
    permissions: { contents: "read", issues: "write" },
    events: ["push", "issues"],
};

async function appsRun(
    options: {
        app?: Record<string, unknown>;
        installations?: unknown[];
        file?: Record<string, unknown>;
    } = {},
) {
    const installations = options.installations ?? [INSTALLATION];
    const f = fake({
        respond: (call) => {
            if (call.program !== "gh") return undefined;
            if (call.line.includes("installations"))
                return {
                    stdout: installations
                        .map((i) => JSON.stringify(i))
                        .join("\n"),
                };
            return {
                stdout: JSON.stringify({ ...PLATFORM_APP, ...options.app }),
            };
        },
    });
    f.write("apps/demo.json", JSON.stringify({ ...APP, ...options.file }));
    return checkApps(f.context);
}

variant(
    "test_a_difference_of_an_app_is_a_failure_and_of_a_merge_setting_a_change_apps_match",
    async () => {
        const result = await appsRun();
        expect(result.code).toBe(0);
        expect(result.lines.join()).toContain(
            "Every App and installation matches",
        );
    },
    async () => {
        const result = await appsRun({ app: { name: "other" } });
        expect(result.code).toBe(1);
    },
);

variant(
    "test_an_app_declared_not_installed_has_no_installation_to_compare",
    async () => {
        const result = await appsRun({
            installations: [],
            file: { installed: false },
        });
        expect(result.code).toBe(0);
        expect(result.lines.join()).toContain(
            "Every App and installation matches",
        );
    },
    async () => {
        const result = await appsRun({ file: { installed: false } });
        expect(result.code).not.toBe(0);
        expect(result.lines.join()).toContain(
            "installed in the organization, but the file says it is not",
        );
    },
);

const CASES: [
    string,
    { app?: Record<string, unknown>; installations?: unknown[] },
    string,
][] = [
    ["none", { installations: [] }, "no installation in the organization"],
    [
        "permissions",
        {
            installations: [
                { ...INSTALLATION, permissions: { contents: "write" } },
            ],
        },
        "the installation was granted other permissions",
    ],
    [
        "events",
        { installations: [{ ...INSTALLATION, events: ["push"] }] },
        "the installation receives other events",
    ],
    ["name", { app: { name: "other" } }, "the App has another name"],
    [
        "description",
        { app: { description: "other" } },
        "the App has another description",
    ],
    [
        "permissions of the App",
        { app: { permissions: {} } },
        "the App asks for other permissions",
    ],
    [
        "events of the App",
        { app: { events: ["push"] } },
        "the App subscribes to other events",
    ],
    [
        "stranger",
        {
            installations: [
                INSTALLATION,
                { ...INSTALLATION, app_slug: "stranger" },
            ],
        },
        "apps/stranger.json: installed in the organization, but no file describes it",
    ],
];

variant(
    "test_a_difference_of_an_app_is_a_failure_and_of_a_merge_setting_a_change_one_line_each",
    async () => {
        for (const [label, given, expected] of CASES) {
            const result = await appsRun(given);
            expect(result.code, label).toBe(1);
            expect(result.lines.join("\n"), label).toContain(expected);
            expect(result.lines.join("\n"), label).not.toContain(
                "Every App and installation matches",
            );
        }
    },
    () => {
        expect(
            appDifferences({ demo: APP }, [INSTALLATION], () => PLATFORM_APP),
        ).toEqual([]);
    },
);

variant(
    "test_a_difference_of_an_app_is_a_failure_and_of_a_merge_setting_a_change",
    async () => {
        // The plan fails when an App differs, whatever the plan found; the summary says why.
        const result = await appsRun({ app: { name: "other" } });
        expect(result.code).toBe(1);
        expect(result.lines.join()).toContain("another name");
    },
    async () => {
        expect((await appsRun()).code).toBe(0);
    },
);

variant(
    "test_a_tree_without_apps_has_nothing_to_compare",
    async () => {
        const f = fake();
        const result = await checkApps(f.context);
        expect(result).toEqual({
            code: 0,
            lines: ["No App is described here."],
        });
        expect(f.callsOf("gh")).toEqual([]);
    },
    async () => {
        const f = fake();
        f.write("apps/demo.json", JSON.stringify(APP));
        await checkApps(f.context);
        expect(f.callsOf("gh").length).toBeGreaterThan(0);
    },
);
