// An adopted text keeps its authors and their licence (anAdoptedTextKeepsItsAuthorsLicence): an
// annotation of a REUSE.toml of the monorepo is declared adopted by the word "adapted" or "adopted"
// in the comment above it, and then names, among its copyright holders, someone other than the
// organization; the licence text of every annotation is in the LICENSES folder beside that
// REUSE.toml or at the root. Whether a text is adopted, and whether the holders named are its true
// authors, is for the review.
import { parseTomlText } from "../../../../shared/core/src/index.ts";

export const ORGANIZATION = "Cocreiamo";

/** For each annotation in order, whether the comment just above it declares it adopted. */
export function declaredAdopted(text: string): boolean[] {
    return text
        .split("[[annotations]]")
        .slice(0, -1)
        .map((block) => /^#.*\b(adapted|adopted)\b[^\n]*\n\s*$/im.test(block));
}

interface Annotation {
    readonly path?: string;
    readonly "SPDX-FileCopyrightText"?: string | readonly string[];
    readonly "SPDX-License-Identifier"?: string;
}

export function adoptedFaults(
    name: string,
    text: string,
    known: ReadonlySet<string>,
): string[] {
    const faults: string[] = [];
    const annotations = ((
        parseTomlText(name, text) as { annotations?: Annotation[] }
    ).annotations ?? []) as Annotation[];
    const adopted = declaredAdopted(text);
    annotations.forEach((annotation, index) => {
        const held = annotation["SPDX-FileCopyrightText"] ?? [];
        const holders = typeof held === "string" ? [held] : held;
        const where = `${name}: ${annotation.path ?? "undefined"}`;
        if (
            adopted[index] === true &&
            !holders.some((h) => !h.includes(ORGANIZATION))
        )
            faults.push(
                `${where} overrides the licence but names no author outside the organization`,
            );
        const licence = annotation["SPDX-License-Identifier"] ?? "";
        for (const identifier of licence
            .replace(/[()]/g, " ")
            .split(/\s+/)
            .filter(Boolean))
            if (
                !["AND", "OR", "WITH"].includes(identifier) &&
                !known.has(identifier)
            )
                faults.push(`${where}: no LICENSES/${identifier}.txt`);
    });
    return faults;
}
