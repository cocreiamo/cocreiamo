// The requirements model and the traceability to its tests. R1 to R6. Each check is a function of its
// inputs; its companion test (`<name>_detects_violation`) feeds it a deliberately wrong input.
import { commandRunner } from "../../../core/src/process.ts";
import { mkdtempSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, relative } from "node:path";

import { beforeAll, expect } from "vitest";

import { miseTasks, parseTomlText } from "../../../core/src/index.ts";
import { testTitles, titlesOf } from "../../../core/src/test-titles.ts";
import {
    enumerationValues,
    fitnessFunctions,
    requirementDocs,
    verificationMethods,
    verifications,
} from "../../../core/src/sysml.ts";
import { checkModel } from "../../src/lib/sysml-check.ts";
import { pair } from "../helpers/pair.ts";
import { MONOREPO, ROOT, model, modelBuild } from "../helpers/model.ts";

// The first build of the model waits on Bazel, which the files that need it share: its own limit, not a test's.
beforeAll(() => void model(), 900_000);

const NEGATIVE_SUFFIX = "_detects_violation";
const set = <T>(...items: T[]): Set<T> => new Set(items);
const sorted = <T>(items: Iterable<T>): T[] => [...items].toSorted();

/** The names of every test of the tree of shared/, companions included. */
function namesOfAllTests(): Set<string> {
    return new Set([...testTitles(ROOT)].filter((n) => n.startsWith("test_")));
}

// ---- R1: the model is valid -----------------------------------------------

pair(
    "test_R1_model_valid",
    () => {
        const built = modelBuild();
        if (built !== null) expect(built.status).toBe(0);
        expect(model().size).toBeGreaterThan(0);
    },
    () => {
        // A part typed by a definition that does not exist, checked with the tool of the Bazel test.
        commandRunner.run(
            "bazelisk",
            [
                "build",
                "--noshow_progress",
                "//shared/tools:sysml_check_tool",
                "@sysml_pilot//:shell",
            ],
            { cwd: MONOREPO, stdio: "ignore" },
        );
        const base = commandRunner
            .run("bazelisk", ["info", "output_base"], {
                cwd: MONOREPO,
            })
            .stdout.trim();
        const pilot = "external/+http_archive+sysml_pilot";
        const broken = join(
            mkdtempSync(join(tmpdir(), "model-")),
            "broken.sysml",
        );
        writeFileSync(broken, "package Broken { part p : Missing; }\n");
        const status = checkModel(
            join(MONOREPO, "bazel-bin", pilot, "shell"),
            `${base}/${pilot}/library.tar`,
            [broken],
        );
        expect(status).not.toBe(0);
    },
);

// ---- R2: every requirement is verified, every verification is tested ---------

/** Faults between the requirements, the verifications of the model ({name: requirements it verifies}), the names of the written tests and the names listed as pending: a pending name must be a verification and must have no test yet. A verification in `manual` is by inspection, analysis or demonstration: it has a record and no test. */
export function traceabilityFaults(
    requirements: ReadonlySet<string>,
    found: ReadonlyMap<string, ReadonlySet<string>>,
    tests: ReadonlySet<string>,
    pending: ReadonlySet<string> = new Set(),
    manual: readonly string[] = [],
): string[] {
    const faults: string[] = [];
    const unknown = sorted([...pending].filter((n) => !found.has(n)));
    if (unknown.length > 0)
        faults.push(
            `pending names that are no verification: ${unknown.join(", ")}`,
        );
    const written = sorted([...pending].filter((n) => tests.has(n)));
    if (written.length > 0)
        faults.push(
            `pending names that have a test, remove them: ${written.join(", ")}`,
        );
    if (requirements.size === 0)
        faults.push("no requirement found in the model");
    const verified = new Set(
        [...found.values()].flatMap((names) => [...names]),
    );
    const unverified = sorted(
        [...requirements].filter((r) => !verified.has(r)),
    );
    if (unverified.length > 0)
        faults.push(
            `requirements without a verification: ${unverified.join(", ")}`,
        );
    const missing = sorted(
        [...found.keys()].filter(
            (n) => !tests.has(n) && !pending.has(n) && !manual.includes(n),
        ),
    );
    if (missing.length > 0)
        faults.push(`verifications with no test: ${missing.join(", ")}`);
    return faults;
}

