---
id: "2026-12-04-require-and-check-multi-factor-sign-in"
scope: architecture
title: "DSOMM gap: require and check sign-in with more than one factor"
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
  - "infrastructure/configured-by-hand.yaml"
  - "work/2026-12-04-inventories-and-a-decommissioning-process.md"
value: 5
time-criticality: 3
risk-reduction: 13
size: 3
---

# DSOMM gap: require and check sign-in with more than one factor

## Description

Two-factor sign-in is required in the GitHub organization and recorded in the register of what is set by hand, but no requirement states it for every platform account (hosting, key service, registrars) and no check reads it. Write the requirement, check what a provider lets us read, and decide with the founder which single identity provider the human sign-ins federate through and whether a separate account for security work exists.

Activities of the profile ([`2026-12-04-compliance-profile-owasp-dsomm-5-1-0`](2026-12-04-compliance-profile-owasp-dsomm-5-1-0.md)) that this record closes, identified by dimension, sub-dimension, level and the start of the activity id:

- Implementation / Identity and Access Management / level 1, `8098e416`: The setting is declared but no requirement states it for every platform and no check reads it.
- Implementation / Identity and Access Management / level 2, `6ffb2c07`: The founder decides which provider is the one and lists the local accounts.
- Implementation / Identity and Access Management / level 2, `598e9f13`: Same as the privileged accounts: declared by hand, not stated or checked per platform.
- Implementation / Infrastructure Hardening / level 2, `746025a6`: No account is declared for security work.

Done when the requirement exists, the check reads the setting where the provider offers it, and the founder has decided the provider and the security account.

## Log

- 2026-12-04T09:53Z opened by author / architecture-profile-dsomm (sonnet) from cocreiamo: gap of the profile of OWASP DSOMM 5.1.0
