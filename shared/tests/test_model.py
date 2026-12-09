"""The requirements model and the traceability to its tests. R1 to R6.

Each check is a function of its inputs; its companion test
(`<name>_detects_violation`) feeds it a deliberately wrong input.
"""

import subprocess
import tomllib

from sysml_model import (
    NEGATIVE_SUFFIX,
    ROOT,
    enumeration_values,
    fitness_functions,
    names_of_all_tests,
    requirement_docs,
    verification_methods,
    verifications,
)

# ---- R1: the model is valid -----------------------------------------------


def model_check(*files):
    """The model of this folder as the Bazel test checks it, or the given files with the same tool."""
    if not files:
        return subprocess.run(
            ["bazelisk", "test", "--noshow_progress", "//shared:model_check"],
            cwd=ROOT,
            check=False,
            capture_output=True,
            text=True,
        )
    pilot = "external/+http_archive+sysml_pilot"
    subprocess.run(
        [
            "bazelisk",
            "build",
            "--noshow_progress",
            "//shared/bazel:sysml_check_tool",
            "@sysml_pilot//:shell",
        ],
        cwd=ROOT,
        check=True,
        capture_output=True,
    )
    root = ROOT.parent
    output_base = subprocess.run(
        ["bazelisk", "info", "output_base"],
        cwd=root,
        check=True,
        capture_output=True,
        text=True,
    ).stdout.strip()
    return subprocess.run(
        [
            str(root / "bazel-bin" / "shared" / "bazel" / "sysml_check_tool"),
            f"--shell={root / 'bazel-bin' / pilot / 'shell'}",
            f"--library={output_base}/{pilot}/library.tar",
            *files,
        ],
        cwd=ROOT,
        check=False,
        capture_output=True,
        text=True,
    )


def test_R1_model_valid(model_build):
    result = model_build
    assert result.returncode == 0, result.stdout + result.stderr


def test_R1_model_valid_detects_violation(tmp_path):
    """A part typed by a definition that does not exist."""
    broken = tmp_path / "broken.sysml"
    broken.write_text("package Broken { part p : Missing; }\n")
    assert model_check(str(broken)).returncode != 0


# ---- R2: every requirement is verified, every verification is tested ----------


PENDING = ROOT / "tests" / "pending.toml"


def read_pending():
    return set(tomllib.loads(PENDING.read_text())["pending"])


def traceability_faults(requirements, found, tests, pending=frozenset(), manual=()):
    """Faults between the requirements, the verifications of the model
    ({name: requirements it verifies}), the names of the written tests and the
    names listed as pending: a pending name must be a verification and must
    have no test yet. A verification in `manual` is by inspection, analysis or
    demonstration: it has a record and no test."""
    faults = []
    if pending - set(found):
        faults.append(
            f"pending names that are no verification: {sorted(pending - set(found))}"
        )
    if pending & tests:
        faults.append(
            f"pending names that have a test, remove them: {sorted(pending & tests)}"
        )
    if not requirements:
        faults.append("no requirement found in the model")
    verified = set().union(*found.values()) if found else set()
    if requirements - verified:
        faults.append(
            f"requirements without a verification: {sorted(requirements - verified)}"
        )
    missing = set(found) - tests - pending - set(manual)
    if missing:
        faults.append(f"verifications with no test: {sorted(missing)}")
    return faults


def test_R2_every_requirement_verified(model):
    tests = {n for n in names_of_all_tests() if not n.endswith(NEGATIVE_SUFFIX)}
    methods = verification_methods(model)
    faults = traceability_faults(
        set(requirement_docs(model)),
        verifications(model),
        tests,
        read_pending(),
        [n for n, m in methods.items() if m != "test"],
    )
    assert not faults, faults