pair(
    "test_R2_every_requirement_verified",
    () => {
        const tests = new Set(
            [...namesOfAllTests()].filter((n) => !n.endsWith(NEGATIVE_SUFFIX)),
        );
        const pending = new Set(
            (
                parseTomlText(
                    "pending.toml",
                    readFileSync(join(ROOT, "tests", "pending.toml"), "utf8"),
                ) as { pending: string[] }
            ).pending,
        );
        const methods = verificationMethods(model());
        expect(
            traceabilityFaults(
                new Set(requirementDocs(model()).keys()),
                verifications(model()),
                tests,
                pending,
                [...methods].filter(([, m]) => m !== "test").map(([n]) => n),
            ),
        ).toEqual([]);
    },
    () => {
        const found = new Map([["test_R1_x", set("R1")]]);
        expect(traceabilityFaults(set("R1"), found, set("test_R1_x"))).toEqual(
            [],
        );
        expect(
            traceabilityFaults(set("R1", "R2"), found, set("test_R1_x")),
        ).not.toEqual([]);
        expect(traceabilityFaults(set("R1"), found, new Set())).not.toEqual([]);
        expect(traceabilityFaults(new Set(), new Map(), new Set())).not.toEqual(
            [],
        );
        expect(
            traceabilityFaults(set("R1"), found, new Set(), set("test_R1_x")),
        ).toEqual([]);
        expect(
            traceabilityFaults(
                set("R1"),
                found,
                set("test_R1_x"),
                set("test_R1_x"),
            ),
        ).not.toEqual([]);
        expect(
            traceabilityFaults(
                set("R1"),
                found,
                set("test_R1_x"),
                set("test_gone"),
            ),
        ).not.toEqual([]);
        const byHand = new Map([["inspection_R1_y", set("R1")]]);
        expect(
            traceabilityFaults(set("R1"), byHand, new Set(), new Set(), [
                "inspection_R1_y",
            ]),
        ).toEqual([]);
        expect(traceabilityFaults(set("R1"), byHand, new Set())).not.toEqual(
            [],
        );
    },
);

// ---- R3: every test verifies a requirement --------------------------------------

/** The tests that are neither a verification of the model nor the negative case of one. */
export function untiedTests(
    testNames: Iterable<string>,
    verificationNames: ReadonlySet<string>,
): string[] {
    /** A name is tied when it is a verification, or a case that extends the name of one. */
    const tiedTo = (n: string): boolean =>
        verificationNames.has(n) ||
        [...verificationNames].some((v) => n.startsWith(`${v}_`));
    return sorted(
        [...testNames].filter(
            (n) =>
                !tiedTo(
                    n.endsWith(NEGATIVE_SUFFIX)
                        ? n.slice(0, -NEGATIVE_SUFFIX.length)
                        : n,
                ),
        ),
    );
}

pair(
    "test_R3_every_test_verifies_a_requirement",
    () => {
        const names = namesOfAllTests();
        expect(names.size, "no test found").toBeGreaterThan(0);
        expect(
            untiedTests(names, new Set(verifications(model()).keys())),
        ).toEqual([]);
    },
    () => {
        const known = set("test_R1_x");
        expect(
            untiedTests(set("test_R1_x", `test_R1_x${NEGATIVE_SUFFIX}`), known),
        ).toEqual([]);
        expect(untiedTests(set("test_helper"), known)).toEqual(["test_helper"]);
        expect(
            untiedTests(set(`test_R2_y${NEGATIVE_SUFFIX}`), known),
        ).not.toEqual([]);
    },
);

// ---- R4: every check seen to fail -------------------------------------------------

// A check is seen failing by the mutation score of its package (requirement mutationScoresFollowTheFloor):
// a hand-written companion stays only where mutation does not reach, listed here with the reason. The
// reasons were read from a run of Stryker that recorded every test that kills each mutant (2026-12-11).
const READS_THE_REPOSITORY =
    "reads the repository itself (the model, the generated files, the workflows), which a mutated source would change under it, so Stryker does not run it";
const UNIQUE = "kills mutants that no other test kills";
const OUTSIDE =
    "verifies code that Stryker does not mutate (a command of src/bin or the core, run from another package)";
