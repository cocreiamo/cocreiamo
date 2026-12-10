// What the commands that run before the packages are installed need: they import nothing from node_modules
// (the install of the tools is what they come after), so they cannot use the core's `main` and `FileError`.
// Every other command of this folder imports the core.

/** A failure that names the field a value came from. */
export class InputError extends Error {
    constructor(field: string, message: string) {
        super(`${field}: ${message}`);
        this.name = "InputError";
    }
}

/** Runs the body of a command: prints a failure as one line and sets the exit code. */
export async function main(body: () => void | Promise<void>): Promise<void> {
    try {
        await body();
    } catch (error) {
        console.error(error instanceof Error ? error.message : String(error));
        process.exitCode = 1;
    }
}

/** The values of `names` from the environment; fails naming the first that is missing or empty. */
export function requireEnv<const N extends readonly string[]>(
    names: N,
    env: NodeJS.ProcessEnv = process.env,
): Record<N[number], string> {
    const values: Record<string, string> = {};
    for (const name of names) {
        const value = env[name];
        if (value === undefined || value === "")
            throw new InputError(
                name,
                "is not set; the workflow that calls this command passes it",
            );
        values[name] = value;
    }
    return values as Record<N[number], string>;
}
