---
id: "2026-11-28-heavy-suite-in-one-job"
date: "2026-11-28"
observed_by: copilot
observed: "A public repository ran its heavy suite as one job, so 4 of the plan's 60 concurrent jobs were in use; cost reasoning from paid minutes had been applied to a public repository where standard runners cost nothing."
evidence:
  - "The product session of 2026-11-28; the plan's limit of concurrent jobs is in GitHub's reference 'Actions limits' (Free 20, Pro 40, Team 60, Enterprise 500), and the organization is on the Team plan."
proposed_home: "skill: running-tests"
status: "promoted to skills/running-tests/SKILL.md at #64"
effectiveness_review: "By 2027-01-31: heavy suites run as one job in a public repository, 0 since the rule"
---