def test_R2_every_requirement_verified_detects_violation():
    found = {"test_R1_x": {"R1"}}
    assert traceability_faults({"R1"}, found, {"test_R1_x"}) == []
    assert traceability_faults({"R1", "R2"}, found, {"test_R1_x"})
    assert traceability_faults({"R1"}, found, set())
    assert traceability_faults(set(), {}, set())
    assert traceability_faults({"R1"}, found, set(), {"test_R1_x"}) == []
    assert traceability_faults({"R1"}, found, {"test_R1_x"}, {"test_R1_x"})
    assert traceability_faults({"R1"}, found, {"test_R1_x"}, {"test_gone"})
    by_hand = {"inspection_R1_y": {"R1"}}
    assert traceability_faults({"R1"}, by_hand, set(), manual=["inspection_R1_y"]) == []
    assert traceability_faults({"R1"}, by_hand, set())


# ---- R3: every test verifies a requirement --------------------------------------


def untied_tests(test_names, verification_names):
    """The tests that are neither a verification of the model nor the negative
    case of one."""
    return sorted(
        n
        for n in test_names
        if n.removesuffix(NEGATIVE_SUFFIX) not in verification_names
    )


def test_R3_every_test_verifies_a_requirement(model):
    names = names_of_all_tests()
    assert names, "no test found"
    untied = untied_tests(names, set(verifications(model)))
    assert not untied, f"tests that verify no requirement: {untied}"


def test_R3_every_test_verifies_a_requirement_detects_violation():
    known = {"test_R1_x"}
    assert untied_tests({"test_R1_x", "test_R1_x" + NEGATIVE_SUFFIX}, known) == []
    assert untied_tests({"test_helper"}, known) == ["test_helper"]
    assert untied_tests({"test_R2_y" + NEGATIVE_SUFFIX}, known)


# ---- R4: every check seen to fail ---------------------------------------------------

# Verification tests that have no companion that shows them failing, each with the
# reason, in this one place. The list only shrinks: a test is added to it never, and
# a name whose test gains a companion (or is renamed) must leave it.
EXCEPTIONS = {
    name: "each case of its family is itself a refusal: it asserts that nothing starts"
    for name in (
        "test_an_agent_is_given_no_credential_bus_of_the_launcher_only",
        "test_an_agent_is_given_no_credential_home",
        "test_an_agent_is_given_no_credential_home_stops_every_start",
        "test_an_agent_is_given_no_credential_launched_agent",
        "test_an_agent_starts_only_under_its_limits_concurrency",
        "test_an_agent_starts_only_under_its_limits_limits_declared",
        "test_an_agent_starts_only_under_its_limits_memory_limit",
        "test_an_agent_starts_only_under_its_limits_scopes_unknown",
    )
}


def checks_without_companion(names, exceptions):
    """Faults of the pairing of verification tests and companions: a test with no
    companion, that is not an exception and is not a case (a name that extends the
    name of a test that has a companion); a companion without its test; an exception
    that is not needed."""
    checks = {n for n in names if not n.endswith(NEGATIVE_SUFFIX)}
    companions = {n for n in names if n.endswith(NEGATIVE_SUFFIX)}
    guarded = {c.removesuffix(NEGATIVE_SUFFIX) for c in companions} & checks

    def covered(n):
        return n in guarded or any(n.startswith(f"{b}_") for b in guarded)

    faults = [
        f"{n} has no {n + NEGATIVE_SUFFIX}"
        for n in sorted(checks)
        if not covered(n) and n not in exceptions
    ]
    faults += [
        f"{c} has no check named {c.removesuffix(NEGATIVE_SUFFIX)}"
        for c in sorted(companions)
        if c.removesuffix(NEGATIVE_SUFFIX) not in checks
    ]
    faults += [
        f"exception {n} is not a test, or is covered, or has no reason"
        for n, reason in sorted(exceptions.items())
        if n not in checks or covered(n) or not reason
    ]
    return faults


def test_R4_every_check_seen_to_fail():
    faults = checks_without_companion(names_of_all_tests(), EXCEPTIONS)
    assert not faults, faults


