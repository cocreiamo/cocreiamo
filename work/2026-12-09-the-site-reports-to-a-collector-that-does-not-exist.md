---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: high
scope: www
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; the fix adds the requirement everyHostASiteNamesIsDeclared to services/sites"
outcome: change
links: ["work/2026-12-04-harden-and-probe-the-workers-and-the-sites.md"]
touches:
  - "www/faro/**"
  - "www/headers.json"
  - "www/src/privacy-policy.md"
  - "www/src/privacy-notice.md"
  - "www/src/it/**"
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
- 2026-12-09 fix in a pull request (the one that closes this record), without the policy text changed and without a server: the pages no longer load the collector and the build no longer writes its bundle (the sources in `www/faro/` stay, disabled until an endpoint of ours exists), and the policy allows no connection (`connect-src 'none'`), so the site sends nothing to a name that does not resolve and the privacy text, unchanged, stays true. The decision between removing the text and describing a real collector (the two options above) stays with the founder, and the text is untouched. New requirement `everyHostASiteNamesIsDeclared` in the model of `services/sites` (test and `_detects_violation` companion, the companion seen failing with the check disabled): every host the policy or the scripts and styles of a site name is declared in its `hosts.json` with a reason; `www/hosts.json` declares none.
