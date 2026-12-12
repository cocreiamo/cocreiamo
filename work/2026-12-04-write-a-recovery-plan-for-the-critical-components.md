---
id: "2026-12-04-write-a-recovery-plan-for-the-critical-components"
scope: architecture
title: "DSOMM gap: a recovery plan for the critical components"
type: work-item
state: open
owner: founder
author: author / architecture-profile-dsomm (sonnet) from cocreiamo
priority: low
created: "2026-12-04"
satisfies: [conformanceByProfile]
links:
  - "architecture/compliance/README.md"
  - "work/2026-12-04-compliance-profile-owasp-dsomm-5-1-0.md"
  - "infrastructure/requirements/procedures-written.sysml"
  - "infrastructure/requirements/earlier-state-restorable.sysml"
value: 5
time-criticality: 2
risk-reduction: 8
size: 3
---

# DSOMM gap: a recovery plan for the critical components

## Description

State which components are critical (the pipeline, the state store and its keys, the build cache, the sites and the status page), their recovery time and recovery point, who acts and the failover steps, building on the procedures that exist: restoring a state, the rollback of a site and the restoring of the previous digest.

Activities of the profile ([`2026-12-04-compliance-profile-owasp-dsomm-5-1-0`](2026-12-04-compliance-profile-owasp-dsomm-5-1-0.md)) that this record closes, identified by dimension, sub-dimension, level and the start of the activity id:

- Culture and Organization / Process / level 1, `c72da779`: No plan states which components are critical or their recovery objectives.

Done when one page names the components with their objectives and the steps, and a restore has been tried once and recorded.

## Log

- 2026-12-04T09:53Z opened by author / architecture-profile-dsomm (sonnet) from cocreiamo: gap of the profile of OWASP DSOMM 5.1.0
- 2026-12-09T11:00Z audit / platform-folders (sonnet) from cocreiamo: audit of the platform folders (major): Finding: the state, every key and every encrypted secret depend on one Google Cloud project, and the decision recorded in `configured-by-hand.yaml` not to copy the state covers the state but not the keys. The plan must say what is lost for good if the project is suspended or deleted and what the founder keeps outside it. Work started in `a-lost-google-project-has-no-recovery-path-in-the-open` and `state-restore-has-never-been-drilled`.
