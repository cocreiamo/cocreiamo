---
name: using-google-cloud
description: "Use when running gcloud or giving anything access to Google Cloud: gcloud configurations and which one is ours, the project property, IAM roles at least privilege, service accounts and their keys, and Workload Identity Federation from GitHub Actions."
metadata:
  family: technology
  paths: ".github/workflows/**, **/*.tf, **/terragrunt.hcl, mise.toml"
---

# Using Google Cloud

How gcloud, IAM and federation from GitHub Actions work, from the vendor's documentation (sources below, read on 2026-12-03 and again on 2026-12-09), and the rules of the organization that follow. Where a rule says "read", it comes from the documentation and was not run by us. The units that hold our projects, identities and federation are in `infrastructure/`.

## Use this when

- Running `gcloud`, or writing a script or a task that calls it.
- Granting a person, a service account or a workflow access to a project.
- Letting a GitHub Actions job act on Google Cloud.

## Rules

1. **Our rule: gcloud runs only with the configuration `cocreiamo`.** A person's machine holds other configurations; a command run under the wrong one acts on the wrong account and project. The workspace folder sets `CLOUDSDK_ACTIVE_CONFIG_NAME = "cocreiamo"` in its `mise.toml`, so every command under it uses that configuration whatever is active elsewhere. Never `gcloud config configurations activate` to another one from a session of ours, and never `--configuration` of another.
2. **Configurations are named sets of properties; only one is active.** `gcloud config configurations create <name>` makes one (not yet used), `gcloud config configurations activate <name>` activates it, `gcloud config configurations list` shows name, active flag, account, project, zone and region, and `gcloud config list` shows the active one. `--configuration=<name>` applies to one command; `CLOUDSDK_ACTIVE_CONFIG_NAME` to every command of the terminal. Read: the page gives these scopes and states no precedence among the three, so do not rely on one; check what is active before a command that changes anything. Source: https://docs.cloud.google.com/sdk/docs/configurations.
3. **The account and the project are properties of the configuration** (`core/account`, `core/project`). Set the project with `gcloud config set project <id>` or `CLOUDSDK_CORE_PROJECT`, and name it on a command with `--project` when a script must not depend on what is set. Source: the same page.
4. **Take the sign-in from gcloud for the length of a command, and write no credential file.** `GOOGLE_OAUTH_ACCESS_TOKEN="$(gcloud auth print-access-token)"` after `gcloud auth login`, as the tasks of the infrastructure repository do. Check which account is active with `gcloud auth list` before relying on it. The pipeline holds no long-lived credential for Google Cloud (rule 8).
5. **Pin gcloud in `mise.toml` with an exact version** (594.0.1 in `infrastructure/mise.toml` on 2026-12-09), like every tool of ours (`skills/using-mise/SKILL.md`).
6. **Grant the smallest role at the smallest scope.** Do not grant basic roles (Owner, Editor, Viewer) in production unless there is no alternative: they hold thousands of permissions; use the most limited predefined or custom role, and use role recommendations and the Policy Simulator to replace a basic role. Child resources inherit allow policies from their parents, so a project-level grant applies to every resource in the project: grant on the resource (a bucket, a topic) where the role can be. Owner only where nearly universal access is required; Project and Folder IAM Admin can change allow policies without access to the resources, so treat them as powerful. Source: https://docs.cloud.google.com/iam/docs/using-iam-securely.
7. **One service account per application component, with only the permissions it needs.** Be careful with the Service Account User role: its holders reach everything the account can. Control who creates and manages service accounts. Prefer an alternative to a service account key (federation, impersonation); a key is never committed or left in a download folder, and if one is unavoidable it is rotated: create a new key, switch over, disable the old, delete it. Use conditional role bindings for temporary access, and review Cloud Audit Logs for changes to allow policies and use of keys. Source: the same page.
8. **A GitHub Actions job reaches Google Cloud by Workload Identity Federation, not by a stored key.** The job needs `permissions: id-token: write` (and `contents: read`), runs `actions/checkout` first, then `google-github-actions/auth` with `workload_identity_provider` (`projects/<project number>/locations/global/workloadIdentityPools/<pool>/providers/<provider>`; the project number, not its id) and, to go through a service account, `service_account`; without it the action uses direct federation. A downstream tool such as gcloud may need `project_id`; the action cannot infer it from a federated provider. Direct federation tokens last at most 10 minutes and not every resource supports it; a service account is needed to make access or ID tokens. Pools, providers and IAM bindings can take up to five minutes to propagate. Source: https://github.com/google-github-actions/auth.
9. **Always add an attribute condition to the provider.** The issuer of GitHub's tokens identifies the whole service, not our organization, so without a condition any GitHub repository could ask: `--attribute-condition="assertion.repository_owner == '<organization>'"` on `gcloud iam workload-identity-pools providers create-oidc`; claims must be mapped (`attribute.repository_owner=assertion.repository_owner`) before a condition or a policy can use them. Source: the auth action page and https://docs.cloud.google.com/iam/docs/best-practices-for-using-workload-identity-federation.
10. **Map `google.subject` to something unique and immutable, such as a repository id, not a name that can change or be reused;** one provider per pool; do not federate the same identity provider twice; grant `roles/iam.workloadIdentityUser` to specific external identities or narrowly matched groups, never to the whole pool; make the service account in the project of the resources it reaches; set the audience to the provider's URL; enable data access logs for the Security Token Service and IAM APIs in projects that hold pools or impersonated accounts. Source: the best-practices page.
11. **Our decision for the pipeline (ADR 0006 of `infrastructure/`):** two service accounts and two Environments. `plan` serves pull requests and the scheduled drift check, `apply` only the apply job on the default branch after approval; the federation accepts a token only from the repository and with the matching Environment, whose subject is `repo:<owner>/<repository>:environment:<name>` whatever started the job, and `apply` is further restricted by the Environment's branch rule and the `ref` claim. A pull request from a fork gets nothing; workflows use `pull_request`, never `pull_request_target`. The claims to check in a job's token are in `skills/using-github-job-tokens/SKILL.md`.

## Questions to answer before proposing

- Which configuration, account and project will the command run under, and was that read, not assumed?
- Is the role the smallest predefined one, granted on the smallest resource?
- Is there a key that federation or impersonation would replace?
- Does the provider carry an attribute condition, and can a branch or a fork reach the identity that changes things?

## Where the result goes

Projects, identities, federation and bindings as units in `infrastructure/`, applied by its pipeline; the person's own sign-in only for the bootstrap and for reading. Related skills: `using-github-job-tokens`, `using-github-actions`, `using-opentofu-terragrunt`, `using-mise`.

## Sources

- https://docs.cloud.google.com/sdk/docs/configurations: configurations, --configuration, CLOUDSDK_ACTIVE_CONFIG_NAME, project property; no precedence is stated. Read 2026-12-09, gcloud version 594.0.1.
- https://docs.cloud.google.com/iam/docs/using-iam-securely: least privilege, basic roles, service accounts and keys, conditional bindings. Read 2026-12-09, gcloud version 594.0.1.
- https://raw.githubusercontent.com/google-github-actions/auth/main/README.md: Workload Identity Federation from Actions, provider path with the project number, attribute condition, propagation of five minutes. Read 2026-12-09, google-github-actions/auth version v3.
- https://docs.cloud.google.com/iam/docs/best-practices-for-using-workload-identity-federation: attribute conditions, google.subject, one provider per pool, workloadIdentityUser grants, audience, data access logs. Read 2026-12-09, gcloud version 594.0.1.
