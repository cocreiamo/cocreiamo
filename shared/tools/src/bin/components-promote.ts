// `mise run components:promote -- <folder>`
// Advances green/<folder> to HEAD when the tests of the component and of the components it depends on
// pass. git refuses a push that is not a fast-forward, so a green ref is never moved back or aside;
// GH_TOKEN reaches git through the environment of the push only.
import { capture, main, requireEnv, stream } from "../../../core/src/index.ts";
import { packagesOf, testsOf } from "../lib/components.ts";
import { gitTokenEnvironment } from "../lib/run.ts";

await main(() => {
    const [folder, ...extra] = process.argv.slice(2);
    if (folder === undefined || extra.length > 0)
        throw new Error(
            "usage: components-promote.ts <folder>, for example services/status",
        );
    const { GH_TOKEN: token } = requireEnv(["GH_TOKEN"]);
    const packages = packagesOf(folder);
    const tests = testsOf(packages);
    if (tests.length > 0) stream("bazelisk", ["test", ...tests]);
    for (const name of packages) stream("mise", ["run", `//${name}:check`]);
    const sha = capture("git", ["rev-parse", "HEAD"]).trim();
    capture("git", ["push", "origin", `${sha}:refs/heads/green/${folder}`], {
        env: gitTokenEnvironment(token),
    });
    console.log(`green/${folder} -> ${sha}`);
});
