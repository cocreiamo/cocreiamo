---
id: "2026-12-10-a-name-states-the-role-and-only-its-shape-is-checked"
date: "2026-12-10"
observed_by: copilot
observed: "Writing a mock application, the founder found a function named speakItalian: the name stated a value, not a role, and it was wrong because the design was wrong (a fixed language, global state, texts outside the translation system). Seven lessons followed: a name states the role, not the value; generic code knows neither the domain nor the brand, and the domain lives in contexts/; standard vocabulary first; the shape of a name tells its kind; meaning cannot be checked by a deterministic rule; a strange name is a symptom of the design; English in code, the user's language in texts."
evidence:
  - "The founder's lessons to the session of 2026-12-10, passed on by the coordinator."
  - "Oxlint 1.97.0 lists no naming-convention rule, only id-match, one regular expression for every identifier (`oxlint --rules`, 2026-12-10)."
proposed_home: "skill: naming; check: the naming register"
status: "promoted to shared/skills/naming/SKILL.md at #157"
---

# A name states the role, and only its shape is checked

In one line: name the role with the standard vocabulary, keep the domain in its fence, let the machine check the shape and people check the meaning. The fifth lesson is the founder's decision `2026-12-10-meaning-is-reviewed-shape-is-checked`.

The status names the skill as its home; the same pull request also carries it into `shared/skills/naming-tasks/SKILL.md` and `shared/standards/naming.toml`.
