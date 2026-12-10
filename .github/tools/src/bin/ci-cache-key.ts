// `mise run //:ci:cache-key`: the value a cache key comes from, as the output `value` of the step (KEY_FILE, KEY_VARIABLE).
import { main, requireEnv } from "../standalone.ts";

import { cacheKeyOutput } from "../cache-key.ts";
import { writeOutputs } from "../output.ts";

await main(() => {
    const env = requireEnv(["KEY_FILE", "KEY_VARIABLE"] as const);
    writeOutputs(cacheKeyOutput(env.KEY_FILE, env.KEY_VARIABLE));
});