const NOT_RUN =
    "Stryker reported no result for it: its code runs in a child process, which per-test coverage does not see";

const NOT_MEASURED =
    "written after the run of Stryker that read the others; kept until a run says whether another test kills its mutants";

/** The folders, relative to shared/, whose companions mutation does not reach. */
const KEPT_FOLDERS: Readonly<Record<string, string>> = {
    "core/tests/tree/": READS_THE_REPOSITORY,
    "tools/tests/tree/": READS_THE_REPOSITORY,
};

/** The companions kept outside those folders, each with its reason. The list only shrinks. */
const KEPT_COMPANIONS: Readonly<Record<string, string>> = {
    test_the_four_dora_measures_are_read_from_the_pipeline_runs_detects_violation:
        NOT_MEASURED,
    test_a_flow_target_missed_two_days_running_opens_one_work_item_detects_violation:
        NOT_MEASURED,
    test_flow_is_measured_daily_from_the_read_of_each_monorepo_detects_violation:
        NOT_MEASURED,
    test_the_founder_preflight_lists_every_step_only_the_founder_can_take_detects_violation:
        NOT_MEASURED,
    test_every_pull_request_is_queued_by_default_unless_held_detects_violation:
        NOT_MEASURED,
    test_workflow_shell_holds_no_expression_detects_violation: OUTSIDE,
    test_a_change_that_cannot_be_compared_touches_every_component_detects_violation:
        OUTSIDE,
    test_a_change_touches_only_the_folders_it_lies_in_detects_violation:
        OUTSIDE,
    test_the_comparison_is_made_once_for_components_and_tests_detects_violation:
        OUTSIDE,
    test_critical_path_of_the_commit_moment_within_budget_detects_violation:
        UNIQUE,
    test_closed_recurring_record_gets_its_next_occurrence_detects_violation:
        OUTSIDE,
    test_due_dates_become_work_items_detects_violation: UNIQUE,
    test_due_scan_is_idempotent_detects_violation: UNIQUE,
    test_due_scan_refuses_a_register_it_cannot_read_detects_violation: OUTSIDE,
    test_due_scan_reminds_again_at_seven_days_detects_violation: UNIQUE,
    test_work_due_and_every_are_valid_detects_violation: OUTSIDE,
    test_flaky_tests_are_registered_with_owner_evidence_and_expiry_detects_violation:
        UNIQUE,
    test_change_failure_rate_is_done_items_with_a_linked_problem_report_detects_violation:
        UNIQUE,
    test_change_lead_time_is_from_first_commit_to_done_detects_violation:
        UNIQUE,
    test_cost_per_work_item_is_read_from_end_of_task_numbers_detects_violation:
        UNIQUE,
    test_deployment_frequency_is_merges_to_the_main_line_per_week_detects_violation:
        UNIQUE,
    test_failed_deployment_recovery_time_is_problem_report_opened_to_done_detects_violation:
        OUTSIDE,
    test_metrics_are_generated_from_records_and_history_detects_violation:
        OUTSIDE,
    test_metrics_series_holds_one_line_per_week_per_measure_security_measures_detects_violation:
        UNIQUE,
    test_metrics_series_is_append_only_detects_violation: UNIQUE,
    test_rejected_verdicts_are_counted_from_the_log_detects_violation: UNIQUE,
    test_rework_rate_is_done_items_reopened_or_rejudged_detects_violation:
        UNIQUE,
    test_component_green_advances_only_on_its_own_pass_detects_violation:
        NOT_RUN,
    test_readiness_committed_checklists_are_well_formed_detects_violation:
        UNIQUE,
    test_readiness_counts_may_only_fall_detects_violation: UNIQUE,
    test_readiness_failed_scheduled_runs_are_read_detects_violation: UNIQUE,
    test_readiness_old_branches_are_counted_detects_violation: UNIQUE,
    test_readiness_one_work_record_is_updated_detects_violation: UNIQUE,
    test_readiness_scorecard_gaps_are_counted_detects_violation: UNIQUE,
    test_readiness_unanswered_checklist_item_is_a_gap_detects_violation: UNIQUE,
    test_readiness_unsatisfied_requirements_are_counted_detects_violation:
        UNIQUE,
    test_close_comment_posts_only_numbers_detects_violation: NOT_RUN,
    test_findings_posted_as_one_review_detects_violation: NOT_RUN,
    test_verdict_set_on_the_full_head_sha_detects_violation: NOT_RUN,
    test_the_files_a_check_reads_are_the_tracked_and_unignored_ones_detects_violation:
        OUTSIDE,
    test_an_integration_anomaly_names_its_interface_detects_violation: NOT_RUN,
    test_commit_carries_authored_by_trailer_detects_violation: NOT_RUN,
    test_work_claim_is_atomic_and_never_forces_detects_violation: NOT_RUN,
    test_work_index_equals_generator_output_detects_violation: NOT_RUN,
    test_work_records_well_formed_detects_violation: NOT_RUN,
    test_agent_jobs_never_check_out_pull_request_code_detects_violation: UNIQUE,
    test_agent_jobs_read_kill_switch_detects_violation: UNIQUE,
    test_every_action_is_on_the_organizations_allowed_list_detects_violation:
        UNIQUE,
    test_every_job_hardens_its_runner_first_detects_violation: UNIQUE,
    test_parsers_are_fuzzed_on_change_and_weekly_detects_violation: UNIQUE,
    test_required_checks_run_in_the_merge_queue_and_are_never_skipped_detects_violation:
        UNIQUE,
    test_workflows_run_on_standard_hosted_runners_detects_violation: UNIQUE,
    test_a_hand_made_configuration_is_rechecked_by_its_next_check_date_detects_violation:
        NOT_MEASURED,
    test_every_deadline_of_a_schema_is_read_by_an_adapter_of_the_due_scan_detects_violation:
        NOT_MEASURED,
    test_every_workflow_step_runs_bash_with_pipefail_detects_violation:
        NOT_MEASURED,
};

