# Secrets: add or replace one

How a credential of a platform enters the repository
([ADR-0005](../adr/0005-secrets-in-the-repository.md)). A secret is a
value in an encrypted file; its name is public, its value never is.

## Which file

| The credential                  | Goes in                         | Who can read it afterwards        |
| ------------------------------- | ------------------------------- | --------------------------------- |
| Only reads                      | `secrets/plan.enc.yaml`         | The pipeline, and the maintainer  |
| Can change something            | `secrets/apply/<NAME>.enc.yaml` | Only the pipeline when it applies |
| A recovery code of an account   | `secrets/recovery.enc.yaml`     | Only the maintainer               |
| An identifier or address a unit | `<unit>/inputs.enc.yaml`        | The pipeline, and the maintainer  |

A secret is named like the variable its provider reads, so that the
pipeline can hand it over without knowing what it is.

## Add or replace

1. Create the credential in the console of its platform, with the least it
   needs. Copy it; do not save it anywhere.
2. Write it:

   ```sh
   mise run secrets:set <NAME>            # a credential that only reads
   mise run secrets:set <NAME> --apply    # a credential that can change something
   ```

   The command asks for the value without showing it. The value is never an
   argument, so it stays out of the history of the shell.

3. Open a pull request with the file. The plan of the pull request uses the
   new value if it only reads; a value that changes is used for the first
   time by the apply after the merge.
4. When the pipeline has run with the new value, **revoke the old one at
   its source**. The old ciphertext stays in the public history for ever:
   only the revocation makes it worthless.
5. If the credential expires, write the date in `deadlines.yaml`.

## Which token of the edge platform does what

Three tokens, each for one thing (requirement R42):

| The token                   | Does                                                                            | Never                      |
| --------------------------- | ------------------------------------------------------------------------------- | -------------------------- |
| The one that reads          | Reads what a plan compares                                                      | Changes anything           |
| The one that applies        | Changes every resource                                                          | Creates or changes a token |
| The one that changes tokens | Gives the two above their permissions, and creates the tokens the code declares | Touches any other resource |

A permission one of the first two lacks is not added in the console: add
its name to `bootstrap/pipeline-permissions.json` (read by the resource
`cloudflare_account_token.pipeline` of `bootstrap/cloudflare-tokens.tf`) and
merge it. The founder
applies the bootstrap by hand with the token that changes tokens; the plan
of that run is read first, because an update replaces the whole token and
what the code does not name is removed from it. A permission of a zone or of
a bucket goes to `pipeline_token_other_policies`, with its resources; the
task `tokens:generate-inputs` writes what the tokens hold today there, and the
plan stops when an update would strip any of it.

## Read a file the maintainer may read

For example `tenants.enc.yaml`, to know which tenant a codename stands for
([ADR-0011](../adr/0011-tenant-codenames.md)). From the root of the
repository, with the maintainer's own sign-in of `gcloud`, for the length
of the command:

```sh
GOOGLE_OAUTH_ACCESS_TOKEN="$(gcloud auth print-access-token)" mise exec -- sops decrypt tenants.enc.yaml
```

- `sops: command not found`: the tools are installed by mise; run the
  command through `mise exec --`.
- `PermissionDenied` on the key: without the token `sops` takes the
  default credentials of the machine, which may be another account's. With
  the token, check which account is active with `gcloud auth list`.

What is printed stays on the terminal: a real name of a tenant never goes
in a file, an issue, a pull request or a commit.

## When it goes wrong

- A value pasted wrongly shows only when a plan or an apply fails. Read the
  failure with `mise run plan:show -- <run id>`, then write the value again.
- A credential that can change something cannot be read back by anyone. If
  in doubt, create a new one and replace the file.

## Never

- A secret in a variable or a secret of GitHub: GitHub stores none.
- A secret in a commit message, an issue or a pull request.
- A key file of a service account: the platform refuses to create one.
