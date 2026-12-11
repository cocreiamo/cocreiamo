// Every e-mail address in the tracked text is a role address of the organization or lies on a domain reserved
// for examples, and every code owner is a team.
import type { TextFile } from "./tracked-text.ts";

export const DOMAIN = "cocreiamo.com";
/** The role mailboxes the public pages name; "someone" is the placeholder a test of the organization unit needs. */
export const ROLES: readonly string[] = [
    "info",
    "community",
    "trademarks",
    "security",
    "someone",
];
/** RFC 2606 and RFC 6761. */
const RESERVED = /(^|\.)(example(\.(com|net|org))?|invalid|test|localhost)$/;
const ADDRESS = /[A-Za-z0-9._%+-]+@([a-z0-9-]+\.)+[a-z]{2,}/g;
export const EXCLUDED = [
    ":(exclude)third_party/**",
    ":(exclude)LICENSES/**",
    ":(exclude)**/*.lock",
] as const;

export function addressFaults(file: TextFile): string[] {
    const faults: string[] = [];
    for (const match of file.text.matchAll(ADDRESS)) {
        const at = match[0].lastIndexOf("@");
        const local = match[0].slice(0, at);
        const domain = match[0].slice(at + 1);
        if (
            (domain === DOMAIN && ROLES.includes(local)) ||
            RESERVED.test(domain)
        )
            continue;
        faults.push(
            `${file.name}: an address that is no declared role or example, at ${domain}`,
        );
    }
    return faults;
}

/** A line of CODEOWNERS: a pattern and its owners. */
export interface OwnerRule {
    readonly pattern: string;
    readonly owners: readonly string[];
}

export function readCodeowners(text: string): OwnerRule[] {
    const rules: OwnerRule[] = [];
    for (const line of text.split(/\r?\n/)) {
        if (line.trim() === "" || line.startsWith("#")) continue;
        const [pattern = "", ...owners] = line.trim().split(/\s+/);
        rules.push({ pattern, owners });
    }
    return rules;
}

export function ownerFaults(codeowners: string): string[] {
    return readCodeowners(codeowners).flatMap((rule) =>
        rule.owners
            .filter((owner) => !/^@cocreiamo\/[a-z0-9-]+$/.test(owner))
            .map((owner) => `CODEOWNERS: ${owner} is not a team`),
    );
}
