---
type: work-item
state: open
owner: platform
assignee:
author: platform / close-out (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [publicTextNamesNoPerson]
outcome: change
links: []
touches: []
---

# Check that public text names no person

## Description

No check reads the files for the name or the e-mail address of a person. Add one that fails an e-mail address and a personal login written as a mention in any tracked file, except the legal name of the copyright holder in the licence texts and the commit identity, and list how the code owners file may name the role in place of a login. The real names of subtenants are the work item check-that-public-text-names-no-real-subtenant.

Acceptance: an e-mail address or a personal mention in a tracked file fails `mise run check`, the licence texts are exempt, and a test shows the check failing on one.

Requirement: `requirements/public-text-names-no-person.sysml`, written on 2026-12-03 from the decision it names; verified by the review of each pull request until this check exists.

## Log

- 2026-12-03T00:00Z opened by platform / close-out (sonnet)
