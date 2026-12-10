// `mise run //:release:copy`: signs in to the registry and copies the tested image to the release image (SOURCE_IMAGE, TARGET_IMAGE, TOKEN, GITHUB_ACTOR).
import { main, requireEnv } from "../../../../shared/core/src/index.ts";

import { copyImage, loginTo } from "../release.ts";

await main(() => {
    const env = requireEnv([
        "SOURCE_IMAGE",
        "TARGET_IMAGE",
        "TOKEN",
        "GITHUB_ACTOR",
    ] as const);
    loginTo("skopeo", env.TOKEN, env.GITHUB_ACTOR);
    copyImage(env.SOURCE_IMAGE, env.TARGET_IMAGE);
});
