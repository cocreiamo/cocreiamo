// The audit log of the edge platform is read daily through its API, and only the encrypted copy
// leaves the job: what the workflow, the task and the archive's own code must say.
export interface EdgeAuditInput {
    /** The text of the workflow that runs the task. */
    readonly workflow: string;
    /** The text of the task (src/audit/edge-log.ts). */
    readonly task: string;
    /** The text of bootstrap/audit-log.tf, which creates the archive. */
    readonly archive: string;
}

export function edgeAuditFaults({
    workflow,
    task,
    archive,
}: EdgeAuditInput): string[] {
    const faults: string[] = [];
    const need = (ok: boolean, message: string): void => {
        if (!ok) faults.push(message);
    };
    need(workflow.includes("schedule:"), "the workflow is not scheduled");
    need(
        workflow.includes("environment: audit-archive"),
        "the workflow does not run in the audit-archive Environment",
    );
    need(
        !workflow.includes("environment: plan"),
        "the workflow runs in the plan Environment",
    );
    need(
        workflow.includes("mise run audit:fetch-edge-log"),
        "the workflow does not run the task",
    );
    need(
        !workflow.includes("upload-artifact"),
        "a second copy of the log leaves the job as an artifact",
    );
    need(
        !workflow.includes("gcloud storage cp"),
        "the workflow copies to the archive itself",
    );
    need(
        task.includes('credentials(context, "plan")'),
        "the task does not read with the credentials that only read",
    );
    need(
        task.includes('seal(context, "edge-audit")'),
        "the task does not encrypt the log",
    );
    const bucket =
        /resource "google_storage_bucket" "audit_archive" \{.*?name\s*=\s*"([^"]+)"/s.exec(
            archive,
        );
    need(
        bucket !== null &&
            task.includes(`"${bucket[1] ?? ""}"`) &&
            task.includes("/edge/"),
        "the task does not archive to the bucket that bootstrap/audit-log.tf creates",
    );
    need(
        !task.includes("--no-clobber") &&
            archive.includes("roles/storage.objectCreator"),
        "the archive may be replaced",
    );
    const sealed = task.indexOf('seal(context, "edge-audit")');
    const copied = task.indexOf('"storage"');
    need(
        sealed !== -1 && copied !== -1 && sealed < copied,
        "the log is copied before it is encrypted",
    );
    need(
        copied !== -1 && !task.slice(copied).includes('"edge-audit.log"'),
        "a file that is not encrypted leaves the job",
    );
    return faults;
}
