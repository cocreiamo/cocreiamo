# Backups and baseline hardening

A note on what is kept and what is hardened, each claim with its proof. What is not claimed is listed at the end.

## What is kept, and for how long

| What                             | Kept as                                                                                     | Proof                                                                                                |
| -------------------------------- | ------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| The state of each unit           | Encrypted objects in a store that keeps the last ten versions and every version of one year | `runbooks/state.md` (the way back); `requirements/earlier-state-restorable.sysml`                    |
| The state store and its keys     | Cannot be removed by the pipeline; the store is not public                                  | `requirements/state-store-and-keys-not-removable.sysml`, `requirements/state-store-not-public.sysml` |
| The secrets                      | Encrypted in git, so the history of the repository is their backup                          | `requirements/no-secret-in-clear-in-repository.sysml`                                                |
| The versions of a site           | Five versions in the bucket of the site, one live, none removed while live                  | `services/sites/model/requirements/newest-versions-kept.sysml`, `live-version-never-removed.sysml`   |
| The code, the records, the plans | The monorepo; the old repositories are deleted only after their code moved                  | `runbooks/decommissioning.md`                                                                        |

## The baseline of hardening

| Surface                 | Baseline                                                                                          | Proof                                                                                                                                                              |
| ----------------------- | ------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| The default branch      | Protected; changed only by pull request                                                           | `requirements/main-branch-protected.sysml`                                                                                                                         |
| Workflows               | Minimal permissions, standard hosted runners, restricted outbound traffic                         | `shared/requirements/workflows-declare-minimal-permissions.sysml`, `workflows-run-on-standard-hosted-runners.sysml`, `hosted-runs-restrict-outbound-traffic.sysml` |
| The pipeline's identity | Least privilege, short-lived credentials, read and write separated                                | `requirements/pipeline-least-privilege.sysml`, `credentials-rotate.sysml`, `read-and-write-credentials-separated.sysml`                                            |
| Dependencies            | Every dependency pinned, every install from a lock file, updates proposed, findings fail the scan | `requirements/every-dependency-pinned.sysml`, `shared/requirements/the-vulnerability-scan-fails-on-a-finding.sysml`                                                |
| What is not recognised  | Treated as a door for the founder, never as allowed                                               | `requirements/what-is-not-recognised-is-a-door.sysml`                                                                                                              |

## What this note does not claim

- A restore test: the procedure to bring a state back is written, and no scheduled run restores one to see that it works.
- A backup of the database of the status pages beyond the platform's own point-in-time restore: `requirements/the-status-history-is-restorable.sysml` states the window of that restore and its drill, and a loss noticed after the window is not covered (`architecture/runbooks/restoring-the-status-database.md`).
- A hardening of the settings of the platforms beyond what is declared as code; what only the platform can show is in `configured-by-hand.yaml` and the recorded gaps.
