// `mise run components:promote -- <folder>`
// Advances green/<folder> to HEAD when the tests of the component and of the components it depends on pass.
import { capture, main, requireEnv, stream } from "../../../core/src/index.ts";
import { packagesOf, testsOf } from "../lib/components.ts";
import { succeeds } from "../lib/run.ts";

await main(() => {
    const [folder, ...extra] = process.argv.slice(2);
    if (folder === undefined || extra.length > 0)
        throw new Error(
            "usage: components-promote.ts <folder>, for example services/status",
        );
    const { GITHUB_REPOSITORY: repository } = requireEnv(["GITHUB_REPOSITORY"]);
    const packages = packagesOf(folder);
    const tests = testsOf(packages);
    if (tests.length > 0) stream("bazelisk", ["test", ...tests]);
    for (const name of packages) stream("mise", ["run", `//${name}:check`]);
    const sha = capture("git", ["rev-parse", "HEAD"]).trim();
    const ref = `heads/green/${folder}`;
    if (succeeds("gh", ["api", `repos/${repository}/git/ref/${ref}`])) {
        capture("gh", [
            "api",
            "--method",
            "PATCH",
            `repos/${repository}/git/refs/${ref}`,
            "-f",
            `sha=${sha}`,
            "-F",
            "force=false",
        ]);
    } else {
        capture("gh", [
            "api",
            "--method",
            "POST",
            `repos/${repository}/git/refs`,
            "-f",
            `ref=refs/${ref}`,
            "-f",
            `sha=${sha}`,
        ]);
    }
    console.log(`green/${folder} -> ${sha}`);
});
