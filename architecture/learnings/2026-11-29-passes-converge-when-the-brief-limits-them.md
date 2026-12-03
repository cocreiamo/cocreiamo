---
id: "2026-11-29-passes-converge-when-the-brief-limits-them"
date: "2026-11-29"
observed_by: copilot
observed: "Five passes on a standard and four on a small security fix converged, with blocking findings per pass of 6, 5, 2, 1 and 0 on the standard, once the later passes stopped re-opening matters an earlier pass had settled. The first wording of the rule, a brief that says 'judge only the change; block only on what makes an agent act wrongly', was a wrong generalisation from judging a standard: it would let a later pass of code pass a defect that loses data, and it read as permission to stay silent about a serious defect outside the change. The judge of the very pull request that recorded it corrected it: a later pass blocks within the change on what a first pass blocks on, and always reports a serious defect it sees anywhere."
evidence:
  - "Judgements of the standard's pull request and of a security fix on 2026-11-29; the counts are the coordinator's, from the review threads."
  - "The first judgement of pull request 17 of the shared repository, 2026-11-29, finding that the first wording was wrong for code."
proposed_home: "skill: judging-later-passes"
status: "promoted to skills/judging-later-passes/SKILL.md at #17"
---
