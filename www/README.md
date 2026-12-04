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

## Publishing

A push to `main` builds, tests and publishes: the workflow calls the shared
one of [cocreiamo/.github](https://github.com/cocreiamo/.github), which
uploads `_site/` to the bucket of the site through
[cocreiamo/sites](https://github.com/cocreiamo/sites). The headers the site
adds to the common ones are in `headers.json`. The token is in the
Environment `publish`, which only `main` enters.

Going back to an earlier version: run the workflow `CI` by hand with
`rollback` on, and a version if not the one before.

## Licence

The code is under the GNU Affero General Public License, version 3
([LICENSE](../LICENSE)). The texts, the images and the marks are not licensed
for reuse ([LICENSES/LicenseRef-AllRightsReserved.txt](../LICENSES/LicenseRef-AllRightsReserved.txt)).
Which file is which is declared in `REUSE.toml`.