/** The companions of every test file under `root`, by the file's path relative to it. */
function companionsByFile(root: string): Map<string, string[]> {
    const found = new Map<string, string[]>();
    const walk = (directory: string): void => {
        for (const entry of readdirSync(directory, { withFileTypes: true })) {
            if (["node_modules", ".cache", ".git"].includes(entry.name))
                continue;
            const path = join(directory, entry.name);
            if (entry.isDirectory()) walk(path);
            else if (entry.name.endsWith(".test.ts")) {
                const companions = [
                    ...titlesOf(readFileSync(path, "utf8")),
                ].filter((t) => t.endsWith(NEGATIVE_SUFFIX));
                if (companions.length > 0)
                    found.set(relative(root, path), companions);
            }
        }
    };
    walk(root);
    return found;
}

/** Faults of the companions: one outside the kept folders that is not listed (mutation stands for it), a listed one that is gone, and an entry with no reason. */
export function unlistedCompanions(
    companions: ReadonlyMap<string, readonly string[]>,
    folders: Readonly<Record<string, string>>,
    kept: Readonly<Record<string, string>>,
): string[] {
    const faults: string[] = [];
    const seen = new Set<string>();
    for (const [file, names] of [...companions].toSorted(([a], [b]) =>
        a < b ? -1 : 1,
    )) {
        if (Object.keys(folders).some((folder) => file.startsWith(folder)))
            continue;
        for (const name of names.toSorted()) {
            seen.add(name);
            if (!(name in kept))
                faults.push(
                    `${name} in ${file}: mutation stands for it; remove the companion, or list it in KEPT_COMPANIONS with the reason mutation does not reach it`,
                );
        }
    }
    for (const [name, reason] of Object.entries(kept).toSorted(([a], [b]) =>
        a < b ? -1 : 1,
    )) {
        if (!seen.has(name))
            faults.push(`kept companion ${name} is gone: remove its entry`);
        else if (reason === "")
            faults.push(`kept companion ${name} has no reason`);
    }
    for (const [folder, reason] of Object.entries(folders))
        if (reason === "") faults.push(`kept folder ${folder} has no reason`);
    return faults;
}

