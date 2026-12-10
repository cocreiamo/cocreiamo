// The public summary of the plan of one unit (ADR-0008): how many resources each action touches, and
// the address of each with its action. Its input is the plan as data (`tofu show -json`); no value,
// no identifier and no text of the plan passes. It returns nothing when the plan is empty.
//
// The address of a resource is in the public code. The key of an instance is part of the address,
// so a key never holds a value that is not public.

interface ResourceChange {
    readonly address?: string;
    readonly previous_address?: string | null;
    readonly change?: {
        readonly actions?: readonly string[];
        readonly importing?: unknown;
    };
}

export interface Plan {
    readonly resource_changes?: readonly ResourceChange[] | null;
    readonly output_changes?: Readonly<
        Record<string, { readonly actions?: readonly string[] }>
    > | null;
}

interface Entry {
    readonly address: string;
    readonly actions: string[];
}

const withoutNoOp = (actions: readonly string[] | undefined): string[] =>
    (actions ?? []).filter((action) => action !== "no-op");

function entriesOf(plan: Plan): Entry[] {
    const resources = (plan.resource_changes ?? []).map((change): Entry => ({
        address: change.address ?? "",
        actions: [
            ...withoutNoOp(change.change?.actions),
            ...(change.change?.importing != null ? ["import"] : []),
            ...(change.previous_address != null ? ["move"] : []),
        ],
    }));
    const outputs = Object.entries(plan.output_changes ?? {}).map(
        ([key, value]): Entry => ({
            address: `output.${key}`,
            actions: withoutNoOp(value.actions),
        }),
    );
    return [...resources, ...outputs]
        .filter((entry) => entry.actions.length > 0)
        .toSorted((a, b) =>
            a.address < b.address ? -1 : a.address > b.address ? 1 : 0,
        );
}

/** The block of a unit, or an empty string when its plan changes nothing. */
export function planSummary(unit: string, plan: Plan): string {
    const entries = entriesOf(plan);
    if (entries.length === 0) return "";
    const counts = new Map<string, number>();
    for (const action of entries.flatMap((entry) => entry.actions))
        counts.set(action, (counts.get(action) ?? 0) + 1);
    const total = [...counts.entries()]
        .toSorted(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0))
        .map(([action, count]) => `${count} to ${action}`)
        .join(", ");
    const lines = entries.map(
        (entry) => `- \`${entry.address}\`: ${entry.actions.join(", ")}`,
    );
    return `**${unit}**: ${total}\n\n${lines.join("\n")}`;
}
