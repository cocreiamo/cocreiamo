import WRITERS from "../writers.json";

// A change of the default branch, or the schedule. Every other event can be
// started by someone who cannot change that branch, or runs for a change not
// yet in it, even when its token says the default branch (ADR 0001).
const EVENTS = ["push", "schedule"];

/**
 * The first condition that the claims of a verified token do not meet, by
 * the name of its claim; null when the job may write. A claim that is
 * absent, or not a string, meets nothing.
 *
 * @param {Record<string, unknown>} claims
 * @param {import("./types").Writer[]} [writers]
 * @returns {string | null}
 */
export function failedCondition(claims, writers = WRITERS) {
    // The identifier first: a name can be taken by another repository after a rename.
    const writer = writers.find((entry) => entry.repository_id === claims.repository_id);
    if (!writer) return "repository_id";
    if (claims.repository_owner_id !== writer.repository_owner_id) return "repository_owner_id";
    if (claims.repository !== writer.repository) return "repository";
    if (!EVENTS.some((event) => event === claims.event_name)) return "event_name";
    if (claims.ref !== "refs/heads/main") return "ref";
    if (claims.ref_type !== "branch") return "ref_type";
    if (!writer.workflow_refs.some((ref) => ref === claims.workflow_ref)) return "workflow_ref";
    const reusable = writer.reusable_workflow_refs.some((ref) => ref === claims.job_workflow_ref);
    if (claims.job_workflow_ref !== claims.workflow_ref && !reusable) return "job_workflow_ref";
    if (claims.runner_environment !== "github-hosted") return "runner_environment";
    return null;
}
