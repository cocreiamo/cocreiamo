---
id: "2026-12-09-checks-whose-tests-have-no-case-that-fails"
scope: .
title: "Fifteen verification tests of shared/ have no companion that feeds them a violation"
type: work-item
state: done
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links: []
touches:
  - "shared/tests/test_root_tasks.py"
  - "shared/tests/test_dispatcher.py"
  - "shared/tests/test_workflow_shell.py"
  - "shared/tests/test_promote.py"
  - "shared/tests/test_secrets.py"
  - "shared/tests/test_test_coverage.py"
---

# Fifteen verification tests of shared/ have no companion that feeds them a violation

## Description

Found by comparing the names of the 366 verifications with the names of the tests: 60 tests that verify a requirement have no `_detects_violation` companion; most are themselves cases of failure (parametrised variants such as `..._failed_migration_stops_the_deploy`), but these base tests have neither a companion nor any variant: `test_every_component_has_a_manifest_entry_and_a_build_target`, `test_every_component_has_the_deploy_workflow_the_deploy_task_starts_named_by_the_folder`, `test_a_release_pull_request_is_made_from_the_green_ref_of_the_component`, `test_setup_runs_its_steps_in_order`, `test_update_regenerates_the_files_after_the_locks`, `test_every_test_file_is_run_by_a_target_or_by_the_test_task`, `test_a_secret_finding_never_prints_its_value_scan`, `test_the_secrets_reach_the_worker_through_a_private_file`, `test_the_publish_step_logs_in_by_stdin`, `test_the_summary_flag_is_true_only_for_a_non_empty_file`, `test_a_changed_handover_is_reported_by_the_last_commit`, `test_the_run_task_serves_only_a_workspace_of_the_monorepo`, `test_the_vulnerability_scan_fails_on_a_finding`, `test_two_dispatchers_never_run_together`, `test_every_installed_hook_names_a_task_that_exists_four_hooks`. The requirement `everyCheckSeenToFail` (R4) passes because its own test (`test_R4_...`) reads a set it builds, not these files.

Severity: major (rule 15 of `running-tests`: a check is seen to fail before it is trusted).

Acceptance: each of the fifteen has a companion that runs the same check on a deliberately wrong input and asserts the report; R4's check is strengthened to read the real tests of `shared/tests/` and to fail on a verification test with neither a companion nor a name that ends in a failure case, so the count cannot grow; the count of exempted names (variants) is a shrink-only list at zero.

Verified by: the strengthened R4 red on a test added without companion, green on `main` after.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity major
- 2026-12-09T00:00Z stabilisation agent: companions added for fourteen of the fifteen (the fifteenth, the deploy workflow named by the folder, is a variant of a base that already has one), each feeding the check a mutated artefact and asserting the fault; R4 is not yet strengthened (45 verification tests, bases and variants, still have no companion: its shrink-only list is the open part, so the item stays open)
- 2026-12-09T00:00Z stabilisation agent: R4 now reads every test of shared/tests (not only test_R*): a test with no companion must be a case of one that has it or be in the shrink-only EXCEPTIONS list of test_model.py, now 8 names (from 45) in two families whose every case is itself a refusal; companions added for clean, tidy, pre-commit, link check, migrations, cache key, ADR check, dispatcher switch, events, tree files; a defect of the cache-key helper (an output file never emptied between calls, hiding an empty key) fixed. Acceptance: met except the list is 8, not 0
- 2026-12-09T00:00Z stabilisation agent: the two dispatcher families each got a companion per test; the exception list of R4 is empty. Acceptance met; closed
