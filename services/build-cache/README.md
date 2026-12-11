# build-cache

One Worker that gives a job of a product's default branch credentials to
write the organization's build cache. Anyone reads the cache; only such a
job writes it, with credentials that last an hour. The design is decided in
infrastructure/ (ADR 0015); what is local is in
[`docs/adr/`](docs/adr/README.md).

## The cache of Bazel

The Worker speaks the Bazel HTTP cache protocol
([ADR 0002](docs/adr/0002-the-worker-speaks-the-bazel-cache-protocol.md)):
`GET` and `HEAD` of `/ac/<sha256>` and `/cas/<sha256>` read an entry, with
no token; `PUT` stores one for a job that may write (the conditions below),
presenting its token as `Authorization: Bearer <token>`. A `/cas/` body
whose SHA-256 differs from its key is refused with 422 and not stored.

| Who                               | `--remote_cache`                           | Writes |
| --------------------------------- | ------------------------------------------ | ------ |
| A pull request, a fork, a person  | `https://cache.cocreiamo.com` (the bucket) | no     |
| A push to `main` of a listed file | `https://cache-credentials.cocreiamo.com`  | yes    |

The root `.bazelrc` holds the two configurations; CI chooses one.

## What a job sends for credentials

```sh
token="$(curl --silent --fail \
  --header "Authorization: Bearer $ACTIONS_ID_TOKEN_REQUEST_TOKEN" \
  "$ACTIONS_ID_TOKEN_REQUEST_URL&audience=https://cache.cocreiamo.com" | jq --raw-output .value)"

curl --silent --fail --request POST \
  --header "Authorization: Bearer $token" \
  https://cache-credentials.cocreiamo.com/credentials
```

The job needs `permissions: id-token: write`. No body is read.

## What it receives

```json
{
  "accessKeyId": "<access key id>",
  "secretAccessKey": "<64 hexadecimal characters>",
  "sessionToken": "<session token>",
  "endpoint": "https://<account>.r2.cloudflarestorage.com",
  "bucket": "build-cache",
  "expiresAt": "2026-11-30T17:00:00.000Z"
}
```

The three credentials are those of any client of the S3 protocol
(`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`), with
the region `auto`. They read and write objects under `ac/`, `cas/` and
`mirror/` of that bucket for one hour. They cannot list, delete or copy.

## When it refuses

| Status | Body                                                           | Meaning                                                     |
| ------ | -------------------------------------------------------------- | ----------------------------------------------------------- |
| 401    | `{"error":"unauthorized","reason":"<code>","claim":"<claim>"}` | No token, or one that is not valid for this service.        |
| 403    | `{"error":"forbidden","condition":"<claim>"}`                  | A valid token of a job that may not write; the claim tells. |
| 404    | `{"error":"not_found"}`                                        | Any path other than `/credentials`.                         |
| 405    | `{"error":"method_not_allowed"}`                               | Any method other than `POST`.                               |
| 500    | `{"error":"not_configured"}`                                   | A setting of the Worker is missing.                         |

The `reason` of a 401 is the code the verifying library gives, and `claim`
is present when one claim is at fault (`aud`, `iss`, `exp`, `nbf`).

## Who may write

`writers.json` lists the repositories and, for each, the workflow files of
its default branch whose jobs may write. The conditions and their reasons
are in [ADR 0001](docs/adr/0001-conditions-on-the-token-and-credentials-signed-in-the-worker.md).
Adding a workflow file is a pull request here.

## Settings

`wrangler.jsonc` holds the two that are public, `AUDIENCE` and `BUCKET`. The
three of the storage (`R2_ACCOUNT_ID`, `R2_PARENT_ACCESS_KEY_ID`,
`R2_PARENT_SECRET_ACCESS_KEY`) are secrets of this repository, written by
infrastructure/ and given to the Worker at each deploy. The name
the Worker answers at is attached there too.

## Working here

```sh
mise install          # the tools, at the versions of mise.toml
mise run check        # every check, the same command CI runs
mise run format       # write the generated files and format
```

`mise run check` calls the scripts of `package.json` (`npm run format`,
`npm run types`, `npm test`) and `npx wrangler deploy --dry-run`, and adds
the checks of the organization: licences, secrets, workflows, names,
comments, the requirements model and its tests. The types of the runtime and
of `wrangler.jsonc` are written by `npm run types` to `.cache/`.

What the Worker must do is in `model/build-cache.sysml`; each test in
`tests/` is named like the verification it implements, and no test reaches
the network or the storage. The instructions for AI agents are in
`AGENTS.md`.

## Licence

GNU Affero General Public License, version 3: see [LICENSE](LICENSE).
