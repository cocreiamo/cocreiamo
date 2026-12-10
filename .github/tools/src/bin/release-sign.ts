// `mise run //:release:sign`: signs the image by its digest, keylessly (REFERENCE).
import { main, requireEnv } from "../../../../shared/core/src/index.ts";

import { signImage } from "../release.ts";

await main(() => {
    signImage(requireEnv(["REFERENCE"] as const).REFERENCE);
});
