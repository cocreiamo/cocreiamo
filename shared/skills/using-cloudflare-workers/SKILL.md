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

1. **The free plan of Workers allows 100,000 requests a day, 100 Workers per account, 5 cron triggers, 10 ms of CPU and 50 subrequests.** Requests to the static assets of a Worker are free and unlimited, except those that match `run_worker_first` on the free plan, which count and answer 429 over the limit. Read in the vendor's documentation on 2026-12-09 (https://developers.cloudflare.com/workers/platform/limits/ and https://developers.cloudflare.com/workers/static-assets/billing-and-limitations/); read it again before relying on a figure.
2. **A request body to a Worker is limited to 100 MB on the Free and Pro plans of the zone**, so a larger upload does not pass through a Worker there. Read in the vendor's documentation on 2026-12-09 (same page, the limit depends on the plan of the zone).
3. **A Worker's repository deploys code and bindings; the platform attaches its names.** `wrangler deploy`, with a token holding Workers Scripts Write and Account Settings Read on the account and Workers Routes Write on all zones of the account, uploaded the Worker and failed to attach its custom domains, with "An unknown error has occurred [code: 10013]" and no reason; the same names attached with the resource `cloudflare_workers_custom_domain` and the platform's applying token. Observed on 2026-11-30. Unverified: which permission was missing.
4. **A custom domain can be attached only to a Worker that exists**, so a new Worker needs two applies: its deploy first, its name second. Observed.
5. **`wrangler deploy` with `workers_dev: false` and no route prints "No targets deployed" and succeeds**: the message is not a failure where the platform attaches the name (rule 3). Observed.
6. **The HSTS header a visitor receives is the zone's setting, `security_header`, which replaces the one the Worker sends**: change it in the zone, not in the code. Observed on 2026-11-30.
7. **`cloudflare_zone_setting` on a setting that already exists is created with no import.** Observed on 2026-11-30.
8. **An empty list of Worker scripts is not proof that none exists**: a reading token listed them as an empty list, with success, until it held Workers Scripts Read. Observed.
9. **`wrangler types` generates the types of the bindings from the configuration**, so they are not written by hand. Read in the command's `--help`, and observed working.
10. **`wrangler deploy --secrets-file` sets the Worker's secrets at deploy.** Read in the command's `--help`, and observed working.
11. **The package that runs tests of a Worker is `@cloudflare/vitest-plugin`**: `@cloudflare/vitest-pool-workers` is deprecated in its favour. Read in the README of the deprecated package on 2026-11-30; the documentation of 2026-12-09 (https://developers.cloudflare.com/workers/testing/vitest-integration/) recommends the plugin and points users of the pool to a migration guide, without the word deprecated.
12. **Tests of a Worker run in the Workers runtime, against a local R2**, and show the real behaviour of the storage: a conditional request answered a real 304 with its ETag. Observed.
13. **Each test of a Worker empties the buckets first.** In our setup the local storage was not reset between tests, so a test saw what an earlier one wrote. Observed; the documentation says the integration isolates storage per test file, not per test, which agrees; whether a setting resets it per test is not verified.
14. **To parse HTML in the Workers runtime, use `htmlparser2`**: `node-html-parser` failed to load there, because its dependency `css-what` could not be resolved. Observed.
15. **A cron trigger runs in UTC, with no promise of the second, and a change to a trigger can take up to 15 minutes to reach the network, so runs in that window can be missed.** The documentation does not say what happens when a `scheduled()` handler throws, so a Worker whose schedule matters tells a heartbeat that stops when the schedule stops (the way of `skills/verifying-hosted-first/SKILL.md`), and a page built from its results says when the last run is older than a declared limit. Read in the vendor's documentation on 2026-12-09 (https://developers.cloudflare.com/workers/configuration/cron-triggers/).
16. **D1 Time Travel keeps the history of every D1 database at no extra cost: 7 days on the Workers Free plan and 30 days on the Workers Paid plan.** `wrangler d1 time-travel info <database>` gives a bookmark (with `--timestamp` for a past moment) and `wrangler d1 time-travel restore <database> --timestamp=<unix seconds>` (or `--bookmark`) restores in place, cancelling in-flight queries; the restore prints the previous bookmark, which undoes it. Bookmarks older than the window cannot be used. Read in the vendor's documentation on 2026-12-09 (https://developers.cloudflare.com/d1/reference/time-travel/); not run by us yet. The procedure of the status database is `architecture/runbooks/restoring-the-status-database.md`.
17. **`wrangler d1 export <database> --remote --output=<file>` writes the schema and data as SQL, and a running export blocks other requests to the database.** It cannot export a database with virtual tables, and the page does not say whether a Worker can run it. Read in the vendor's documentation on 2026-12-09 (https://developers.cloudflare.com/d1/best-practices/import-export-data/); not run by us.

## Questions to answer before proposing

- Does the design stay within the limits of rule 1, and does any body exceed rule 2?
- Is the name asked of the platform, after a first deploy?
- Is a header the Worker sets replaced by a setting of the zone?
- Was a reading that found nothing made with a token that may read it?
- Does each test start from empty buckets by its own doing?
- Has a new library been seen to load in the Workers runtime, not only in Node?

## Where the result goes

Code, bindings and secrets in the Worker's repository and its `wrangler.jsonc`; names, zone settings and tokens in units of `infrastructure/`, asked for with a work record for it (`agents/platform.md`). The decision that rests on rule 3 is ADR 0001 of `services/sites/`.

The tests and their configuration in the Worker's repository.

## Sources

- https://developers.cloudflare.com/workers/platform/limits/: free plan limits, request body size, no bindings limit given. Read 2026-12-09, wrangler version ^4.0.0 declared.
- https://developers.cloudflare.com/workers/static-assets/billing-and-limitations/: static assets free and unlimited, the `run_worker_first` caveat. Read 2026-12-09, wrangler version ^4.0.0 declared.
- https://developers.cloudflare.com/workers/testing/vitest-integration/: the plugin, per-file storage isolation, local R2. Read 2026-12-09, @cloudflare/vitest-plugin version ^1.10.1 declared.
- https://developers.cloudflare.com/workers/configuration/cron-triggers/: UTC, propagation of up to 15 minutes, no timing promise, failure of a handler not documented. Read 2026-12-09, wrangler version ^4.0.0 declared.
- https://developers.cloudflare.com/d1/reference/time-travel/: 7 and 30 days of retention, restore in place, bookmarks. Read 2026-12-09, wrangler version ^4.0.0 declared.
- https://developers.cloudflare.com/d1/best-practices/import-export-data/: export with wrangler, blocking, virtual tables. Read 2026-12-09, wrangler version ^4.0.0 declared.
- https://developers.cloudflare.com/r2/api/workers/workers-api-reference/: the binding of a bucket, conditional reads. Read 2026-12-09, wrangler version ^4.0.0 declared.
