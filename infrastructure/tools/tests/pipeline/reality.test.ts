// The reverse check: what exists on a platform, compared with what the states hold and the register
// declares. The inventories are written here as the platforms answer; nothing real is called.
import { expect, test } from "vitest";

import { fitness } from "../../../../shared/core/src/testing.ts";
import { reality as facts } from "../../src/generated/reality.ts";
import {
    type Found,
    type Inventory,
    canonical,
    foundOfAssets,
    heldOf,
    publicLine,
    reality,
    unaccounted,
} from "../../src/pipeline/reality.ts";
import { fake } from "./support.ts";

const ID = "tenant-project-1";
const NUMBER = "111111111111";

const asset = (
    assetType: string,
    name: string,
    parentFullResourceName = `//cloudresourcemanager.googleapis.com/projects/${ID}`,
) => ({
    assetType,
    name,
    parentFullResourceName,
    project: `projects/${NUMBER}`,
});

const PROJECT = asset(
    "cloudresourcemanager.googleapis.com/Project",
    `//cloudresourcemanager.googleapis.com/projects/${ID}`,
    "//cloudresourcemanager.googleapis.com/folders/1",
);
const SERVICE = asset(
    "run.googleapis.com/Service",
    `//run.googleapis.com/projects/${ID}/locations/europe-west1/services/gtm-server`,
);
const REVISION = asset(
    "run.googleapis.com/Revision",
    `//run.googleapis.com/projects/${ID}/locations/europe-west1/revisions/gtm-server-00007-rk5`,
    SERVICE.name,
);
const DEFAULT_BUCKET = asset(
    "logging.googleapis.com/LogBucket",
    `//logging.googleapis.com/projects/${NUMBER}/locations/global/buckets/_Default`,
);
const BIGQUERY = asset(
    "serviceusage.googleapis.com/Service",
    `//serviceusage.googleapis.com/projects/${NUMBER}/services/bigquery.googleapis.com`,
);
const RUN_API = asset(
    "serviceusage.googleapis.com/Service",
    `//serviceusage.googleapis.com/projects/${NUMBER}/services/run.googleapis.com`,
);
const SECRET = asset(
    "secretmanager.googleapis.com/Secret",
    `//secretmanager.googleapis.com/projects/${NUMBER}/secrets/backup-age-identity`,
);

const STATE = {
    values: {
        root_module: {
            resources: [
                {
                    type: "google_project",
                    values: { project_id: ID, number: NUMBER },
                },
                {
                    type: "google_project_service",
                    values: { project: ID, service: "run.googleapis.com" },
                },
            ],
            child_modules: [
                {
                    resources: [
                        {
                            type: "google_cloud_run_v2_service",
                            values: {
                                project: ID,
                                location: "europe-west1",
                                name: "gtm-server",
                            },
                        },
                    ],
                },
            ],
        },
    },
};

const BY_HAND = [
    {
        platform: "google" as const,
        kind: "secretmanager.googleapis.com/Secret",
        name: "secrets/backup-age-identity",
        what: "the identity of the backup",
    },
];

const inventory = (...assets: ReturnType<typeof asset>[]): Inventory => ({
    found: foundOfAssets(assets),
    projects: new Map([[ID, NUMBER]]),
});

const check = (input: { inventory: Inventory; states: unknown[] }): string[] =>
    unaccounted(
        input.inventory,
        heldOf(input.states, facts.named, input.inventory.projects),
        facts,
        BY_HAND,
    ).map((f) => `${f.platform} ${f.kind}`);

const EVERYTHING = [
    PROJECT,
    SERVICE,
    REVISION,
    DEFAULT_BUCKET,
    BIGQUERY,
    RUN_API,
    SECRET,
];

