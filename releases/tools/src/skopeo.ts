// The registry as `skopeo` reaches it; the only place of this package that starts a program.
import { spawnSync } from "../../../shared/core/src/process.ts";

import type { Registry } from "./copy.ts";

export const skopeo: Registry = {
    inspectRaw(image) {
        const result = spawnSync(
            "skopeo",
            ["inspect", "--raw", `docker://${image}`],
            {
                maxBuffer: 64 * 1024 * 1024,
            },
        );
        if (result.error !== undefined)
            throw new Error(`skopeo could not start: ${result.error.message}`);
        return {
            manifest: result.stdout,
            errors: result.stderr.toString("utf8"),
        };
    },
    copy(source, target) {
        const result = spawnSync(
            "skopeo",
            [
                "copy",
                "--all",
                "--preserve-digests",
                `docker://${source}`,
                `docker://${target}`,
            ],
            { stdio: ["ignore", "ignore", "inherit"] },
        );
        if (result.status !== 0)
            throw new Error("failed: skopeo could not copy the image");
    },
};
