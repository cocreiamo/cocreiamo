# cocreiamo-www

The site at [cocreiamo.com](https://cocreiamo.com): static pages built with Eleventy and
Tailwind.

## What is where

This repository is a client of the [platform](https://github.com/cocreiamo/platform): each of its projects is a folder
of the root. Today it has one, the site, in `www/`.

- The root holds what belongs to the whole repository: `resources.yaml` (what the site needs online), `mise.toml` and
  `mise.lock` (the commands and the tools), `.github/`, `SECURITY.md`, and the licences.
- `www/` holds the site: its pages in `www/src`, its tests in `www/tests`, and its dependencies in `www/package.json`.

## Working here

Run the commands from the root: `mise.toml` says that they work in `www/`.

```sh
mise run setup    # once, after the clone
mise run dev      # the site at http://localhost:8080, rebuilt on change
mise run build    # the site in www/_site/
mise run test
mise run ci       # everything a change must pass
```

## Vitals

The pages load `https://vitals.cocreiamo.com/vitals.js`, which sends how fast they are and their errors. The service is in [`platform`](https://github.com/cocreiamo/platform/tree/main/services/vitals); the whistleblowing pages do not load it.

## Publishing

A merge into `main` publishes: `.github/workflows/lifecycle.yml` builds and tests the site, then the
[platform](https://github.com/cocreiamo/platform) publishes the files of `www/_site`. To go back, revert the commit.
The headers of every page are in `www/src/_headers`.

## Licence

All rights reserved: no licence is granted ([LICENSE](LICENSE)). Files taken from others keep their own licence;
`REUSE.toml` says which, and `LICENSES/` holds their texts.
