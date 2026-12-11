---
id: "2026-12-04-harden-and-probe-the-workers-and-the-sites"
scope: architecture
title: "DSOMM gap: harden and probe the Workers and the sites"
type: work-item
state: open
owner: platform
author: author / architecture-profile-dsomm (sonnet) from cocreiamo
priority: normal
created: "2026-12-04"
satisfies: [conformanceByProfile]
links:
  - "architecture/compliance/README.md"
  - "work/2026-12-04-compliance-profile-owasp-dsomm-5-1-0.md"
  - "work/2026-12-04-property-tests-and-a-dynamic-scan-for-the-workers-and-sites.md"
  - "architecture/model/stakeholder/security-control-with-the-owner.sysml"
value: 5
time-criticality: 2
risk-reduction: 8
size: 8
---

# DSOMM gap: harden and probe the Workers and the sites

## Description

Map the first level of the application security verification standard to the Workers and the sites, record which items are met by which requirement and close the rest; state as a requirement and check by a test that every database query binds its values; schedule the periodic test from outside that finds names and ports that are not declared, as the stakeholder requirement on security control with the owner asks.

Activities of the profile ([`2026-12-04-compliance-profile-owasp-dsomm-5-1-0`](2026-12-04-compliance-profile-owasp-dsomm-5-1-0.md)) that this record closes, identified by dimension, sub-dimension, level and the start of the activity id:

- Implementation / Application Hardening / level 1, `b597928e`: The mapping of the standard to the Workers and the sites is not done.
- Implementation / Application Hardening / level 1, `00e91a8a`: The rule and a check that finds a query built from input are not written.
- Implementation / Application Hardening / level 2, `cf819225`: Same gap as the half-level activity; the figure is read from the mapping.
- Test and Verification / Dynamic depth for infrastructure / level 2, `a6c4cefb`: The periodic attack test is not scheduled and the discovery of names is not run.

Done when the mapping is written, the parameterised-query requirement has a check and a test that fails on a query built from input, and the outside test has run once.

## Log

- 2026-12-04T09:53Z opened by author / architecture-profile-dsomm (sonnet) from cocreiamo: gap of the profile of OWASP DSOMM 5.1.0
