---
id: "2026-12-03-the-four-levels-anima-is-the-instance-an-app-is-a-database"
date: "2026-12-03"
decided: "The four levels are platform, Organization, App and sub-tenant. Anima is the PostgreSQL instance, one per Organization; an App is one database inside that instance; a sub-tenant is a logical record only."
words: "anima === 1 istanza, app = 1 db dentro anima (istanza)"
supersedes: none
applied_in:
  - "strategy/business-model.md"
recorded_by: copilot
---

The words corrected a reading in which Anima and the App were one thing. The correction fixes the level of each: Anima is at the Organization level; the App is below it.

The sub-tenant as a logical record (no database, no process of its own) is the vision text's statement, section 1 level 3; the founder's correction concerns the two levels above it.
