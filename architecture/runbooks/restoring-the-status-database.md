# Restoring the database of the status pages

The history of the status pages (the changes of state, the daily uptime and the incidents of ninety days) lives in one D1 database, `status`, of the account. This runbook says what keeps it, how to return to an earlier moment and how the restore is drilled. The requirement is `theStatusHistoryIsRestorable` of `infrastructure/`.

## What is the backup

The backup is D1 Time Travel, the point-in-time restore the platform keeps for every database, with nothing to schedule and no extra cost. The vendor's documentation (https://developers.cloudflare.com/d1/reference/time-travel/, read 2026-12-09) gives a window of 7 days on the Workers Free plan and 30 days on the Workers Paid plan; the account is on the Free plan today, so the window is 7 days (`minRestoreWindowSeconds` of the requirement). Restores are in place and overwrite the database; a restore reports the bookmark from before it, which undoes it.

What this covers: a bad migration, a bad write or a deleted table noticed within 7 days. What it does not cover: a loss noticed later, or the loss of the account. The data is derived (only the changes of state of sites that can be checked again) and the pages recover their shape from new checks within minutes, so a longer window was not bought. A paid plan, or a scheduled export to a bucket (`wrangler d1 export status --remote`, which blocks the database while it runs, https://developers.cloudflare.com/d1/best-practices/import-export-data/), is the answer if the founder wants more; it is not built.

## Before a migration

The deploy applies the migrations of `services/status/migrations/` with `wrangler d1 migrations apply status --remote`. Before merging a pull request that adds a migration, write down the current bookmark:

1. `npx wrangler d1 time-travel info status` in `services/status/`, with the deploy token of the Environment or the maintainer's own sign-in.
2. Put the bookmark in the Log of the work item of the change.

## Returning to an earlier moment

1. Choose the moment (a Unix timestamp, in seconds) before the fault, within the window.
2. `npx wrangler d1 time-travel info status --timestamp=<moment>` prints the bookmark of that moment; check that it exists.
3. `npx wrangler d1 time-travel restore status --timestamp=<moment>` (or `--bookmark=<bookmark>`); it asks for confirmation. In-flight queries are cancelled and the database is overwritten.
4. Write down the previous bookmark that the restore prints: `npx wrangler d1 time-travel restore status --bookmark=<previous bookmark>` undoes it.
5. Open `https://status.<a watched site>/status.json` and check that the history is the one expected. Writes between the moment and the restore are lost; the next five-minute run writes the state again.

The checks of the sites go on during a restore: for a few minutes the page may say that the checks have stopped (`thePageSaysWhenTheChecksHaveStopped`), which is true.

## The drill

Once a month the maintainer proves that the restore works, with `deadlines.yaml` of `infrastructure/` as the reminder (its entry "restore drill of the status database"). The restore is in place, so the drill goes to a moment shortly before and back:

1. Note the current bookmark: `info` as above (call it B0) and the number of rows of `events` (`npx wrangler d1 execute status --remote --command "SELECT COUNT(*) FROM events"`).
2. Restore to the timestamp of one hour ago (steps 2 and 3 above). The number of rows of `events` is the same or smaller, and `status.json` answers.
3. Restore to B0, then read the number of rows again: it equals the first, or exceeds it by the changes of state of the minutes in between.
4. Record the date, the two row counts and the result in the Log of the work item "the history of the status pages ... no copy and no drill", and move the date of the entry in `deadlines.yaml` one month on.

An export, if one is ever scheduled, adds a second drill: import it into a scratch database and compare the pages' computation with the live page.
