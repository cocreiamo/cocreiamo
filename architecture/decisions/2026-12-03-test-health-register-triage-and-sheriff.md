---
id: "2026-12-03-test-health-register-triage-and-sheriff"
date: "2026-12-03"
decided: "Test health is a shared mechanism of the organization: a register of flaky tests whose entries name the test, the evidence, an owner work item and an expiry (an expired entry fails the check), a skill for triaging a failed run into real regression, flaky, infrastructure or external, and a test sheriff that reads failures, triages them and flags flaky tests, as a duty of the platform team in the author role, not a new team and not a new role; the workflow that runs it and a test-status page generated from the records are work items, and no autonomous workflow is enabled now."
words: "«ok tutto» (2026-12-03, evening), approving the test-health proposal: the register and the triage skill, the sheriff built on the failure summary of anima, and the test-status page as a work item"
supersedes: none
alternatives:
  - "A fourth team, the sheriff: rejected, the teams are three (decision 12 and the agent model), and the sheriff improves how the other teams work, which is the enabling activity of the platform."
  - "A third role, the sheriff: rejected, the roles are author and reviewer only; the sheriff acts as an author on a work item and writes no verdict."
  - "Let a runner retry a flaky test until it passes: rejected, a rerun is not a fix (skills/running-tests, rule 14); the register keeps the cause owned and the entry ends."
  - "A register with no expiry: rejected, a quarantine that cannot lapse is a test that is never fixed; the limit is 30 days, a value chosen for now and open to correction by the first entries."
applied_in:
  - "cocreiamo/.github: skills/triaging-a-failed-run/SKILL.md, agents/platform.md (Test sheriff), mise run flaky:check, requirements/flaky-tests-are-registered-with-owner-evidence-and-expiry.sysml"
  - "cocreiamo/.github: work/2026-12-03-run-the-test-sheriff-on-failed-runs.md and work/2026-12-03-generate-a-test-status-page-from-the-records.md"
recorded_by: copilot
---

The sheriff builds on the "Failure summary" workflow of `anima` (an advisory comment written from the end of the logs of a failed run, which is no check and no verdict); that workflow is not changed. The summary stays untrusted text and a hint to find the failed step, never the evidence of a triage.
