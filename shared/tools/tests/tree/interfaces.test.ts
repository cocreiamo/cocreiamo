// The map of the interfaces between components (src/lib/interfaces-check.ts). The logic is a
// function of a tree of files; each companion test builds a small tree with a deliberately wrong
// descriptor.
import { resolve } from "node:path";

import { expect } from "vitest";

import { verifies } from "../../../core/src/testing.ts";
import {
    CATALOG,
    commandsOf,
    componentsOf,
    faultsOf,
    runContractTests,
} from "../../src/lib/interfaces-check.ts";
import { scratch, write } from "../helpers/scratch-repo.ts";

const MONOREPO = resolve(import.meta.dirname, "../../../..");

const PROVIDER = `
apiVersion: backstage.io/v1alpha1
kind: Component
metadata: {name: provider}
spec:
  providesApis: [thing]
---
apiVersion: backstage.io/v1alpha1
kind: API
metadata:
  name: thing
  annotations:
    cocreiamo.com/contract-test: provider/test.txt
    cocreiamo.com/contract-command: run it
spec: {type: http}
`;
const CONSUMER = `
apiVersion: backstage.io/v1alpha1
kind: Component
metadata:
  name: consumer
  annotations: {cocreiamo.com/consumer-test: consumer/test.txt}
spec:
  consumesApis: [thing]
  dependsOn: [component:default/provider]
`;
const FOLDERS = ["provider", "consumer"];

interface TreeOptions {
    provider?: string | null;
    consumer?: string | null;
    files?: string[];
}

/** A new folder with the two descriptors and the files they name. */
function tree({
    provider = PROVIDER,
    consumer = CONSUMER,
    files = ["provider/test.txt", "consumer/test.txt"],
}: TreeOptions = {}): string {
    const root = scratch();
    for (const [folder, text] of [
        ["provider", provider],
        ["consumer", consumer],
    ] as const)
        if (text !== null) write(root, `${folder}/${CATALOG}`, text);
    for (const name of files) write(root, name);
    return root;
}

verifies(
    "everyBoundaryBetweenComponentsIsDeclaredAndHasAContractTest",
    () => {
        const folders = componentsOf(MONOREPO);
        expect(folders).toContain("services/status");
        expect(folders).toContain("infrastructure");
        for (const not of ["shared", "anima", "architecture"])
            expect(folders).not.toContain(not);
        expect(faultsOf(MONOREPO, folders)).toEqual([]);
    },
    () => {
        expect(faultsOf(tree(), FOLDERS)).toEqual([]);
        const wrong: Record<string, string> = {
            "no descriptor": tree({ consumer: null }),
            "consumes an undeclared provider": tree({
                consumer: CONSUMER.replace("[thing]", "[other]"),
            }),
            "depends on an undeclared component": tree({
                consumer: CONSUMER.replace("provider", "ghost"),
            }),
            "no contract test annotation": tree({
                provider: PROVIDER.replace("cocreiamo.com/contract-test", "x"),
            }),
            "contract test missing on disk": tree({
                files: ["consumer/test.txt"],
            }),
            "consumed without a command": tree({
                provider: PROVIDER.replace("contract-command", "x"),
            }),
            "consumer without a test": tree({
                consumer: CONSUMER.replace("consumer-test", "x"),
            }),
        };
        for (const [label, root] of Object.entries(wrong))
            expect(faultsOf(root, FOLDERS), label).not.toEqual([]);
    },
);

verifies(
    "theContractTestsOfEveryProviderRunAgainstItsConsumers",
    () => {
        const commands = commandsOf(MONOREPO, componentsOf(MONOREPO));
        const named = new Map(commands.map((c) => [c.api, c.folder]));
        expect(named.get("status-configuration")).toBe("services/status");
        expect(named.get("platform-bindings")).toBe("infrastructure");
    },
    () => {
        const root = tree();
        const ran: [string, string][] = [];
        expect(
            runContractTests(root, FOLDERS, (command, cwd) => {
                ran.push([command, cwd]);
                return 0;
            }),
        ).toEqual([]);
        expect(ran).toEqual([["run it", resolve(root, "provider")]]);
        const faults = runContractTests(root, FOLDERS, () => 1);
        expect(faults[0]).toContain("thing");
        const unconsumed = tree({
            consumer: CONSUMER.replace("[thing]", "[]"),
        });
        expect(runContractTests(unconsumed, FOLDERS, () => 1)).toEqual([]);
    },
);