def test_R4_every_check_seen_to_fail_detects_violation():
    check = "test_R9_x"
    companion = check + NEGATIVE_SUFFIX
    assert checks_without_companion({check, companion}, {}) == []
    assert checks_without_companion({check}, {})
    assert checks_without_companion({companion}, {})
    assert checks_without_companion({check}, {check: "why"}) == []
    assert checks_without_companion({check}, {check: ""})
    assert checks_without_companion({check, companion}, {check: "why"})
    # a test that verifies something other than a test_R is held to it too
    assert checks_without_companion({"test_the_thing_is_checked"}, {})
    # a case of a test that has a companion is covered; a case of one without is not
    base = "test_the_thing_is_checked"
    cases = {base, base + NEGATIVE_SUFFIX, base + "_empty_input"}
    assert checks_without_companion(cases, {}) == []
    assert checks_without_companion({base, base + "_empty_input"}, {})


# ---- R5: fitness-function markers (the pilot reports no fault of them) ---------

# The specification of the requirements model (requirements/requirements-model.md): when a
# fitness function runs.
TRIGGERS = {"commit", "review", "promotion", "runtime"}


def marker_faults(markers, requirements):
    """The pilot reports no marker without a trigger, so this does: a marker
    without a trigger or with one that is not a Trigger value, a marker on
    something that is not a requirement of the model, and a requirement that is
    not marked (every requirement of this model is a check that runs at every
    commit)."""
    faults = [
        f"{r}: the marker has no valid trigger ({t})"
        for r, t in sorted(markers.items())
        if t not in TRIGGERS
    ]
    faults += [
        f"{r}: marked but not a requirement"
        for r in sorted(markers.keys() - requirements)
    ]
    faults += [f"{r}: not marked" for r in sorted(requirements - markers.keys())]
    return faults


def trigger_faults(values):
    """The model defines the four triggers of the specification, no other."""
    if values is None:
        return ["the model defines no enumeration Trigger"]
    return [
        f"Trigger has {sorted(values)}, the specification has {sorted(TRIGGERS)}"
    ] * (values != TRIGGERS)


def test_R5_fitness_markers_complete(model):
    markers = fitness_functions(model)
    assert markers, "no requirement is marked as a fitness function"
    assert not marker_faults(markers, set(requirement_docs(model)))
    assert not trigger_faults(enumeration_values(model, "Trigger"))


def test_R5_fitness_markers_complete_detects_violation():
    assert marker_faults({"R1": "commit"}, {"R1"}) == []
    assert marker_faults({"R1": None}, {"R1"})
    assert marker_faults({"R1": "sometimes"}, {"R1"})
    assert marker_faults({"R9": "commit"}, {"R1"})
    assert marker_faults({}, {"R1"})
    assert trigger_faults(set(TRIGGERS)) == []
    assert trigger_faults({"commit"})
    assert trigger_faults(TRIGGERS | {"weekly"})
    assert trigger_faults(None)


# ---- R6: every command of the check task is the check of a requirement ----------

SCRIPTS = (
    "mise-tasks/secrets/check mise-tasks/workflows/check"
    " hooks/refuse-recursive-rm-of-temporary-root hooks/refuse-sleep-loop hooks/refuse-bare-python"
    " hooks/refuse-github-polling hooks/lib/commands.sh"
    " hooks/adapters/claude/pre-bash mise-tasks/components/show mise-tasks/components/promote mise-tasks/components/update-mirror mise-tasks/components/update-imports mise-tasks/security/show-zap-targets mise-tasks/github/export-backup mise-tasks/github/check-backup"
)

