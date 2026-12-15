# cocreiamo-www

The site at [cocreiamo.com](https://cocreiamo.com): static pages built with Eleventy and
Tailwind.

## Working here

```sh
mise run setup    # once, after the clone
mise run dev      # the site at http://localhost:8080, rebuilt on change
mise run build    # the site in _site/
mise run test
mise run ci       # everything a pull request must pass
```

## Telemetry

The browser collector (`faro/`) is on by default, even while its endpoint does not resolve yet, which is on purpose. A build with `TELEMETRY=off` switches it off: no script tag, no bundle, and `_headers.json`, which the build writes for the flag, allows no connection (`connect-src 'none'`). `headers.json` is the policy of the default; a run with the flag off must publish and check `_headers.json`, which the shared workflow does not yet take from the environment.

## Publishing

A merge into `main` publishes: `.github/workflows/ci.yml` builds and tests the site, then the
[platform](https://github.com/cocreiamo/platform) publishes the files. To go back, revert the commit.
The headers of every page are in `headers.json`.

## Licence

The code is under the GNU Affero General Public License, version 3
([LICENSE](../LICENSE)). The texts, the images and the marks are not licensed
for reuse ([LICENSES/LicenseRef-AllRightsReserved.txt](../LICENSES/LicenseRef-AllRightsReserved.txt)).
Which file is which is declared in `REUSE.toml`.
