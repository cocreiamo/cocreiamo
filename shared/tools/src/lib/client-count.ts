// The public text never tells how many clients there are: no number, in digits or in words, stands next to
// client, customer, cliente, clienti or tenant (the founder's rule, 2026-12-11). "One" is no count of the
// clients: it speaks of the single tenant a cell holds.
import type { TextFile } from "./tracked-text.ts";

const NUMBERS = [
    "two",
    "three",
    "four",
    "five",
    "six",
    "seven",
    "eight",
    "nine",
    "ten",
    "eleven",
    "twelve",
    "both",
    "due",
    "tre",
    "quattro",
    "cinque",
    "sei",
    "sette",
    "otto",
    "nove",
    "dieci",
    "entrambi",
    "[2-9]",
    "[1-9][0-9]+",
];
const NOUN = "(?:clients?|customers?|clienti|cliente|tenants?)";
// A number, at most one word between (never an article or a preposition), then the noun. A number glued to a
// hyphen (a date, a slug) is no number.
const COUNT = new RegExp(
    `(?<![\\w-])(?:${NUMBERS.join("|")})(?![\\w-])[ -]+(?:(?!(?:the|of|a|an|and|or|per|for|to|in|on|by|with)\\b)[a-z\`]+[ -]+)?(?<![\\w-])${NOUN}(?![\\w-])`,
    "gi",
);
export const EXCLUDED = [
    ":(exclude)third_party/**",
    ":(exclude)LICENSES/**",
    ":(exclude)**/*.lock",
    ":(exclude)**/*.enc.yaml",
] as const;

export function countFaults(file: TextFile): string[] {
    return file.text.split(/\r?\n/).flatMap((line, index) =>
        [...line.matchAll(COUNT)].map(
            (match) =>
                `${file.name}:${String(index + 1)}: a count of clients: "${match[0]}"`,
        ),
    );
}
