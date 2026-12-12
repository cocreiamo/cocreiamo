// The neutral contract of the hooks, on inputs built here: every registered hook has a binary that runs
// through runHook, is tried and allows an empty command; no binary, tried name or source escapes it.
import { describe, expect, test } from "vitest";

import {
    ADAPTER_BIN,
    contractFaults,
    type ContractInput,
} from "../src/lib/hook-contract.ts";

const conforming: ContractInput = {
    hooks: ["guard"],
    bins: {
        "hook-guard.ts": "runHook(guard);",
        [ADAPTER_BIN]: "reads tool_input and calls the hooks",
    },
    neutralSources: { "guard.ts": "export function guard() {}" },
    tried: ["guard"],
    allowsEmpty: { guard: true },
};

describe("the contract of the hooks", () => {
    test("a hook that keeps every promise has no fault, and the adapter may read a tool's input", () => {
        expect(ADAPTER_BIN).toBe("hook-pre-bash.ts");
        expect(contractFaults(conforming)).toEqual([]);
    });

    test("a hook with no binary, not tried and not allowing an empty command", () => {
        expect(
            contractFaults({
                ...conforming,
                hooks: ["guard", "lost"],
                allowsEmpty: { guard: true, lost: false },
            }),
        ).toEqual([
            "lost has no binary hook-lost.ts",
            "lost is tried by no test",
            "lost does not allow an empty command",
        ]);
    });

    test("a hook whose empty command is not recorded does not allow it", () => {
        expect(contractFaults({ ...conforming, allowsEmpty: {} })).toEqual([
            "guard does not allow an empty command",
        ]);
    });

    test("a binary that does not run its hook through runHook", () => {
        expect(
            contractFaults({
                ...conforming,
                bins: { "hook-guard.ts": "guard();" },
            }),
        ).toEqual(["hook-guard.ts does not run its hook through runHook"]);
    });

    test("a binary of no registered hook, and a tried name that is not a hook", () => {
        expect(
            contractFaults({
                ...conforming,
                bins: {
                    ...conforming.bins,
                    "hook-stray.ts": "runHook(stray);",
                },
                tried: ["guard", "ghost"],
            }),
        ).toEqual([
            "hook-stray.ts is a binary of no registered hook",
            "ghost is tried but is not a hook",
        ]);
    });

    test("a neutral source that reads the input format of a tool", () => {
        expect(
            contractFaults({
                ...conforming,
                neutralSources: {
                    "guard.ts": "const command = input.tool_input.command;",
                    "clean.ts": "export {};",
                },
            }),
        ).toEqual(["guard.ts reads the input format of a tool"]);
    });
});
