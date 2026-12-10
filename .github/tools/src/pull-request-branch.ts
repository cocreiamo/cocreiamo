// The branch of the pull request a scheduled workflow keeps open and updates: the one whose name starts
// with a prefix, or a branch named by the day, the week or the month when there is none.
import { capture } from "../../../shared/core/src/index.ts";

export type Period = "day" | "week" | "month";

/** The date as the name of a branch says it: 20261209, 2026-W50 (ISO week) or 2026-12. */
export function periodName(period: Period, date: Date): string {
    const year = date.getUTCFullYear();
    const month = String(date.getUTCMonth() + 1).padStart(2, "0");
    if (period === "month") return `${String(year)}-${month}`;
    if (period === "day")
        return `${String(year)}${month}${String(date.getUTCDate()).padStart(2, "0")}`;
    const thursday = new Date(
        Date.UTC(year, date.getUTCMonth(), date.getUTCDate()),
    );
    thursday.setUTCDate(
        thursday.getUTCDate() + 4 - (thursday.getUTCDay() || 7),
    );
    const start = Date.UTC(thursday.getUTCFullYear(), 0, 1);
    const week = Math.ceil(((thursday.getTime() - start) / 86_400_000 + 1) / 7);
    return `${String(thursday.getUTCFullYear())}-W${String(week).padStart(2, "0")}`;
}

/** The first head branch among `heads` that starts with `prefix`, or the empty string. */
export function openBranch(heads: readonly string[], prefix: string): string {
    return heads.find((head) => head.startsWith(prefix)) ?? "";
}

/** The head branches of the open pull requests to `base`, as `gh` lists them. */
export function openHeads(
    base: string,
    repository: string | undefined,
): string[] {
    const args = [
        "pr",
        "list",
        "--state",
        "open",
        "--base",
        base,
        "--json",
        "headRefName",
        "--jq",
        ".[].headRefName",
    ];
    if (repository !== undefined && repository !== "")
        args.push("--repo", repository);
    return capture("gh", args)
        .split("\n")
        .filter((line) => line !== "");
}
