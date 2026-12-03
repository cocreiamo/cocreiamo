---
id: "2026-11-29-a-fix-left-its-requirement-saying-the-old-thing"
date: "2026-11-29"
observed_by: reviewer
observed: "A defect found in the code of a command was fixed in the code while the requirement that states the property was left describing the defective behaviour, so a later change back to it would have satisfied the model and its rewritten tests. Class: a fix made in code while the requirement that states the property is left saying the old thing. Rule proposed: a change to what a check does changes its requirement in the same change."
evidence:
  - "Second judgement of pull request 13 of the shared repository on 2026-11-29: the requirements of the verdict and review commands still described the head read at call time."
proposed_home: "skill: writing-fitness-functions, a rule that a change to a check changes the requirement that states it in the same change"
status: "promoted to skills/writing-fitness-functions/SKILL.md at #64"
effectiveness_review: "By 2027-01-31: checks whose requirement disagrees with them, 0 since the rule"
---
