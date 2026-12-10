// `mise run //:release:describe`: the digest and the name of the release image, as outputs; signs in to the registry (SOURCE_IMAGE, TARGET_IMAGE, TOKEN, GITHUB_ACTOR).
import { main, requireEnv } from "../../../../shared/core/src/index.ts";

import { writeOutputs } from "../output.ts";
import { describeImage, loginTo } from "../release.ts";

await main(() => {
    const env = requireEnv([
        "SOURCE_IMAGE",
        "TARGET_IMAGE",
        "TOKEN",
        "GITHUB_ACTOR",
    ] as const);
    writeOutputs(describeImage(env.SOURCE_IMAGE, env.TARGET_IMAGE));
    loginTo("docker", env.TOKEN, env.GITHUB_ACTOR);
});
