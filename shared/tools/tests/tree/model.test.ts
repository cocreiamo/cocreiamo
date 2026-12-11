// The requirements model and the traceability to its tests. R1 to R6. Each check is a function of its
// inputs; its companion test (`<name>_detects_violation`) feeds it a deliberately wrong input.
import { commandRunner } from "../../../core/src/process.ts";
import { mkdtempSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { beforeAll, expect } from "vitest";

import { miseTasks, parseTomlText } from "../../../core/src/index.ts";
import { testTitles } from "../../../core/src/test-titles.ts";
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

// ---- R4: every check seen to fail ---------------------------------------------------

/** Verification tests that have no companion that shows them failing, each with the reason, in this one place. The list only shrinks; it is empty. */
const EXCEPTIONS: Readonly<Record<string, string>> = {};

/** Faults of the pairing of verification tests and companions: a test with no companion, that is not an exception and is not a case (a name that extends the name of a test that has a companion); a companion without its test; an exception that is not needed. */
export function checksWithoutCompanion(
    names: ReadonlySet<string>,
    exceptions: Readonly<Record<string, string>>,
): string[] {
    const checks = new Set(
        [...names].filter((n) => !n.endsWith(NEGATIVE_SUFFIX)),
    );
    const companions = [...names].filter((n) => n.endsWith(NEGATIVE_SUFFIX));
    const base = (c: string): string => c.slice(0, -NEGATIVE_SUFFIX.length);
    const guarded = new Set(companions.map(base).filter((n) => checks.has(n)));
    const covered = (n: string): boolean =>
        guarded.has(n) || [...guarded].some((b) => n.startsWith(`${b}_`));
    const faults = sorted(checks)
        .filter((n) => !covered(n) && !(n in exceptions))
        .map((n) => `${n} has no ${n}${NEGATIVE_SUFFIX}`);
    faults.push(
        ...sorted(companions)
            .filter((c) => !checks.has(base(c)))
            .map((c) => `${c} has no check named ${base(c)}`),
    );
    faults.push(
        ...Object.entries(exceptions)
            .toSorted(([a], [b]) => (a < b ? -1 : 1))
            .filter(([n, reason]) => !checks.has(n) || covered(n) || !reason)
            .map(
                ([n]) =>
                    `exception ${n} is not a test, or is covered, or has no reason`,
            ),
    );
    return faults;
}

pair(
    "test_R4_every_check_seen_to_fail",
    () => {
        expect(checksWithoutCompanion(namesOfAllTests(), EXCEPTIONS)).toEqual(
            [],
        );
    },
    () => {
        const check = "test_R9_x";
        const companion = check + NEGATIVE_SUFFIX;
        expect(checksWithoutCompanion(set(check, companion), {})).toEqual([]);
        expect(checksWithoutCompanion(set(check), {})).not.toEqual([]);
        expect(checksWithoutCompanion(set(companion), {})).not.toEqual([]);
        expect(checksWithoutCompanion(set(check), { [check]: "why" })).toEqual(
            [],
        );
        expect(checksWithoutCompanion(set(check), { [check]: "" })).not.toEqual(
            [],
        );
        expect(
            checksWithoutCompanion(set(check, companion), { [check]: "why" }),
        ).not.toEqual([]);
        expect(
            checksWithoutCompanion(set("test_the_thing_is_checked"), {}),
        ).not.toEqual([]);
        const base = "test_the_thing_is_checked";
        expect(
            checksWithoutCompanion(
                set(base, base + NEGATIVE_SUFFIX, `${base}_empty_input`),
                {},
            ),
        ).toEqual([]);
        expect(
            checksWithoutCompanion(set(base, `${base}_empty_input`), {}),
        ).not.toEqual([]);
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
