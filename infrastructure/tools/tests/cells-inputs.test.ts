// The task that writes the inputs of the cells from the old encrypted files (ADR-0022): the
// decisions are functions of the data they are given; the readers and writers are fakes.
import { mkdirSync, mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { expect, test } from "vitest";

import {
    codenameOf,
    run,
    zoneOfHostname,
    type Doc,
    type Io,
} from "../src/cells/inputs.ts";

const OLD: Record<string, Doc> = {
    "infrastructure/dns/inputs.enc.yaml": {
        account_id: "acct",
        zones: {
            "aa-bb-0": { name: "a.example", id: "z1", dnssec: "disabled" },
            "cc-dd-0": { name: "c.example", id: "z2", dnssec: "disabled" },
        },
        records: {
            "cc-dd-0/TXT/00": {
                zone: "cc-dd-0",
                name: "c.example",
                type: "TXT",
                content: "x",
                ttl: 1,
                proxied: false,
            },
        },
    },
    "infrastructure/edge/inputs.enc.yaml": {
        redirects: { "aa-bb-0": { id: "r", name: "n", rules: [] } },
    },
    "infrastructure/email/inputs.enc.yaml": {
        catch_all: { "aa-bb-0": { enabled: false } },
        sending: {},
        company_sending: {
            zone: "aa-bb-0",
            mail_from_label: "bounce",
            budget_name: "monthly",
            domain: "a.example",
        },
    },
    "infrastructure/sites/inputs.enc.yaml": {
        sites: {
            "aa-bb-www": {
                repository: "r",
                bucket: "b",
                hostname: "a.example",
                status: true,
            },
        },
    },
    "infrastructure/bootstrap/inputs.enc.yaml": {
        aws_account: 123,
        contacts: ["x@example.org"],
    },
    "infrastructure/build-cache/inputs.enc.yaml": {
        hostname: "cache.a.example",
        credentials_hostname: "cc.a.example",
    },
    "infrastructure/tenants/freelance/cc-dd/inputs.enc.yaml": {
        project_id: "p",
        project_name: "P",
        folder: "999",
        billing_account: "b",
    },
};
const STATE: Record<string, Doc> = {
    sites: {
        values: {
            root_module: {
                resources: [
                    {
                        type: "cloudflare_workers_custom_domain",
                        index: "aa-bb-www",
                        values: { id: "d1" },
                    },
                    {
                        type: "github_repository_environment_deployment_policy",
                        index: "aa-bb-www",
                        values: { id: "repo:env:77" },
                    },
                    {
                        type: "cloudflare_workers_kv_namespace",
                        values: { id: "ns" },
                    },
                ],
            },
        },
    },
    status: {
        values: {
            root_module: {
                resources: [
                    {
                        type: "cloudflare_workers_custom_domain",
                        index: "aa-bb-www",
                        values: { id: "d2" },
                    },
                ],
            },
        },
    },
};

function generate(): {
    paths: string[];
    written: Record<string, Doc>;
    contract: unknown;
} {
    const root = mkdtempSync(join(tmpdir(), "cells-"));
    mkdirSync(join(root, "infrastructure/modules/platform-contract"), {
        recursive: true,
    });
    const written: Record<string, Doc> = {};
    const io: Io = {
        read: (_ref, path) => OLD[path] as Doc,
        write: (path, data) => {
            written[path] = data;
        },
        state: (unit) => STATE[unit] as Doc,
    };
    const paths = run(
        root,
        "ref",
        ["infrastructure/tenants/freelance/cc-dd/inputs.enc.yaml"],
        io,
    );
    const contract = JSON.parse(
        readFileSync(
            join(
                root,
                "infrastructure/modules/platform-contract/contract.json",
            ),
            "utf8",
        ),
    ) as unknown;
    return { paths, written, contract };
}

test("test_the_inputs_of_a_cell_are_what_its_codename_owns", () => {
    const { paths, written, contract } = generate();
    expect(paths).toContain("cells/aa-bb/inputs.enc.yaml");
    expect(paths).toContain("cells/clients/cc-dd/inputs.enc.yaml");
    const mine = written["infrastructure/cells/aa-bb/inputs.enc.yaml"] as Doc;
    expect(Object.keys(mine["zones"] as Doc)).toEqual(["aa-bb-0"]);
    expect(mine).not.toHaveProperty("records");
    expect(mine["company_sending"]).toEqual({
        zone: "aa-bb-0",
        mail_from_label: "bounce",
    });
    const site = (mine["sites"] as Record<string, Doc>)["aa-bb-www"] as Doc;
    expect(site["custom_domain_id"]).toBe("d1");
    expect(site["status_domain_id"]).toBe("d2");
    expect(site["deployment_policy_id"]).toBe("77");
    const client = written[
        "infrastructure/cells/clients/cc-dd/inputs.enc.yaml"
    ] as Doc;
    expect(Object.keys(client["records"] as Doc)).toEqual(["cc-dd-0/TXT/00"]);
    expect((client["project"] as Doc)["project_id"]).toBe("p");
    expect(client["project"]).not.toHaveProperty("folder");
    expect(contract).toEqual({
        account_id: "acct",
        registry_namespace_id: "ns",
        sending_account: "123",
        folder: "999",
    });
    expect(written["infrastructure/email/inputs.enc.yaml"]).toEqual({
        budget_name: "monthly",
        contacts: ["x@example.org"],
    });
    expect(
        (written["infrastructure/build-cache/inputs.enc.yaml"] as Doc)["zones"],
    ).toEqual({ "a.example": "z1" });
});

test("test_the_inputs_of_a_cell_are_what_its_codename_owns_detects_violation", () => {
    expect(() => codenameOf("example.org")).toThrow(
        "a key that is not a codename",
    );
});

test("test_a_site_outside_every_zone_is_refused", () => {
    expect(() =>
        zoneOfHostname("elsewhere.test", { "a-b-0": { name: "a.example" } }),
    ).toThrow("a site answers outside every zone");
    expect(
        zoneOfHostname("www.a.example", { "a-b-0": { name: "a.example" } }),
    ).toBe("a-b-0");
});

test("test_a_site_outside_every_zone_is_refused_detects_violation", () => {
    expect(
        zoneOfHostname("a.example", { "a-b-0": { name: "a.example" } }),
    ).toBe("a-b-0");
});
