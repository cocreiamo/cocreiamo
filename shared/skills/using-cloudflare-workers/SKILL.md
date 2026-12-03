---
name: using-cloudflare-workers
description: "Use when writing, configuring, testing or deploying a Cloudflare Worker, or giving it a name on the network: the limits of the free plan, what a deploy does and does not attach, which headers the zone decides, and the package that tests it in the Workers runtime."
metadata:
  family: technology
  paths: "wrangler.jsonc, **/*.tf, vitest.config.*, **/*.test.ts"
---

# Cloudflare Workers

How the platform that runs Workers behaves, and how its tests behave in the Workers runtime, each rule with how it is known. Where a rule gives no day, the day was 2026-11-29 or 2026-11-30 and was not recorded. Storage is `skills/using-cloudflare-r2/SKILL.md`; how any test is written is `skills/running-tests/SKILL.md`; the permissions of a deploying token are `skills/using-cloudflare-tokens/SKILL.md`.

## Use this when

- Designing what a Worker serves, or checking a design against the plan's limits.
- Deploying a Worker, or asking the platform for its name.
- Setting up or changing the tests of a Worker.
- A test of a Worker passes alone and fails with others, or a library fails to load.

## Rules

1. **The free plan of Workers allows 100,000 requests a day, 100 Workers per account, 5 cron triggers, 10 ms of CPU and 50 subrequests.** Requests to the static assets of a Worker are free and unlimited. Read in the vendor's documentation on 2026-11-30 (https://developers.cloudflare.com/workers/platform/limits/); read it again before relying on a figure.
2. **A request body to a Worker is limited to 100 MB on the Free and Pro plans of the zone**, so a larger upload does not pass through a Worker there. Read in the vendor's documentation on 2026-11-30 (same page).
3. **A Worker's repository deploys code and bindings; the platform attaches its names.** `wrangler deploy`, with a token holding Workers Scripts Write and Account Settings Read on the account and Workers Routes Write on all zones of the account, uploaded the Worker and failed to attach its custom domains, with "An unknown error has occurred [code: 10013]" and no reason; the same names attached with the resource `cloudflare_workers_custom_domain` and the platform's applying token. Observed on 2026-11-30. Unverified: which permission was missing.
4. **A custom domain can be attached only to a Worker that exists**, so a new Worker needs two applies: its deploy first, its name second. Observed.
5. **`wrangler deploy` with `workers_dev: false` and no route prints "No targets deployed" and succeeds**: the message is not a failure where the platform attaches the name (rule 3). Observed.
6. **The HSTS header a visitor receives is the zone's setting, `security_header`, which replaces the one the Worker sends**: change it in the zone, not in the code. Observed on 2026-11-30.
7. **`cloudflare_zone_setting` on a setting that already exists is created with no import.** Observed on 2026-11-30.
8. **An empty list of Worker scripts is not proof that none exists**: a reading token listed them as an empty list, with success, until it held Workers Scripts Read. Observed.
9. **`wrangler types` generates the types of the bindings from the configuration**, so they are not written by hand. Read in the command's `--help`, and observed working.
10. **`wrangler deploy --secrets-file` sets the Worker's secrets at deploy.** Read in the command's `--help`, and observed working.
11. **The package that runs tests of a Worker is `@cloudflare/vitest-plugin`**: `@cloudflare/vitest-pool-workers` is deprecated in its favour. Read in the README of the deprecated package on 2026-11-30.
12. **Tests of a Worker run in the Workers runtime, against a local R2**, and show the real behaviour of the storage: a conditional request answered a real 304 with its ETag. Observed.
13. **Each test of a Worker empties the buckets first.** In our setup the local storage was not reset between tests, so a test saw what an earlier one wrote. Observed; whether a setting resets it is not verified.
14. **To parse HTML in the Workers runtime, use `htmlparser2`**: `node-html-parser` failed to load there, because its dependency `css-what` could not be resolved. Observed.

## Questions to answer before proposing

- Does the design stay within the limits of rule 1, and does any body exceed rule 2?
- Is the name asked of the platform, after a first deploy?
- Is a header the Worker sets replaced by a setting of the zone?
- Was a reading that found nothing made with a token that may read it?
- Does each test start from empty buckets by its own doing?
- Has a new library been seen to load in the Workers runtime, not only in Node?

## Where the result goes

Code, bindings and secrets in the Worker's repository and its `wrangler.jsonc`; names, zone settings and tokens in units of `cocreiamo/infrastructure`, asked for with an issue there (`agents/platform.md`). The decision that rests on rule 3 is ADR 0001 of `cocreiamo/sites`.

The tests and their configuration in the Worker's repository.
