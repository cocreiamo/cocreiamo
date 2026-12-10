// `mise run components:update-mirror -- <folder>`
// Mirrors a component folder from its green ref to its public repository with Copybara
// (`copy.bara.sky` at the root). The folder is named as in copy.bara.sky, for example anima.
// MIRROR_TOKEN, when set, is given to git through the environment of the Copybara process only.
import { main } from "../../../core/src/index.ts";
import { updateMirror } from "../lib/mirror.ts";

await main(() => {
    const [folder, ...extra] = process.argv.slice(2);
    if (folder === undefined || extra.length > 0)
        throw new Error(
            "usage: components-update-mirror.ts <folder>, for example anima",
        );
    process.exitCode = updateMirror(folder, process.env["MIRROR_TOKEN"]);
});
