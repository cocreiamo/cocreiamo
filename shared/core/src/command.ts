// What every typed command shares: it reads its environment through a declared list of names, so
// a name that is not declared does not compile and a missing value fails before anything runs.
import { FileError } from "./errors.ts";

/** The values of `names` from the environment; fails naming the first that is missing or empty. */
export function requireEnv<const N extends readonly string[]>(
    names: N,
    env: NodeJS.ProcessEnv = process.env,
): Record<N[number], string> {
    const values: Record<string, string> = {};
    for (const name of names) {
        const value = env[name];
        if (value === undefined || value === "") {
            throw new FileError(
                "environment",
                name,
                "is not set; the workflow that calls this command passes it from the secrets of its Environment",
            );
        }
        values[name] = value;
    }
    return values as Record<N[number], string>;
}

/** Runs the body of a command: prints a failure as one line and sets the exit code; the same locally and in CI. */
export async function main(body: () => void | Promise<void>): Promise<void> {
    try {
        await body();
    } catch (error) {
        console.error(error instanceof Error ? error.message : String(error));
        process.exitCode = 1;
    }
}
