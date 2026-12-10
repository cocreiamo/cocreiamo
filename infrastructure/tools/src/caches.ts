// The folders mise names for OpenTofu, Terragrunt and tflint to keep what they download in. OpenTofu
// refuses to start when its plugin cache folder does not exist, and a fresh checkout has no .cache/,
//so every command that starts one of them prepares these first.
import { mkdirSync } from "node:fs";

/** The variables of the [env] of infrastructure/mise.toml that name a folder of a cache. */
export const CACHE_VARIABLES = [
    "TF_PLUGIN_CACHE_DIR",
    "TFLINT_PLUGIN_DIR",
    "TG_DOWNLOAD_DIR",
] as const;

/** Creates each cache folder the environment names; returns the folders it names. */
export function prepareCaches(
    env: Readonly<Record<string, string | undefined>>,
): string[] {
    const folders = CACHE_VARIABLES.flatMap((name) => {
        const folder = env[name];
        return folder === undefined || folder === "" ? [] : [folder];
    });
    for (const folder of folders) mkdirSync(folder, { recursive: true });
    return folders;
}
