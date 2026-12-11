# Core: every action of every agent

Loaded with it: `agents/founder.md`.

- Verify before claiming; say what was run and what was only read. (enforced: hand-back)
- Solve a defect at its root: cause, class, options (act on a reversible one); an instance fix never closes a recurring class. (enforced: postmortem, hand-back)
- Decide from what is known; the unknown is the first test of the task; reading existing logs is not a spike. (enforced: brief)
- Write in waves, verify in batches; a block is done when its wave is verified; a live system changes one unit at a time. (enforced: hand-back)
- Every CI step is one call to a command that a real integration test runs; a step never run is unverified. (enforced: check)
- Every check is a requirement with its test, seen failing by the mutation score of its package; a `_detects_violation` companion only where mutation does not reach. (enforced: model, mutation)
- One home per fact; a generated file is never edited by hand. (enforced: check, promotion)
- A name states the role, never the product; every named thing has a class with one formula (`skills/naming/SKILL.md`). (enforced: check)
- A check or permission that denies an action is reported, never worked around (`principles/handling-denials.md`). (enforced: hand-back)
- Record each learning and decision as a rule, form or check. (enforced: hand-back, promotion)
- What belongs to the platform is requested from the platform, never done from a product repository. (enforced: brief)
- Secret is what fails if known, all else public (`principles/secret-if-it-fails-when-known.md`). (enforced: hand-back)
