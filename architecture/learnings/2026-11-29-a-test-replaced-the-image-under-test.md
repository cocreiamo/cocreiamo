---
id: "2026-11-29-a-test-replaced-the-image-under-test"
date: "2026-11-29"
observed_by: copilot
observed: "A test rebuilt the image under test in the middle of the suite through a command's declared dependency, and rewrote the record of what was being tested; the suite stayed green. Class: the thing under test replaced during the test. Rule proposed: the record of what is under test is written once and checked unchanged at the end."
evidence:
  - "A system test that took 387 s in a shard of the product's hosted run 46237001658 (pull request 69 of the product repository), found by the judge's second pass on 2026-11-29."
proposed_home: "skill: running-tests, a rule that the record of what is under test is written once and verified unchanged at the end of the suite"
status: "promoted to skills/running-tests/SKILL.md at #64"
effectiveness_review: "By 2027-01-31: suites that changed their subject mid-run, 0 since the rule"
---
