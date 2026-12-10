// The neutral contract of the hooks (shared/hooks/README.md): each hook is one binary of its own, allows an
// empty command with no output, refuses only by exit 2 with one line, is tried by a test, and reads no tool's
// input format. Only the adapter of a tool may name a tool's JSON.

export interface ContractInput {
    /** The names of the registered hooks. */
    readonly hooks: readonly string[];
    /** The text of each `hook-*.ts` binary of src/bin, by file name. */
    readonly bins: Readonly<Record<string, string>>;
    /** The text of the sources a hook is made of, by file name: none may name a tool's input. */
    readonly neutralSources: Readonly<Record<string, string>>;
    /** The names of the hooks a test tries. */
    readonly tried: readonly string[];
    /** Whether each hook allows an empty command with no output. */
    readonly allowsEmpty: Readonly<Record<string, boolean>>;
}

export const ADAPTER_BIN = "hook-pre-bash.ts";

export function contractFaults(input: ContractInput): string[] {
    const faults: string[] = [];
    for (const name of input.hooks) {
        const bin = `hook-${name}.ts`;
        const text = input.bins[bin];
        if (text === undefined) faults.push(`${name} has no binary ${bin}`);
        else if (!text.includes("runHook("))
            faults.push(`${bin} does not run its hook through runHook`);
        if (!input.tried.includes(name))
            faults.push(`${name} is tried by no test`);
        if (input.allowsEmpty[name] !== true)
            faults.push(`${name} does not allow an empty command`);
    }
    for (const bin of Object.keys(input.bins)) {
        if (bin === ADAPTER_BIN) continue;
        const name = bin.replace(/^hook-/, "").replace(/\.ts$/, "");
        if (!input.hooks.includes(name))
            faults.push(`${bin} is a binary of no registered hook`);
    }
    for (const name of input.tried)
        if (!input.hooks.includes(name))
            faults.push(`${name} is tried but is not a hook`);
    for (const [file, text] of Object.entries(input.neutralSources))
        if (text.includes("tool_input"))
            faults.push(`${file} reads the input format of a tool`);
    return faults;
}
