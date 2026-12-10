// A skill is know-how for a task: its name is the activity, its description says when to load it in terms
// of the task, and it holds a procedure. A principle that always applies is a line of AGENTS.md and a rule
// that can be enforced is a check; neither is a skill (skills/writing-standards/SKILL.md, rules 22 to 24).
import { frontMatter, textOf } from "./front-matter.ts";
import { rulesOf } from "./citations.ts";

/** The longest description the Agent Skills format allows. */
export const DESCRIPTION_LIMIT = 1024;
const TRIGGER = /^Use when (\S+\s+){2,}\S+/;
const NOT_A_TASK =
    /\b(we|our|ours|you|your|I)\b|\b(principle|principles|belief|beliefs|believes|philosophy)\b/i;
/** The fewest numbered rules that make a procedure and not a declaration. */
export const MINIMUM_RULES = 2;

/** The faults of one skill against its intent: the activity name, the "Use when <task>" description, the procedure. */
export function intentFaults(stem: string, text: string): string[] {
    const faults: string[] = [];
    const [first = ""] = stem.split("-");
    if (!first.endsWith("ing"))
        faults.push(
            `name '${stem}' does not start with the activity as a gerund (writing-..., using-..., running-...)`,
        );
    const description = textOf(frontMatter(text), "description") ?? "";
    if (!TRIGGER.test(description))
        faults.push(
            "description does not start with 'Use when' followed by the task the agent is doing",
        );
    if (description.length > DESCRIPTION_LIMIT)
        faults.push(
            `description is ${description.length} characters, over ${DESCRIPTION_LIMIT}`,
        );
    const word = NOT_A_TASK.exec(description);
    if (word !== null)
        faults.push(
            `description says '${word[0]}': it states when to load the skill, in the third person, not what the organization believes`,
        );
    if (rulesOf(text).size < MINIMUM_RULES)
        faults.push(
            `fewer than ${MINIMUM_RULES} numbered rules in Rules: a skill that holds no procedure is a principle (a line of AGENTS.md) or a check`,
        );
    return faults;
}

/** The faults of every skill given by name: the sources of the check of the tree. */
export function skillsIntentFaults(
    skills: Readonly<Record<string, string>>,
): string[] {
    return Object.entries(skills)
        .toSorted(([a], [b]) => a.localeCompare(b))
        .flatMap(([stem, text]) =>
            intentFaults(stem, text).map((fault) => `${stem}: ${fault}`),
        );
}
