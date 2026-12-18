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

The pages load `https://faro.cocreiamo.com/faro.js`, which sends how fast they are and their errors. The service is in [`platform`](https://github.com/cocreiamo/platform/tree/main/receive-browser-telemetry); the whistleblowing pages do not load it.

## Publishing

A merge into `main` publishes: `.github/workflows/ci.yml` builds and tests the site, then the
[platform](https://github.com/cocreiamo/platform) publishes the files. To go back, revert the commit.
The headers of every page are in `src/_headers`.

## Licence

All rights reserved: no licence is granted ([LICENSE](LICENSE)). Files taken from others keep their own licence;
`REUSE.toml` says which, and `LICENSES/` holds their texts.
