---
id: "2026-12-09-browser-telemetry-stays-on-by-default-behind-a-flag"
date: "2026-12-09"
decided: "The browser telemetry of the site (the Faro collector in www/faro) stays on by default, even though its endpoint does not resolve yet, which is on purpose. A feature flag switches it off at build time. The privacy and cookie pages are not touched."
words: "«telemtria spenta con feature flag piuttosto. privacy tienila com'è. cioè per me non è giusto che telemetria stia spenta. di default deve essere attiva ANCHE SE IL CAZZO DI ENDPOINT NON FUNZIONA. è voluto che non funziona.»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Remove the collector, its bundle step, the policy origin and the privacy paragraphs: not chosen, the founder wants the telemetry on."
  - "Turn the collector off in the code with no way back (the first version of the pull request): not chosen, the founder wants it on by default."
  - "Describe a real collector now (a Worker or a managed service): not chosen, the endpoint does not work yet on purpose."
applied_in:
  - "www/faro/flag.ts"
  - "www/README.md"
  - "www/hosts.json"
  - "work/2026-12-09-the-site-reports-to-a-collector-that-does-not-exist.md"
recorded_by: copilot
---

## Context

The audit of 2026-12-09 found that every page loads a collector that posts to `https://faro.cocreiamo.com/collect`, a name that does not resolve.

## Decision

1. The collector is on by default; the endpoint failing is intended for now.
2. The build reads `TELEMETRY`: `off` switches the collector off (no script tag, no bundle, `connect-src 'none'`); anything else or unset leaves it on.
3. The host is declared, with its reason, in `www/hosts.json`, so that the site check knows every host the site names.
4. The privacy and cookie pages stay as they are.

## Consequences

The default build behaves as before. The shared workflow does not yet pass the flag to the build; a run with the flag off publishes the policy of `_headers.json`, as the README of `www/` says.
