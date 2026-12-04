# status

One Worker that watches every site of the organization and serves its
status page at `status.<name of the site>`. It checks each address every
five minutes and keeps only the changes of state; the design is in
[`docs/adr/`](docs/adr/README.md).

## What a site configures

Nothing, by default: its home page is checked and must answer `200`. A
site's repository may say otherwise, and the organization's shared workflow
of the sites sends it at each publication:

```json
{ "name": "Cocreiamo", "paths": ["/", "/contact/"], "expect": 200 }
```

Every field may be left out. The workflow sends it with the token the
hosting platform gives the job, asked for the audience
`https://status.cocreiamo.com`:

```sh
curl --silent --fail --request POST \
  --header "Authorization: Bearer $token" \
  --header "Content-Type: application/json" \
  --data @status.json \
  https://status.cocreiamo.com/config
```

Every site sends to that one address: the site is the one the list gives to
the repository the token names. It is accepted only from a job of that
repository, run for its default branch, defined by the shared workflow of
the sites, on a machine of the hosting platform. An empty object puts the
defaults back.

| Status | Meaning                                                           |
| ------ | ----------------------------------------------------------------- |
| 204    | Stored; the next run checks what it says.                         |
| 400    | Not a valid configuration; `reason` says why.                     |
| 401    | No token, or one not valid for this service.                      |
| 403    | A valid token of a job that may not configure; `condition` tells. |

## What anyone reads

- `https://status.<name of the site>/`: the page.
- `https://status.<name of the site>/status.json`: the same, as data.

## Settings

The list of sites is the platform's: a namespace of keys (`SITES`) that the
pipeline of cocreiamo/infrastructure writes, one key for each name a site
answers at, whose metadata gives the repository of the site and whether it
is watched. Only a watched site is checked, has a page and may be
configured. `wrangler.jsonc` holds the audience. The list, the database and
the queue are created by cocreiamo/infrastructure, which also attaches the
names and writes the secrets that deploy.

## Working here

```sh
mise install          # the tools, at the versions of mise.toml
mise run check        # every check, the same command CI runs
mise run format       # write the generated files and format
```

What the Worker must do is in `model/status.sysml`; each test in `tests/` is
named like the verification it implements, and no test reaches the network.
The instructions for AI agents are in `AGENTS.md`.

## Licence

GNU Affero General Public License, version 3: see [LICENSE](../../LICENSE).
