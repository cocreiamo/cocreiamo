// `mise run components:update-imports -- <folder>`
// Imports the pull requests a maintainer labelled on a component's public mirror into pull requests on
// the monorepo, and closes those already merged (`copy.bara.sky` at the root). The folder is the
// component whose mirror is read, as named in copy.bara.sky, for example anima.
import { main, requireEnv } from "../../../core/src/index.ts";
import { updateImports } from "../lib/mirror.ts";

await main(() => {
    const [folder, ...extra] = process.argv.slice(2);
    if (folder === undefined || extra.length > 0)
        throw new Error(
            "usage: components-update-imports.ts <folder>, for example anima",
        );
    updateImports(folder, requireEnv(["MIRROR_TOKEN"]).MIRROR_TOKEN);
});