# What each command of the check task verifies, in this one place.
CHECKS = {
    "mise run model:check": ["R1"],
    "mise run third_party:check": ["thirdPartyChangesTouchNoFolder"],
    "mise run test": ["R2", "R3", "R4", "R5", "R6", "R14"]
    + [f"R{n}" for n in range(15, 31)]
    + [
        "lotsStatusListsFailingChecks",
        "openLotsDoNotChangeTheSameFile",
        "lotsReadyNotMergedWithinLimit",
        "findingsPostedAsOneReview",
        "verdictSetOnTheFullHeadSha",
        "closeCommentPostsOnlyNumbers",
        "checkWorkflowDownloadsToolsAgain",
        "ruleCitationsResolve",
        "hookRefusesRecursiveRemovalOfTemporaryRoot",
        "hookRefusesSleepLoops",
        "hookRefusesBarePython",
        "testsDeclareTheirIndependence",
        "workersFollowTheDeclaredCapacity",
        "hookRefusesPlatformPolling",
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
        "dueDatesBecomeWorkItems",
        "dueScanIsIdempotent",
        "deadlinesAreWatchedEveryDay",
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
        "theCacheOfDownloadedToolsIsSavedOnlyFromTheDefaultBranch",
        "everyPathThatGovernsThePlatformHasAFounderOwner",
        "everyInstallReadsItsLockFile",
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
    ],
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
    "mise run flaky:check": ["flakyTestsAreRegisteredWithOwnerEvidenceAndExpiry"],
    "mise run metrics:series-check": ["metricsSeriesIsAppendOnly"],
    "mise run naming:check": ["R28", "R29", "R30"],
    "mise run schemas:check": ["everyConfigurationFileThatIsNotCodeMatchesItsSchema"],
    "mise run interfaces:check": [
        "everyBoundaryBetweenComponentsIsDeclaredAndHasAContractTest"
    ],
    "mise run generate:check": ["generatedFilesEqualTheGeneratorsOutput"],
    "mise run comments:check": ["commentsHoldNoDeadCodeOrUnownedTodo"],
    "mise run adr:check": ["R22"],
    "mise run lint": ["R13"],
    "mise run lots:check": [
        "lotTemplatesCarryRequiredFields",
        "lotCloseCommentWellFormed",
        "findingsCarryTypeLocationAndScenario",
    ],
    "mise run licenses:check": ["R7"],
    "mise run workflows:check": [
        "R8",
        "R9",
        "workflowsCheckedAsOne",
        "workflowsNeverRunOnPullRequestTarget",
        "workflowShellHoldsNoExpression",
        "workflowsDeclareMinimalPermissions",
        "everyJobHasTimeout",
        "agentJobsNeverCheckOutPullRequestCode",
        "agentJobsReadKillSwitch",
        "everyJobHardensItsRunnerFirst",
        "everyActionIsOnTheOrganizationsAllowedList",
    ],
    "mise run format:check": ["R10", "R11", "R12"],
    f"shellcheck {SCRIPTS}": ["R13"],
}


def check_task_faults(commands, checks, requirements):
    """A command of the check task that checks no requirement, a command listed
    here that the task does not run, and a requirement that does not exist."""
    faults = [f"not a requirement's check: {c}" for c in commands if c not in checks]
    faults += [f"not in the check task: {c}" for c in checks if c not in commands]
    faults += [
        f"{c}: {r} is not a requirement"
        for c, rs in checks.items()
        for r in rs
        if r not in requirements
    ]
    return faults


def task_commands(tasks, name):
    """The commands a part of `check` stands for: `static:check` is the checks that run beside the
    tests, in a job of its own in CI; any other task is one command."""
    if name != "static:check":
        return [f"mise run {name}"]
    part = tasks[name]
    return [f"mise run {d}" for d in part["depends"]] + part["run"]


def test_R6_every_check_is_a_requirement(model):
    mise = tomllib.loads((ROOT / "mise.toml").read_text())
    root = tomllib.loads((ROOT.parent / "mise.toml").read_text())
    # The check of this folder and the check that spans the folders (reuse, workflows, secrets,
    # the generated files, the root files) are the two halves of the commit moment of the monorepo.
    commands = list(
        dict.fromkeys(
            [
                command
                for task in mise["tasks"]["check"]["depends"]
                for command in task_commands(mise["tasks"], task)
            ]
            + mise["tasks"]["check"].get("run", [])
            + [f"mise run {d}" for d in root["tasks"]["root:check"]["depends"]]
        )
    )
    assert commands, "the check task runs nothing"
    faults = check_task_faults(commands, CHECKS, set(requirement_docs(model)))
    assert not faults, faults


def test_R6_every_check_is_a_requirement_detects_violation():
    assert check_task_faults(["a"], {"a": ["R1"]}, {"R1"}) == []
    assert check_task_faults(["a", "b"], {"a": ["R1"]}, {"R1"})
    assert check_task_faults(["a"], {"a": ["R1"], "b": ["R1"]}, {"R1"})
    assert check_task_faults(["a"], {"a": ["R9"]}, {"R1"})
