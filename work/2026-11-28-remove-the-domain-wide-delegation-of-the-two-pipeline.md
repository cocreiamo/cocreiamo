---
id: "2026-11-28-remove-the-domain-wide-delegation-of-the-two-pipeline"
scope: infrastructure
title: "Remove the domain-wide delegation of the two pipeline identities"
type: work-item
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-28"
closed: "2026-11-28"
origin: GitHub issue cocreiamo/infrastructure#32
labels: []
satisfies: [pipelineLeastPrivilege]
---

# Remove the domain-wide delegation of the two pipeline identities

## Issue body (2026-11-28, founder)

ADR-0012 leaves the directory of users and groups configured by hand, so the delegation given on 2026-11-28 to the two identities of the pipeline has no use.

- Remove the OAuth client IDs of the pipeline identities in the Admin console (security, API controls, domain-wide delegation).
- Remove from the bootstrap the grant that lets each identity sign for itself, after checking that the sign-in of the pipeline does not need it, and apply the bootstrap by hand.
- Remove the entry from `configured-by-hand.yaml`.

The older OAuth client IDs of the previous repository go when its project is closed.

## Comments

### 2026-11-28, founder

Done on 2026-11-28: the grant that let each identity sign for itself is removed from the bootstrap and applied (#49); the pipeline signs in as before. Still to do, by the owner because the Admin console asks for the password again: remove those OAuth client IDs under security, API controls, domain-wide delegation, then remove the entry from `configured-by-hand.yaml`.

Closed on 2026-11-28 (done).
