---
id: "2026-11-29-an-exclusion-was-tried-only-on-its-own-examples"
date: "2026-11-29"
observed_by: copilot
observed: "An exclusion of label calls from the one-way-door patterns was written and tested against the literal examples of its own companions and never tried on the command it was for; the product's script writes the endpoint with shell variables, so the exclusion never matched it and the product's check stayed red after its pin moved."
evidence:
  - "The shared pull request that added the exclusion, and the product's check run after its pin moved, 2026-11-29."
proposed_home: "skill: writing-fitness-functions, rule 17"
status: "promoted to skills/writing-fitness-functions/SKILL.md at 7b16b8a"
---
