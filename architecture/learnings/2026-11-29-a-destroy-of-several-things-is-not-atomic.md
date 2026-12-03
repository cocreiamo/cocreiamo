---
id: "2026-11-29-a-destroy-of-several-things-is-not-atomic"
date: "2026-11-29"
observed_by: platform
observed: "An apply destroyed four of five resources and failed on the fifth because the hosting provider refused the deletion for a reason outside the plan, so the code and the live state disagreed; reported to the coordinator by the platform session on 2026-11-29."
evidence:
  - "cocreiamo/infrastructure pull requests 60 and 61."
proposed_home: "charter: the platform charter pointer and the pipeline runbook; proposed rule: done for a live change is applied, read back and drift clean, and when an apply fails half-way the code is brought back to what now exists before anything else is merged"
status: captured
---
