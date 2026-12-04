---
id: "2026-12-04-the-parallelism-audit-fixes-are-approved"
date: "2026-12-04"
decided: "The fixes of the parallelism audit are approved: the tests of shared/ that cannot run under Bazel run with a fixed number of workers (4, the declared capacity of the hosted runner), the hook tests are one row per case, a model fixture is exported once per content, and two requirements state the rules: tests declare their independence, and workers follow the declared capacity."
words: "fixa tutto; va bene tutto"
supersedes: none
alternatives:
  - "Raise the timeout of the job: refused, budgets are not raised to pass."
applied_in:
  - "shared/tests/test_hooks.py"
  - "shared/requirements/tests-declare-their-independence.sysml"
  - "shared/requirements/workers-follow-the-declared-capacity.sysml"
recorded_by: copilot
---

The founder answered the audit of what runs in sequence with «fixa tutto» and «va bene tutto» (2026-12-04). The branch of the pull request that adds pytest-xdist carries the fixes and the two requirements.