pair(
    "test_R4_every_check_seen_to_fail",
    () => {
        expect(
            unlistedCompanions(
                companionsByFile(ROOT),
                KEPT_FOLDERS,
                KEPT_COMPANIONS,
            ),
        ).toEqual([]);
    },
    () => {
        const companion = "test_R9_x" + NEGATIVE_SUFFIX;
        const files = (file: string) => new Map([[file, [companion]]]);
        expect(
            unlistedCompanions(
                files("tools/tests/a.test.ts"),
                {},
                { [companion]: "why" },
            ),
        ).toEqual([]);
        expect(
            unlistedCompanions(
                files("tools/tests/tree/a.test.ts"),
                { "tools/tests/tree/": "why" },
                {},
            ),
        ).toEqual([]);
        expect(
            unlistedCompanions(files("tools/tests/a.test.ts"), {}, {}),
        ).not.toEqual([]);
        expect(
            unlistedCompanions(new Map(), {}, { [companion]: "why" }),
        ).not.toEqual([]);
        expect(
            unlistedCompanions(
                files("tools/tests/a.test.ts"),
                {},
                { [companion]: "" },
            ),
        ).not.toEqual([]);
        expect(unlistedCompanions(new Map(), { "x/": "" }, {})).not.toEqual([]);
    },
);

// ---- R5: fitness-function markers (the pilot reports no fault of them) ---------

/** The specification of the requirements model (requirements/requirements-model.md): when a fitness function runs. */
const TRIGGERS = set("commit", "review", "promotion", "runtime");

/** The pilot reports no marker without a trigger, so this does: a marker without a trigger or with one that is not a Trigger value, a marker on something that is not a requirement of the model, and a requirement that is not marked. */
export function markerFaults(
    markers: ReadonlyMap<string, string | null>,
    requirements: ReadonlySet<string>,
): string[] {
    const faults = sorted(markers.keys())
        .filter((r) => !TRIGGERS.has(markers.get(r) ?? ""))
        .map(
            (r) => `${r}: the marker has no valid trigger (${markers.get(r)})`,
        );
    faults.push(
        ...sorted(markers.keys())
            .filter((r) => !requirements.has(r))
            .map((r) => `${r}: marked but not a requirement`),
    );
    faults.push(
        ...sorted(requirements)
            .filter((r) => !markers.has(r))
            .map((r) => `${r}: not marked`),
    );
    return faults;
}

/** The model defines the four triggers of the specification, no other. */
export function triggerFaults(values: ReadonlySet<string> | null): string[] {
    if (values === null) return ["the model defines no enumeration Trigger"];
    const same =
        values.size === TRIGGERS.size &&
        [...values].every((v) => TRIGGERS.has(v));
    return same
        ? []
        : [
              `Trigger has ${sorted(values).join(", ")}, the specification has ${sorted(TRIGGERS).join(", ")}`,
          ];
}

pair(
    "test_R5_fitness_markers_complete",
    () => {
        const markers = fitnessFunctions(model());
        expect(markers.size, "no requirement is marked").toBeGreaterThan(0);
        expect(
            markerFaults(markers, new Set(requirementDocs(model()).keys())),
        ).toEqual([]);
        expect(triggerFaults(enumerationValues(model(), "Trigger"))).toEqual(
            [],
        );
    },
    () => {
        const marked = (value: string | null) => new Map([["R1", value]]);
        expect(markerFaults(marked("commit"), set("R1"))).toEqual([]);
        expect(markerFaults(marked(null), set("R1"))).not.toEqual([]);
        expect(markerFaults(marked("sometimes"), set("R1"))).not.toEqual([]);
        expect(
            markerFaults(new Map([["R9", "commit"]]), set("R1")),
        ).not.toEqual([]);
        expect(markerFaults(new Map(), set("R1"))).not.toEqual([]);
        expect(triggerFaults(new Set(TRIGGERS))).toEqual([]);
        expect(triggerFaults(set("commit"))).not.toEqual([]);
        expect(triggerFaults(new Set([...TRIGGERS, "weekly"]))).not.toEqual([]);
        expect(triggerFaults(null)).not.toEqual([]);
    },
);

// ---- R6: every command of the check task verifies a requirement ----------------------

