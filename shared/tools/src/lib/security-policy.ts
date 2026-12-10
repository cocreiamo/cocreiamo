// Every security policy file sends reporters to private reporting and states the acknowledgement time. The
// text is checked; keeping the promise is for people.

export const LIMIT_DAYS = 7;

export interface Policy {
    readonly name: string;
    readonly text: string;
}

export function policyFaults(policy: Policy): string[] {
    const faults: string[] = [];
    if (!/\bprivately\b|private vulnerability reporting/i.test(policy.text))
        faults.push(`${policy.name}: names no private reporting`);
    const days = [
        ...policy.text.matchAll(/acknowledgement within (\d+) days/gi),
    ].map((m) => Number(m[1]));
    if (days.length === 0 || Math.max(...days) > LIMIT_DAYS)
        faults.push(
            `${policy.name}: states no acknowledgement within ${String(LIMIT_DAYS)} days`,
        );
    return faults;
}

export function policiesFaults(policies: readonly Policy[]): string[] {
    return policies.flatMap(policyFaults);
}

export const POLICY_PATHSPECS = [
    "SECURITY.md",
    "**/SECURITY.md",
    ":(exclude)third_party/**",
] as const;
