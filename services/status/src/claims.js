// Who may set how a site is watched: a job of the organization's shared
// site workflow, run for the default branch of the repository of that
// site, on a machine of the hosting platform (ADR 0001).

export const OWNER_ID = "220197847";
export const SITE_WORKFLOW = "cocreiamo/.github/.github/workflows/site.yml@";
// A change of the default branch, or a run started by hand on it (a
// rollback). Every other event can run for a change not yet in it.
const EVENTS = ["push", "workflow_dispatch"];

/**
 * The first condition the claims of a verified token do not meet, by the
 * name of its claim; null when the job may set the configuration of the
 * site. A claim that is absent, or not a string, meets nothing.
 *
 * @param {Record<string, unknown>} claims
 * @param {import("./types").Site} site
 * @returns {string | null}
 */
export function failedCondition(claims, site) {
    if (claims.repository_owner_id !== OWNER_ID) return "repository_owner_id";
    if (claims.repository !== site.repository) return "repository";
    if (!EVENTS.some((event) => event === claims.event_name)) return "event_name";
    if (claims.ref !== "refs/heads/main") return "ref";
    if (claims.ref_type !== "branch") return "ref_type";
    if (typeof claims.job_workflow_ref !== "string" || !claims.job_workflow_ref.startsWith(SITE_WORKFLOW)) return "job_workflow_ref";
    if (claims.runner_environment !== "github-hosted") return "runner_environment";
    return null;
}