/** What each command of the check task verifies, in this one place. */
const CHECKS: Record<string, readonly string[]> = {
    "mise run model:check": ["R1"],
    "mise run third_party:check": ["thirdPartyChangesTouchNoFolder"],
    "mise run work:check": [
        "workRecordsWellFormed",
        "workDueAndEveryAreValid",
        "anIntegrationAnomalyNamesItsInterface",
    ],
    "mise run work:index:check": ["workIndexEqualsGeneratorOutput"],
    "mise run requirements:check-trace": [
        "everyRequirementHasSource",
        "everyVerificationNamesRequirement",
        "everyWorkItemSatisfiesRequirement",
        "requirementsCarryTheirAttributes",
    ],
    "mise run requirements:language": ["requirementTextAvoidsVagueLanguage"],
    "mise run requirements:check-set": [
        "everyConcernIsFramedByARequirement",
        "everyRequirementFramesAConcern",
        "theListOfUnframedRequirementsOnlyShrinks",
        "anAssumptionIsAStatementAndNeverARequirement",
        "aVerificationThatIsNotATestHasARecord",
        "noTwoRequirementsStateTheSame",
        "noTwoRequirementsSetDifferentValuesOfOneThreshold",
        "aBaselinedRequirementMatchesItsDigest",
        "theBaselineChangesOnlyWithADecisionOfTheFounder",
    ],
    "mise run secrets:check": ["checkTaskScansHistoryForCommittedSecrets"],
    "mise run metrics:series-check": ["metricsSeriesIsAppendOnly"],
    "mise run naming:check": ["R28", "R29", "R30"],
    "mise run schemas:check": [
        "everyConfigurationFileThatIsNotCodeMatchesItsSchema",
    ],
    "mise run interfaces:check": [
        "everyBoundaryBetweenComponentsIsDeclaredAndHasAContractTest",
    ],
    "mise run generate:check": ["generatedFilesEqualTheGeneratorsOutput"],
    "mise run typed:check": ["typedCodeAndCueAreCheckedAtTheCommitMoment"],
    "mise run typed:test": [
        "aWorktreeOfAMergedOrClosedBranchIsRemoved",
        "aWorktreeIsRemovedOnlyWhenCleanAndOnTheRemote",
        "aLocalBranchLivesAtMostSevenDaysWithoutAPullRequest",
        "aPushedAgentWorktreeIsRemovedWhenItsPullRequestIsClosed",
        "theOutputBaseOfARemovedWorktreeIsRemoved",
        "worktreesAndCachesStayUnderTheDiskBudget",
        "aWorktreeChecksOutNoThirdPartyUnlessAsked",
        "buildsShareOneBoundedCacheInTheHomeDirectory",
        "R2",
        "R3",
        "R4",
        "R5",
        "R6",
        "R14",
        "lotsStatusListsFailingChecks",
        "openLotsDoNotChangeTheSameFile",
        "lotsReadyNotMergedWithinLimit",
        "findingsPostedAsOneReview",
        "verdictSetOnTheFullHeadSha",
        "closeCommentPostsOnlyNumbers",
        "checkWorkflowDownloadsToolsAgain",
        "everyJobThatInstallsAToolRestoresTheCacheOfItsDownloads",
        "aStackedPullRequestRunsOnlyTheChecksOfWhatItTouches",
        "ruleCitationsResolve",
        "aSkillIsATaskWithAProcedure",
        "hookRefusesRecursiveRemovalOfTemporaryRoot",
        "hookRefusesSleepLoops",
        "hookRefusesBarePython",
        "testsDeclareTheirIndependence",
        "workersFollowTheDeclaredCapacity",
        "hookRefusesPlatformPolling",
        "doorCommandIsRefusedWithoutSessionDecision",
        "aPushIsRefusedWhileAHeavyRunOfTheBranchIsInProgress",
        "anAgentSessionRunsOnlyTheTestsOfTheFilesItTouched",
        "thePreCommitHookRunsOnlyTheTestsRelatedToTheStagedFiles",
        "aHookBypassIsRefusedToAnAgentSession",
        "hooksFollowTheNeutralContract",
        "agentAdapterOnlyTranslates",
        "installedAdaptersMatchTheirSource",
        "skillsFollowTheOpenFormat",
        "agentsAndRolesAreMachineReadable",
        "generatorMapsSourcesToTheAgentTool",
        "generatedFilesEqualTheGeneratorsOutput",
        "workClaimIsAtomicAndNeverForces",
        "commitCarriesAuthoredByTrailer",
        "requirementViewIsGeneratedFromTheModel",
        "applicabilityKindsAreFour",
        "metricsAreGeneratedFromRecordsAndHistory",
        "metricsSeriesHoldsOneLinePerWeekPerMeasure",
        "deploymentFrequencyIsMergesToTheMainLinePerWeek",
        "changeLeadTimeIsFromFirstCommitToDone",
        "changeFailureRateIsDoneItemsWithALinkedProblemReport",
        "failedDeploymentRecoveryTimeIsProblemReportOpenedToDone",
        "reworkRateIsDoneItemsReopenedOrRejudged",
        "rejectedVerdictsAreCountedFromTheLog",
        "costPerWorkItemIsReadFromEndOfTaskNumbers",
        "theFourDoraMeasuresAreReadFromThePipelineRuns",
        "dueDatesBecomeWorkItems",
        "dueScanIsIdempotent",
        "deadlinesAreWatchedEveryDay",
        "aHandMadeConfigurationIsRecheckedByItsNextCheckDate",
        "everyDeadlineOfASchemaIsReadByAnAdapterOfTheDueScan",
        "closedRecurringRecordGetsItsNextOccurrence",
        "thirdPartyChangesTouchNoFolder",
        "dueScanWorkflowOpensOnePullRequestOnlyWhenRecordsAreWritten",
        "aChangeTouchesOnlyTheFoldersItLiesIn",
        "aChangeThatCannotBeComparedTouchesEveryComponent",
        "taskNamesUseAStandardVerb",
        "workflowsCancelOnlySupersededCheckRuns",
        "taskRunnerVersionIsTheSameEverywhere",
        "disabledWorkflowStartsOnlyByHand",
        "everyRunnerImageIsNamedByVersion",
        "everyUploadedArtifactIsKeptBriefly",
        "aWorkflowThatChecksAPullRequestHoldsNoSecret",
        "aWorkerIsDeployedOnlyAfterItsTests",
        "theJobThatPublishesASiteBuildsNothing",
        "flowIsMeasuredDailyFromTheReadOfEachMonorepo",
        "aFlowTargetMissedTwoDaysRunningOpensOneWorkItem",
        "theFounderPreflightListsEveryStepOnlyTheFounderCanTake",
        "theCacheOfDownloadedToolsIsSavedOnlyFromTheDefaultBranch",
        "everyPathThatGovernsThePlatformHasAFounderOwner",
        "everyInstallReadsItsLockFile",
        "everyToolIsAdoptedAtAPinnedVersion",
        "theBuildNeverChangesTheModuleLockFile",
        "languageRuntimesHaveOneVersionEverywhere",
        "everyTaskScriptCarriesADescription",
        "everyShellScriptIsLinted",
        "everyScriptStartsTheInterpreterIsolated",
        "aScriptOfABareRunnerUsesOnlyTheStandardLibrary",
        "theSecretScanUsesTheWholeDefaultRuleSet",
        "aSecretFindingNeverPrintsItsValue",
        "everyTextFileHasTheOneEncodingAndLineEnding",
        "criticalPathOfTheCommitMomentWithinBudget",
        "checkTasksNeedNoOrder",
        "aGeneratedFileIsNotEditedByTwoChanges",
        "aBazelCallStartsFromOneEnvironment",
        "R15",
        "R16",
        "R17",
        "R18",
        "R19",
        "R20",
        "R21",
        "R22",
        "R23",
        "R24",
        "R25",
        "R26",
        "R27",
        "R28",
        "R29",
        "R30",
        "R13",
    ],
    "mise run comments:check": ["commentsHoldNoDeadCodeOrUnownedTodo"],
    "mise run adr:check": ["R22"],
    "mise run compliance:check": [
        "complianceItemsAreComputedFromFacts",
        "complianceEvidenceCountsOnlyWhileItHolds",
        "aNegativeFactIsCheckedByItsDetectors",
        "anItemThatStartsToApplyHoldsTheChange",
        "weakeningAComplianceItemNeedsAFounderDecision",
        "anExceptionIsCountedApartAndNeverMet",
        "theAuditorOutputIsGeneratedFromTheAssessment",
        "theOrganizationNeverCountsAClientSitePart",
        "theComponentsOfComplianceArePublishedFromTheModel",
    ],
    "mise run lots:check": [
        "lotTemplatesCarryRequiredFields",
        "lotCloseCommentWellFormed",
        "findingsCarryTypeLocationAndScenario",
    ],
    "mise run licenses:check": ["R7"],
    "mise run obligations:check": [
        "everyThingDeclaresItsTraits",
        "everyProfileItemMapsToACatalogItem",
        "everyTrackedRegulationIsReviewedByItsDate",
        "aTraitWithoutObligationsIsReviewedByItsDate",
        "aDroppedTraitNeedsADecisionOfTheFounder",
    ],
    "mise run licenses:check-default": [
        "aRepositoryLicenceThatIsNotTheDefaultDeclaresItsDeparture",
    ],
    "mise run workflows:check": [
        "R8",
        "R9",
        "workflowsCheckedAsOne",
        "workflowsNeverRunOnPullRequestTarget",
        "workflowShellHoldsNoExpression",
        "workflowsDeclareMinimalPermissions",
        "everyJobHasTimeout",
        "everyWorkflowStepRunsBashWithPipefail",
        "agentJobsNeverCheckOutPullRequestCode",
        "agentJobsReadKillSwitch",
        "everyJobHardensItsRunnerFirst",
        "everyActionIsOnTheOrganizationsAllowedList",
        "aFailedScheduledRunOpensOrUpdatesOneWorkRecord",
        "everyScheduledWorkflowTellsAHeartbeat",
    ],
    "mise run format:check": ["R10", "R11", "R12"],
    "mise run test": [],
};

