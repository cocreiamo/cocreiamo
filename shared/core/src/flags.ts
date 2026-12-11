// The feature flags of shared/facts/flags.cue, read through OpenFeature, the vendor-neutral API of the
// CNCF, with its in-memory provider: a call site asks the client, so a flag service can replace the
// provider without changing one. A flag is on or off; its default is the fact, and an evaluation
// context that names the flag with "on" or "off" overrides it (how a build passes an environment).
import {
    type EvaluationContext,
    InMemoryProvider,
    OpenFeature,
} from "@openfeature/server-sdk";

import { facts } from "./generated/facts.ts";

export type FlagName = keyof typeof facts.flags;
type Variant = "on" | "off";

interface Declared {
    readonly default: boolean;
}

/** The configuration of the in-memory provider for the declared flags. */
export function flagConfiguration(
    flags: Readonly<Record<string, Declared>> = facts.flags,
) {
    return Object.fromEntries(
        Object.entries(flags).map(([name, flag]) => {
            const fallback: Variant = flag.default ? "on" : "off";
            return [
                name,
                {
                    variants: { on: true, off: false },
                    defaultVariant: fallback,
                    disabled: false,
                    contextEvaluator: (context: EvaluationContext): Variant => {
                        const asked = String(context[name] ?? "")
                            .trim()
                            .toLowerCase();
                        return asked === "on" || asked === "off"
                            ? asked
                            : fallback;
                    },
                },
            ];
        }),
    );
}

/** Whether a declared flag is on, for the context given. */
export async function isOn(
    name: FlagName,
    context: EvaluationContext = {},
): Promise<boolean> {
    await OpenFeature.setProviderAndWait(
        new InMemoryProvider(flagConfiguration()),
    );
    return OpenFeature.getClient().getBooleanValue(
        name,
        facts.flags[name].default,
        context,
    );
}
