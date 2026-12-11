---
id: "2026-12-04-evaluate-a-component-before-adopting-it"
scope: architecture
title: "DSOMM gap: evaluate a component before adopting it"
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
  - "third_party/"
  - "infrastructure/requirements/an-adopted-text-keeps-its-authors-licence.sysml"
value: 5
time-criticality: 3
risk-reduction: 8
size: 3
---

# DSOMM gap: evaluate a component before adopting it

## Description

Pins and scans protect against a known vulnerability, not against a package that does not exist, belongs to another publisher or is kept by an account at risk. Write the criteria (existence, name and publisher, activity of maintenance, the way the maintainers sign in, lookalike names, the result of the vulnerability scan, a preference for what the monorepo already uses) and require a line of the evaluation in the record of every adoption of a dependency, a fork or an image, agent-proposed ones included.

Activities of the profile ([`2026-12-04-compliance-profile-owasp-dsomm-5-1-0`](2026-12-04-compliance-profile-owasp-dsomm-5-1-0.md)) that this record closes, identified by dimension, sub-dimension, level and the start of the activity id:

- Agentic AI / Verification / level 2, `df2db3f4`: Nothing requires the check of existence, publisher and maintenance at adoption.
- Build and Deployment / Deployment / level 2, `0de465a6`: Criteria for the evaluation are not written; adoption records carry licence and version only.

Done when the criteria are a requirement with a verification and the adoption record template has the line.

## Log

- 2026-12-04T09:53Z opened by author / architecture-profile-dsomm (sonnet) from cocreiamo: gap of the profile of OWASP DSOMM 5.1.0