type TaskTable = Record<string, { depends?: string[]; run?: string[] }>;

/** The commands a part of `check` stands for: `static:check` is the checks that run beside the tests, in a job of its own in CI; any other task is one command. */
function taskCommands(tasks: TaskTable, name: string): string[] {
    if (name !== "static:check") return [`mise run ${name}`];
    const part = tasks[name];
    return [
        ...(part?.depends ?? []).map((d) => `mise run ${d}`),
        ...(part?.run ?? []),
    ];
}

/** A command of the check task that checks no requirement, a command listed here that the task does not run, and a requirement that does not exist. */
function checkTaskFaults(
    commands: readonly string[],
    checks: Record<string, readonly string[]>,
    requirements: ReadonlySet<string>,
): string[] {
    return [
        ...commands
            .filter((c) => !(c in checks))
            .map((c) => `not a requirement check: ${c}`),
        ...Object.keys(checks)
            .filter((c) => !commands.includes(c))
            .map((c) => `not in the check task: ${c}`),
        ...Object.entries(checks).flatMap(([c, rs]) =>
            rs
                .filter((r) => !requirements.has(r))
                .map((r) => `${c}: ${r} is not a requirement`),
        ),
    ];
}

pair(
    "test_R6_every_check_is_a_requirement",
    () => {
        const read = (folder: string): { tasks: TaskTable } => ({
            tasks: miseTasks(folder) as TaskTable,
        });
        const mise = read(ROOT);
        const root = read(MONOREPO);
        const check = mise.tasks["check"];
        // The check of this folder and the check that spans the folders are the two halves of the commit moment of the monorepo.
        const commands = [
            ...new Set([
                ...(check?.depends ?? []).flatMap((t) =>
                    taskCommands(mise.tasks, t),
                ),
                ...(check?.run ?? []),
                ...(root.tasks["root:check"]?.depends ?? []).map(
                    (d) => `mise run ${d}`,
                ),
                // The tests of the typed code: a part of the root check task, in a task of its own that CI shards.
                ...(root.tasks["check"]?.depends ?? [])
                    .filter((d) => !d.startsWith("//") && d !== "root:check")
                    .map((d) => `mise run ${d}`),
            ]),
        ];
        expect(commands.length, "the check task runs nothing").toBeGreaterThan(
            0,
        );
        expect(
            checkTaskFaults(
                commands,
                CHECKS,
                new Set(requirementDocs(model()).keys()),
            ),
        ).toEqual([]);
    },
    () => {
        expect(checkTaskFaults(["a"], { a: ["R1"] }, set("R1"))).toEqual([]);
        expect(
            checkTaskFaults(["a", "b"], { a: ["R1"] }, set("R1")),
        ).not.toEqual([]);
        expect(
            checkTaskFaults(["a"], { a: ["R1"], b: ["R1"] }, set("R1")),
        ).not.toEqual([]);
        expect(checkTaskFaults(["a"], { a: ["R9"] }, set("R1"))).not.toEqual(
            [],
        );
    },
);
