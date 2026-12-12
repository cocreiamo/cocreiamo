# sites

One Worker that serves the static sites of the organization's clients. Each
site has its own bucket; the Worker picks the bucket from the name asked and
serves the version that is live.

## How a site lies in its bucket

```text
current.json                     which version is live, its headers and its links
versions/<version>/...           the files of one version
versions/<version>/_site.json    the headers of that version, and the Link of each page
```

A version is named by the time of its publication. The newest five are kept.

## Publishing, from the repository of a site

```sh
site publish _site --headers headers.json   # upload, then make it live
site versions                               # what is in the bucket
site rollback                               # back to the version before
site rollback 2026-11-30T10-23-20Z          # back to the one named
```

The files are uploaded first and the pointer is moved last, so a visitor
sees the old site whole or the new site whole. A rollback rewrites the
pointer and uploads nothing; it is seen everywhere within ten seconds.

The command reads `SITE_BUCKET`, `R2_ACCOUNT_ID`, `R2_ACCESS_KEY_ID` and
`R2_SECRET_ACCESS_KEY`. The credentials are of a token that reads and writes
that bucket alone, so the repository of one site cannot touch another.

## Checking a site

```sh
site check _site --headers headers.json --hosts hosts.json
```

What every site must hold, whoever built it: a declared
`Content-Security-Policy` with a `default-src`, an `index.html`, no page
that loads a script, a style, an image or a frame from another host, and every
host that its policy or its scripts and styles name declared in `hosts.json`,
`{ "hosts": [{ "host": "...", "reason": "..." }] }` (a site that names none
declares an empty list). The
requirements are in `model/sites.sysml` (package `SiteStandards`); a site
carries no model of its own. From a workflow:

```yaml
- uses: cocreiamo/cocreiamo/services/sites/check@<commit>
  with:
    folder: _site
    headers: headers.json
    hosts: hosts.json
```

## Publishing from a workflow

```yaml
concurrency:
  group: publish
  cancel-in-progress: false
steps:
  - uses: cocreiamo/cocreiamo/services/sites@<commit>
    with:
      folder: _site
      headers: headers.json
      bucket: ${{ vars.SITE_BUCKET }}
      account-id: ${{ secrets.R2_ACCOUNT_ID }}
      access-key-id: ${{ secrets.R2_ACCESS_KEY_ID }}
      secret-access-key: ${{ secrets.R2_SECRET_ACCESS_KEY }}
```

The variable and the secrets are written in the repository of the site by
infrastructure/. Two publications of one site never run together:
the `concurrency` group queues them. A file is read whole before it is
uploaded, which suits pages and images and not videos.

## Rolling back from a workflow

```yaml
- uses: cocreiamo/cocreiamo/services/sites/rollback@<commit>
  with:
    version: "" # empty: the version before the live one
    bucket: ${{ vars.SITE_BUCKET }}
    account-id: ${{ secrets.R2_ACCOUNT_ID }}
    access-key-id: ${{ secrets.R2_ACCESS_KEY_ID }}
    secret-access-key: ${{ secrets.R2_SECRET_ACCESS_KEY }}
```

It rewrites the pointer, uploads nothing, and prints the versions kept.

## Previews of pull requests

A pull request of a site of this repository gets its built site at
`https://pr-N.<preview host>/`. A workflow started by the pull request builds
the site with no secret and keeps it as an artifact; when it has finished, a
workflow started by `workflow_run`, which runs from the default branch, enters
the Environment of the previews and runs `site preview <folder> --host <preview
host> --headers <file>` (the action `preview/`). The command reads the run
GitHub describes (`GITHUB_EVENT_NAME`, `GITHUB_REF`, `GITHUB_REPOSITORY`,
`GITHUB_EVENT_PATH`), publishes nothing for a fork or a failed build, refuses
any other run, and uploads the files under `pr-N/` of the preview bucket. The
Worker serves a preview when the list of sites holds the preview host with
`{"binding": "<preview binding>", "preview": true, "days": 14}`; every answer
carries `X-Robots-Tag: noindex, nofollow` and a preview older than its days is
refused with 410. A site gets previews by a line in `previews` of
`shared/facts/sites.cue`. The reasons are in
`docs/adr/0002-a-preview-of-a-pull-request-in-a-bucket-of-its-own.md`.

## Adding a site

In `wrangler.jsonc`, the bucket in `r2_buckets`. Then the Worker is deployed.
The bucket, the token of the site, the name attached to the Worker and the
site's entry in the one list of the sites (KV, read as `SITES`) are declared
in infrastructure/ (unit `sites`). The limit is the number of
bindings of one Worker, about five thousand.

## What every site gets

- `index.html` for a folder, a redirect when the slash is missing, the
  site's own `404.html`.
- The security headers common to all, plus the ones the site declares (its
  `Content-Security-Policy`).
- A `Link` header on each page that preloads its stylesheets and the woff2
  fonts they declare, read from the build at publication, which the edge
  replays as Early Hints.
- No cache for pages, a year for files with a hash in their name, five
  minutes for the rest.
- Files and folders that start with `_` or `.` are not served, except
  `/.well-known/`.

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

What the Worker and the command must do is in `model/sites.sysml`; each
test in `tests/` is named like the verification it implements. Decisions are
in `docs/adr/`, and the instructions for AI agents in `AGENTS.md`.

## Licence

GNU Affero General Public License, version 3: see [LICENSE](../../LICENSE).
