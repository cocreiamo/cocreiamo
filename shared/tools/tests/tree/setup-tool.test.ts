// The installed adapters match their source (src/lib/setup-tool.ts): the decision on settings given
// to it, never the manager that writes the git hooks.
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect } from "vitest";

import { verifies } from "../../../core/src/testing.ts";
import {
    ADAPTER,
    adapterCommand,
    claudeDrift,
    installClaude,
    merged,
    readSettings,
    SETTINGS,
} from "../../src/lib/setup-tool.ts";
import { scratch, write } from "../helpers/scratch-repo.ts";

const SHARED = resolve(import.meta.dirname, "../../..");
const ADAPTER_FILE = join(SHARED, ADAPTER);
const IN_SHARED = `node "$CLAUDE_PROJECT_DIR"/${ADAPTER}`;
const IN_MONOREPO = `node "$CLAUDE_PROJECT_DIR"/shared/${ADAPTER}`;

function preToolUse(settings: Record<string, unknown>): unknown[] {
    const hooks = settings["hooks"] as Record<string, unknown[]>;
    return hooks["PreToolUse"] ?? [];
}

verifies(
    "installedAdaptersMatchTheirSource",
    () => {
        const project = scratch();
        const command = adapterCommand(SHARED, SHARED);
        expect(command).toBe(IN_SHARED);
        const pointer = join(project, "shared");
        expect(adapterCommand(project, pointer)).toBe(IN_MONOREPO);
        expect(SETTINGS).toBe(".claude/settings.json");
        const settings = { permissions: { allow: ["Bash(ls)"] } };
        const once = merged(settings, command);
        expect(once["permissions"]).toEqual(settings.permissions);
        expect(merged(once, command)).toEqual(once);
        expect(preToolUse({ ...once })).toHaveLength(1);
        expect(claudeDrift(once, command, ADAPTER_FILE)).toEqual([]);
        const written = installClaude(project, pointer);
        const again = readFileSync(join(project, SETTINGS), "utf8");
        expect(installClaude(project, pointer)).toBe(written);
        expect(readFileSync(join(project, SETTINGS), "utf8")).toBe(again);
        // The one `.claude/settings.json` is the monorepo root's: it names the adapter of shared/.
        const root = resolve(SHARED, "..");
        const committed = readSettings(join(root, SETTINGS));
        const inMonorepo = adapterCommand(root, SHARED);
        expect(inMonorepo).toBe(IN_MONOREPO);
        expect(claudeDrift(committed, inMonorepo, ADAPTER_FILE)).toEqual([]);
    },
    () => {
        const command = adapterCommand(SHARED, SHARED);
        const other = {
            hooks: {
                PreToolUse: [
                    {
                        matcher: "Bash",
                        hooks: [{ type: "command", command: "/old/adapter" }],
                    },
                ],
            },
        };
        expect(claudeDrift({}, command, ADAPTER_FILE)).not.toEqual([]);
        expect(claudeDrift(other, command, ADAPTER_FILE)).not.toEqual([]);
        const gone = join(scratch(), "gone");
        expect(claudeDrift(merged({}, command), command, gone)).not.toEqual([]);
        const directory = scratch();
        write(directory, "pre-bash", "");
        expect(
            claudeDrift(
                merged({}, command),
                command,
                join(directory, "pre-bash"),
            ),
        ).toEqual([]);
        expect(
            claudeDrift(merged({}, command), command, directory),
        ).not.toEqual([]);
        expect(readFileSync(ADAPTER_FILE, "utf8")).not.toBe("");
    },
);