// A Cloud Run service made in the console, in the project of a tenant, that no state holds: the
// case of 2026-12-10, which the plan of every unit could not see.
fitness("everyResourceThatExistsIsHeldOrDeclared", {
    check,
    conforming: { inventory: inventory(...EVERYTHING), states: [STATE] },
    violating: {
        input: {
            inventory: inventory(...EVERYTHING),
            states: [
                {
                    values: {
                        root_module: {
                            resources: STATE.values.root_module.resources,
                        },
                    },
                },
            ],
        },
        violations: [
            "google run.googleapis.com/Service",
            "google run.googleapis.com/Revision",
        ],
    },
});

test("a project written by its id or by its number is the same project", () => {
    const projects = new Map([[ID, NUMBER]]);
    expect(
        canonical(
            `//iam.googleapis.com/policies/cloudresourcemanager.googleapis.com%2Fprojects%2F${ID}/denypolicies/x`,
            projects,
        ),
    ).toBe(
        `//iam.googleapis.com/policies/cloudresourcemanager.googleapis.com%2Fprojects%2F${NUMBER}/denypolicies/x`,
    );
    expect(canonical(`//x/projects/${ID}`, projects)).toBe(
        `//x/projects/${NUMBER}`,
    );
});

test("a kind the platform turns on by itself is never reported, one turned on by hand is", () => {
    const found = check({
        inventory: inventory(
            PROJECT,
            BIGQUERY,
            asset(
                "serviceusage.googleapis.com/Service",
                `//serviceusage.googleapis.com/projects/${NUMBER}/services/pubsub.googleapis.com`,
            ),
        ),
        states: [STATE],
    });
    expect(found).toEqual(["google serviceusage.googleapis.com/Service"]);
});

test("a resource under a parent nobody holds is reported with it", () => {
    const found = check({
        inventory: inventory(REVISION),
        states: [],
    });
    expect(found).toEqual(["google run.googleapis.com/Revision"]);
});

test("the public line names the kind and a digest, never the name", () => {
    const line = publicLine({
        platform: "google",
        kind: "run.googleapis.com/DomainMapping",
        name: "//run.googleapis.com/projects/p/locations/l/domainmappings/metrics.example.org",
        parent: "",
    } satisfies Found);
    expect(line).toMatch(
        /^google run\.googleapis\.com\/DomainMapping #[0-9a-f]{12}$/,
    );
    expect(line).not.toContain("example");
});

test("the command fails, says what it found and seals the names", async () => {
    const f = fake({
        env: { CLOUDFLARE_API_TOKEN: "t", GH_TOKEN: "g" },
        respond: (call) => {
            if (call.program === "gcloud")
                return { stdout: JSON.stringify([PROJECT, SERVICE]) };
            if (call.program === "terragrunt")
                return { stdout: JSON.stringify({ values: {} }) };
            return undefined;
        },
        answer: (url) => ({
            body: url.includes("cloudflare")
                ? { success: true, result: [], result_info: { total_pages: 1 } }
                : [],
        }),
    });
    f.write(
        ".cache/pipeline/json/organization/tfplan.json",
        JSON.stringify({
            prior_state: {
                values: {
                    root_module: {
                        resources: [
                            {
                                type: "google_organization_iam_member",
                                values: { org_id: "42" },
                            },
                            {
                                type: "google_project",
                                values: { project_id: ID, number: NUMBER },
                            },
                        ],
                    },
                },
            },
        }),
    );
    f.write("configured-by-hand.yaml", "github: []\n");
    const code = await reality(f.context);
    expect(code).toBe(1);
    expect(
        f.callsOf("gcloud").some((l) => l.includes("--scope=organizations/42")),
    ).toBe(true);
    const summary = f.read(".cache/pipeline/summary.md");
    expect(summary).toContain("google run.googleapis.com/Service #");
    expect(summary).not.toContain("gtm-server");
    expect(f.callsOf("sops").some((l) => l.includes("reality.log"))).toBe(true);
});

test("the command refuses when the organization cannot be told from the states", async () => {
    const f = fake();
    f.write(".cache/pipeline/json/dns/tfplan.json", JSON.stringify({}));
    expect(await reality(f.context)).toBe(2);
    expect(f.callsOf("gcloud")).toEqual([]);
});
