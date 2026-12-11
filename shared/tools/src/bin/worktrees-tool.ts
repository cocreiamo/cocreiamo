// `worktrees-tool.ts add PATH BRANCH [BASE] | sparse | third-party NAME... | tidy [--dry-run] | disk [--budget GB] | orphans [--dry-run]`
// (decision 2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget).
import { main } from "../../../core/src/index.ts";
import { commandRunner } from "../../../core/src/process.ts";
import {
    addWorktree,
    defaultCaches,
    diskSizes,
    includeThirdParty,
    LIMITS,
    overBudget,
    removeOrphans,
    sparse,
    tidy,
} from "../lib/worktrees.ts";

await main(() => {
    const [action, ...rest] = process.argv.slice(2);
    const dryRun = rest.includes("--dry-run");
    const budgetAt = rest.indexOf("--budget");
    const budget =
        budgetAt < 0
            ? LIMITS.maxGigabytesOfWorktreesAndCaches
            : Number(rest[budgetAt + 1]);
    const names = rest.filter(
        (a) => !a.startsWith("--") && a !== String(budget),
    );
    const root = process.cwd();
    switch (action) {
        case "add": {
            const [path, branch, base] = names;
            if (path === undefined || branch === undefined)
                throw new Error("add PATH BRANCH [BASE]");
            console.log(
                `worktree:setup: ${addWorktree(commandRunner, root, path, branch, base ?? "origin/main")}`,
            );
            return;
        }
        case "sparse":
            console.log(`worktree:sparse: ${sparse(commandRunner, root)}`);
            return;
        case "third-party":
            includeThirdParty(commandRunner, root, names);
            return;
        case "orphans":
            console.log(
                removeOrphans(dryRun).join("\n") || "no orphaned output base",
            );
            return;
        case "tidy":
            console.log(
                tidy(commandRunner, root, new Date(), dryRun).join("\n") ||
                    "nothing to tidy",
            );
            return;
        case "disk": {
            const sizes = diskSizes(commandRunner, root, defaultCaches());
            for (const [name, size] of Object.entries(sizes)
                .toSorted((a, b) => b[1] - a[1])
                .slice(0, 10))
                console.log(
                    `${(size / 1024 ** 3).toFixed(1).padStart(7)} GB  ${name}`,
                );
            const faults = overBudget(sizes, budget);
            for (const fault of faults) console.error(`disk:check: ${fault}`);
            process.exitCode = faults.length === 0 ? 0 : 1;
            return;
        }
        default:
            throw new Error(
                "add | sparse | third-party | tidy | disk | orphans",
            );
    }
});
