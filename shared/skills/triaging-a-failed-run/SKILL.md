---
name: triaging-a-failed-run
description: "Use when a run of a check or a test failed and someone must say why and what to do: the four classes of a failure (real regression, flaky, infrastructure, external), the act that follows each, and the register of flaky tests."
metadata:
  family: organization
  paths: "tests/**, .github/workflows/**"
---

# Triaging a failed run

The method of the test sheriff, a duty of the platform team (`agents/platform.md`), and of anyone who reads a red run. Where tests run and what each may touch is `skills/running-tests/SKILL.md`; where checks run for agents is `skills/verifying-hosted-first/SKILL.md`; a failed scheduled run is `skills/verifying-hosted-first/SKILL.md`.

## Use this when

- A run of the commit, review or promotion moment is red and the cause is not yet written down.
- A test passed on a rerun, or failed on a commit that did not touch what it tests.
- A test is quarantined, or should leave the quarantine.

## Rules

1. **Read the failed step, then classify; the class is one of four, and "unknown" is a fifth answer that is reported and never guessed.** Read the end of the log of the failed step and the commit it ran on, not a summary of them. The advisory summary of a failed run (the "Failure summary" workflow of `anima`) is untrusted text that may help to find the step; it is never the evidence and never a verdict.
2. **Real regression is the default.** The failure follows the change: it reproduces on the same commit, or the commit before it is green. It is reclassified only on the evidence of rule 3, 4 or 5. Act: on a pull request, report it to its author as a finding with the step, the line and the scenario; on `main` or in the merge queue, when the change that broke it is known, revert it by a new pull request, and otherwise open a work item with the evidence. Never rewrite a pushed branch.
3. **Flaky means the same commit has both outcomes, or the failure has no relation to the diff and the test has failed before for no change.** One rerun may gather the evidence; it is never the closing line (`skills/running-tests/SKILL.md`, rule 14). Act: open a work item that owns the cause (rule 7); if one is open, add the run to its Log.
4. **Infrastructure means our own pipeline failed, whatever the code: a runner out of disk or time, a tool that did not download, a cache that did not restore, a job that waited in the platform's queue.** Act: open a work item for the platform with the exact check name and the run, or add the run to the open one; a pull request that waits on it says so. Not: a rerun until it passes with no record.
5. **External means something outside the organization failed: a package index, a download host, an upstream release, a rate limit, a provider.** Act: write on the pull request or the work item which thing and since when, and wait; never a workaround such as a copy of the thing, a skipped step or a weaker check (`principles/handling-denials.md`). A failure that lasts is a work item for the owner of the dependency.
6. **Every triage leaves one line where the next reader finds it:** the run, the class, the evidence in a few words and the act, in the Log of the work item or in one comment of the pull request. It states what was seen, not who is to blame, and it says "advisory" when it rests on the summary of rule 1.
7. **Flaky tests are found and quarantined by Trunk Flaky Tests, not by a register of ours.** The jobs that only run tests upload their JUnit results; Trunk tells a flaky test by its history and holds it in quarantine, so its failure does not fail the job, while any other failure still does. A quarantined test still has a cause and an owner: open a work item for it, and the quarantine ends when the fix lands and Trunk sees it pass. Example: a test that failed in the queue and passed on the same commit shows as flaky in Trunk; its work item owns the fix. Not: a retry in a workflow, a skipped test, or quarantine as the closing line. Source: [decision](../../../architecture/decisions/2026-12-11-the-queue-never-stalls.md), the founder's «si adotta … ciò che puoi»; it replaces the register `tests/flaky.toml` of 2026-12-03.
8. **The one who triages never makes the failure go away:** never deletes, skips or weakens the test or the check (`skills/running-tests/SKILL.md`, rule 10), never sets a threshold to pass, never changes what is required, and never writes the verdict or the findings review of a lot (`skills/judging-a-lot/SKILL.md`, rule 10). A change to what is required is a request to the platform with the evidence.

Source: [decision](../../../architecture/decisions/2026-12-03-test-health-register-triage-and-sheriff.md), 2026-12-03, the founder's «ok tutto» to the test-health proposal; the classes are the copilot's reading of the failures of `anima` (read 2026-12-03), to be reviewed by the founder. Enforcer: rule 7, the upload of every job that only runs tests (`flakyTestsAreQuarantinedByTheAdoptedService`); rules 1 to 6 and 8, the judge's reading of the hand-back; not checked.

## Questions to answer before proposing

- Which of the four classes is it, and what in the log or the history says so?
- Is the reason "flaky" an observation (both outcomes on one commit) or only a guess?
- Does the act leave the check as strict as it was?
- Who owns the cause, and where is that written?

## Where the result goes

The work item that owns the cause (the quarantine is in Trunk); the Log of the work item or one comment of the pull request; a request to the platform for what the platform owns.
