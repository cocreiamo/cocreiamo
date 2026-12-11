// What a pull request asks of Lighthouse CI (https://github.com/GoogleChrome/lighthouse-ci, the
// maintained tool: this file only words the call). One run is enough to judge the budgets of a
// static page; the budgets themselves are the site's own lighthouserc.json.

/** The version of @lhci/cli every site runs, so that the tool is downloaded once and cached under it. */
export const LIGHTHOUSE_VERSION = "0.16.1";

/** The arguments of `npx` that run the budgets of a built site over its folder. */
export function lighthouseArguments(folder: string, runs = 1): string[] {
    if (!Number.isInteger(runs) || runs < 1) throw new Error(`runs must be a whole number of one or more, not ${runs}`);
    return ["--yes", `@lhci/cli@${LIGHTHOUSE_VERSION}`, "autorun", `--collect.staticDistDir=${folder}`, `--collect.numberOfRuns=${runs}`];
}

/** The arguments of `npx` that only download the tool into the cache of npx. */
export function lighthouseWarmArguments(): string[] {
    return ["--yes", `@lhci/cli@${LIGHTHOUSE_VERSION}`, "--version"];
}
