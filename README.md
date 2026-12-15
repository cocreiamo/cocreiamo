# cocreiamo-www

The site at [cocreiamo.com](https://cocreiamo.com): static pages built with Eleventy and
Tailwind.

## Working here

```sh
npm ci
npm run dev      # the site at http://localhost:8080, rebuilt on change
npm run build    # the site in _site/
npm test
```

## Telemetry

The browser collector (`faro/`) is on by default, even while its endpoint does not resolve yet, which is on purpose. A build with `TELEMETRY=off` switches it off: no script tag, no bundle, and `_headers.json`, which the build writes for the flag, allows no connection (`connect-src 'none'`). `headers.json` is the policy of the default; a run with the flag off must publish and check `_headers.json`, which the shared workflow does not yet take from the environment.

## Publishing

The site is served by [Workers Static Assets](https://developers.cloudflare.com/workers/static-assets/):
files only, no code of ours. `wrangler.jsonc` says where; `headers.json` holds the headers of every
page, which the build writes to `_site/_headers`.

```sh
npm run build && npx wrangler deploy    # publish
npx wrangler rollback                   # back to the version before
```

## Licence

The code is under the GNU Affero General Public License, version 3
([LICENSE](../LICENSE)). The texts, the images and the marks are not licensed
for reuse ([LICENSES/LicenseRef-AllRightsReserved.txt](../LICENSES/LicenseRef-AllRightsReserved.txt)).
Which file is which is declared in `REUSE.toml`.
