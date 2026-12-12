// The real tasks of shared/agents/tasks (requirement agentTasksRunBehindOneAdapter): each loads read-only with
// a prompt. It reads the tree, so it is not in the hermetic run of tests/agent.test.ts.
import { readdirSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

import { loadTask } from "../../src/lib/agent.ts";

const MONOREPO = resolve(import.meta.dirname, "..", "..", "..", "..");
const TASKS = join(MONOREPO, "shared", "agents", "tasks");

test("every task of shared/agents/tasks loads read-only with a prompt", () => {
    const names = readdirSync(TASKS)
        .filter((file) => file.endsWith(".md"))
        .map((file) => file.slice(0, -3));
    expect(names).toContain("review");
    for (const name of names) {
        const loaded = loadTask(MONOREPO, name);
        expect(loaded.access, name).toBe("read");
        expect(loaded.prompt.length, name).toBeGreaterThan(0);
    }
});
