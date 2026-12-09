# Rolling back a Worker: build-cache, sites, status

For the three Workers of `services/` (`build-cache`, `sites`, `status`). It answers: which version is live, how to go back to the one before, and how to know it worked. Source of the commands: the vendor's documentation of `wrangler rollback`, `wrangler deployments` and `wrangler versions` (https://developers.cloudflare.com/workers/wrangler/commands/), to be read again before relying on a flag.

## What happens by itself

Each deploy workflow (`.github/workflows/deploy-<worker>.yml`) asks the Worker, right after its deploy, what it should answer (the "smoke test"):

| Worker        | Asked                                             | Expected                                             |
| ------------- | ------------------------------------------------- | ---------------------------------------------------- |
| `build-cache` | an unknown path, and `/credentials` with no token | 404 `not_found`; 401 `ERR_TOKEN_MISSING`             |
| `sites`       | the home of the company site                      | 200, an HTML page                                    |
| `status`      | `/status.json` of the status page                 | 200, JSON with the site's host and a list of `paths` |

It tries again for about a minute, then fails the run. A failed smoke test is followed by the step "Roll the Worker back to the previous version" (`wrangler rollback`), and the run stays red. Read the run's log to see which probe failed.

## What does not happen by itself

- A rollback restores the code and bindings of the previous version. It does not undo the migrations of the `status` database, which the deploy applied just before: a migration must therefore stay compatible with the previous code (add, never rename or drop in the same change).
- A rollback does not change secrets: the secrets of `build-cache` are set at deploy, so an older version runs with the current secrets.
- If the previous version was also bad, roll back to an older one by its id (below).

## Rolling back by hand

Needs a person with a token that may write Workers Scripts on the account, in the Environment's secrets or in `mise` tasks of the platform; never put a token in a file of this repository.

1. See the live version and the earlier ones: `npx wrangler deployments list` in the Worker's folder (the first entry is live). `npx wrangler versions list` shows the versions with their ids, dates and messages.
2. Go back to the previous one: `npx wrangler rollback --message "why"`; or to a chosen one: `npx wrangler rollback <version-id> --message "why"`.
3. Check it: `npx wrangler deployments status` names the live version; then ask the Worker what the smoke test asks (the table above) with `curl`, and read the answer.
4. Record it: a work record in `work/` with the time, the version left, the version restored and why; then fix forward on a branch. The next deploy on `main` replaces the restored version, so do not let a bad change stay on `main`: revert it there first.

## Without wrangler

The same through the API of the account: `GET /accounts/{id}/workers/scripts/{name}/deployments` lists them, and `POST /accounts/{id}/workers/scripts/{name}/deployments` with `strategy: percentage` and the version id at 100 percent makes a version live. Use it when `wrangler` itself fails.

## Trial

The rollback was tried once on `sites` with a deliberately failing smoke test on a branch; the date and the run are in the Log of `work/2026-12-09-workers-deploy-without-a-smoke-test-or-a-written-rollback.md`. Until that line is there, the rollback is written but not tried.
