// Work branches are short-lived (principles/working-modes.md, item 10).
//
// Reads the branches of the remote that the clone holds (`refs/remotes/origin`, with their last commit
// day) and reports every work branch whose last commit is older than LIMITS. It reports and never
// deletes: what to do with a branch is its owner's. A work branch is a claim (`work/<record>`) or a
// branch named `<conventional type>/<slug>`; the branches of the tools, `backport/*`, `green/*` and
// `main` have a life of their own. git selects the work branches by their prefixes and strips the name of
// the remote; the age is a function of its inputs, and the clock is a parameter.
import { capture } from "../../../core/src/index.ts";

export const LIMITS = { maxDaysWorkBranch: 2 } as const;
const WORK_BRANCH_PREFIXES = [
    "work",
    "build",
    "chore",
    "ci",
    "docs",
    "feat",
    "fix",
    "perf",
    "refactor",
    "revert",
    "style",
    "test",
] as const;

/** A branch of the remote and the day of its last commit (`YYYY-MM-DD`). */
export interface RemoteBranch {
    readonly name: string;
    readonly day: string;
}

const MILLISECONDS_PER_DAY = 86_400_000;

function daysBetween(day: string, today: string): number {
    return Math.round(
        (Date.parse(`${today}T00:00:00Z`) - Date.parse(`${day}T00:00:00Z`)) /
            MILLISECONDS_PER_DAY,
    );
}

/** A sentence per work branch whose last commit is older than the limit, in days. */
export function branchFaults(
    branches: readonly RemoteBranch[],
    today: string,
    limit: number = LIMITS.maxDaysWorkBranch,
): string[] {
    const faults: string[] = [];
    for (const { name, day } of branches.toSorted((a, b) =>
        a.name < b.name ? -1 : a.name > b.name ? 1 : a.day < b.day ? -1 : 1,
    )) {
        if (
            !WORK_BRANCH_PREFIXES.some((prefix) =>
                name.startsWith(`${prefix}/`),
            )
        )
            continue;
        const age = daysBetween(day, today);
        if (age > limit)
            faults.push(
                `${name}: last commit ${String(age)} days ago, over the ${String(limit)} days of a work` +
                    " branch: merge it, or close its pull request and delete it",
            );
    }
    return faults;
}

/** The work branches of `refs/remotes/origin` in the clone, with the day of their last commit. */
export function remoteBranches(root: string): RemoteBranch[] {
    const out = capture("git", [
        "-C",
        root,
        "for-each-ref",
        "--format=%(refname:lstrip=3)%00%(committerdate:short)",
        ...WORK_BRANCH_PREFIXES.map(
            (prefix) => `refs/remotes/origin/${prefix}/`,
        ),
    ]);
    return out.split("\n").flatMap((line): RemoteBranch[] => {
        const [name, day] = line.split("\0");
        return name === undefined || day === undefined || day === ""
            ? []
            : [{ name, day }];
    });
}

/** Prints the faults and returns the exit status: 1 when a work branch is over the limit. */
export function runBranchesCheck(
    root: string,
    today: string,
    say: (line: string) => void = console.log,
): number {
    const faults = branchFaults(remoteBranches(root), today);
    for (const fault of faults) say(fault);
    if (faults.length > 0)
        say(
            `${String(faults.length)} work branch(es) older than the limit; none deleted.`,
        );
    return faults.length > 0 ? 1 : 0;
}

/** Today in UTC-less local form `YYYY-MM-DD`, as `date.today()` gave it. */
const pad = (n: number): string => String(n).padStart(2, "0");

export function todayLocal(now: Date = new Date()): string {
    return `${String(now.getFullYear())}-${pad(now.getMonth() + 1)}-${pad(now.getDate())}`;
}
