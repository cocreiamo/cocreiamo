import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, test } from "vitest";

import { capture } from "../../../core/src/exec.ts";
import { facts } from "../../../core/src/facts.ts";
import { fitness } from "../../../core/src/testing.ts";
import {
    declaredProviders,
    providerFaults,
    type ProvidersInput,
} from "../../src/lib/providers.ts";

const ROOT = resolve(import.meta.dirname, "../..", "..", "..");

const files = Object.fromEntries(
    capture("git", ["ls-files", "*.tf"], { cwd: ROOT })
        .split("\n")
        .filter((path) => path !== "" && !path.startsWith("third_party/"))
        .map((path) => [path, readFileSync(resolve(ROOT, path), "utf8")]),
);

const register: Record<string, readonly string[]> = Object.fromEntries(
    Object.entries(facts.providers).map(([name, entry]) => [
        name,
        entry.opentofu,
    ]),
);

const real: ProvidersInput = { files, register };

fitness("everyProviderInUseIsRegistered", {
    check: providerFaults,
    conforming: real,
    violating: {
        input: {
            files: {
                "a/versions.tf":
                    'terraform {\n  required_providers {\n    x = {\n      source  = "Vendor/New"\n    }\n  }\n}\n',
            },
            register: { gone: ["vendor/old"] },
        },
        violations: [
            "vendor/new is used in a/versions.tf and named by no provider of the register",
            "gone names vendor/old, which no OpenTofu file uses",
        ],
    },
});

describe("the providers an OpenTofu file declares", () => {
    test("a module source is no provider", () => {
        expect(
            declaredProviders(
                [
                    '  source = "../modules/cell"',
                    '  source = "terraform-google-modules/github-actions-runners/google//modules/gh-oidc"',
                    '      source  = "hashicorp/google"',
                ].join("\n"),
            ),
        ).toEqual(["hashicorp/google"]);
    });

    test("every entry says its limits, its failure plan and its exit", () => {
        for (const entry of Object.values(facts.providers)) {
            expect(entry.limits.length).toBeGreaterThan(0);
            expect(entry.failure).not.toBe("");
            expect(entry.exit).not.toBe("");
        }
    });
});
