---
type: work-item
state: done
closed: "2026-12-12"
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: high
scope: www
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; the outcome is a flag and adds the requirement everyHostASiteNamesIsDeclared to services/sites"
outcome: change
links: ["work/2026-12-04-harden-and-probe-the-workers-and-the-sites.md"]
touches:
  - "www/faro/**"
  - "www/headers.json"
  - "www/src/privacy-policy.md"
  - "www/src/privacy-notice.md"
  - "www/src/it/**"
value: 13
time-criticality: 13
risk-reduction: 13
size: 2
---

# The company site sends browser telemetry to a host that has no name, and its privacy text says otherwise

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

Found on 2026-12-09. Every page loads `/assets/js/faro.js`, which posts errors and web vitals to `https://faro.cocreiamo.com/collect`, and the content security policy in `www/headers.json` allows that origin. The name does not resolve (no address answers for it, from this machine), no unit of `infrastructure/` creates it, and the monorepo describes no collector. The privacy policy (English and Italian) says the data goes to that name "on our own servers", which contradicts the organization's decision that it runs no server of its own and is untrue today: either nothing is collected (the policy overstates) or the collector exists somewhere the code does not describe (a thing configured by hand, undeclared).

Acceptance (the founder chooses one; the recommendation is the first):

1. Remove the telemetry: the script, its bundle step, the CSP origin and the policy paragraphs (all four texts), and the cookie and privacy tests adapted; or
2. Describe the collector as code (a Worker or a managed service named in an ADR, the name attached by `infrastructure/`), and make the policy say what is true, with the processor named.
   In both cases a test fails when the CSP names an origin that no unit or ADR declares, and a test fails when the privacy text names a destination the CSP does not allow (and the reverse).

Verified by: the two tests with companions; the built site read in a browser with no failed request in the console; the status page of the site unaffected.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-09 the founder decided ([decision](../architecture/decisions/2026-12-09-browser-telemetry-stays-on-by-default-behind-a-flag.md)): «telemtria spenta con feature flag piuttosto. privacy tienila com'è. cioè per me non è giusto che telemetria stia spenta. di default deve essere attiva ANCHE SE IL CAZZO DI ENDPOINT NON FUNZIONA. è voluto che non funziona.» Outcome in the pull request that closes this record: the collector stays on by default, the privacy text is untouched, and a build with `TELEMETRY=off` switches it off (no script tag, no bundle, `connect-src 'none'`, written to `_headers.json`); tests cover both states. New requirement `everyHostASiteNamesIsDeclared` in the model of `services/sites` (test and `_detects_violation` companion): every host the policy or the scripts and styles of a site name is declared in its `hosts.json` with a reason; `www/hosts.json` declares `faro.cocreiamo.com`.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. founder decision in Log implemented: TELEMETRY flag in www/faro/bundle.ts, www/hosts.json declares faro.cocreiamo.com, services/sites/model/requirements/every-host-a-site-names-is-declared.sysml
