"""The reusable workflows that install tools.

The analysis reads the text of the steps, so that no parser is needed; its companion hands it
deliberately wrong workflows and expects each fault to be named.
"""

import re

from sysml_model import ROOT

WORKFLOWS = ROOT.parent / ".github" / "workflows"
CHECK = WORKFLOWS / "check.yml"
SETUP_ACTION = "jdx/mise-action@"
# The workflows of the infrastructure pipeline install their tools with one attempt; they are
# disabled in the import and move to the pattern of check.yml when they are enabled again
# (work/2026-12-03-monorepo-rebind-the-pipeline-and-the-deploys).
PIPELINE_WORKFLOWS = (
    "apply.yml",
    "plan.yml",
    "drift.yml",
    "updates.yml",
    "promote.yml",
    "mirror.yml",
    "backup.yml",
)
ARCHIVES = "path: ~/.cache/mise/downloads-cas"
KEY_PARTS = (
    "runner.os",
    "runner.arch",
    "inputs.mise-version",
    "hashFiles(format('{0}/mise.lock', inputs.folder))",
)


def steps_of(text):
    """The steps of the single job of a workflow, each as its text."""
    body = text.split("    steps:\n", 1)[1]
    return re.split(r"(?m)^(?=      - )", body)[1:]


def step_with(steps, marker):
    return [s for s in steps if marker in s]


def tool_install_faults(text):
    steps = steps_of(text)
    installs = step_with(steps, SETUP_ACTION)
    # The cache of the tool archives; the repository cache of Bazel has its own restore and save.
    restores = step_with(step_with(steps, "actions/cache/restore@"), ARCHIVES)
    saves = step_with(step_with(steps, "actions/cache/save@"), ARCHIVES)
    if len(installs) != 3 or len(restores) != 1 or len(saves) != 1:
        return ["not three installs, one restore and one save"]
    faults = []
    first, second, third = installs
    for number, step, previous, may_fail in (
        (1, first, None, True),
        (2, second, "first", True),
        (3, third, "second", False),
    ):
        if previous is None and "\n        if:" in step:
            faults.append("the first attempt is conditional")
        if previous and f"if: steps.{previous}.outcome == 'failure'" not in step:
            faults.append(f"attempt {number} does not run only after a failure")
        if may_fail != ("continue-on-error: true" in step):
            faults.append(f"attempt {number} has the wrong allowance to fail")
        if 'MISE_LOCKED: "1"' not in step:
            faults.append(f"attempt {number} is not a locked install")
        if "cache: false" not in step:
            faults.append(
                f"attempt {number} leaves the tool cache of the setup action on"
            )
        with_part = step.partition("        with:\n")[2]
        if "version: ${{ inputs.mise-version }}" not in with_part:
            faults.append(f"attempt {number} does not pass the version in its with")
        if "cache: false" not in with_part:
            faults.append(f"attempt {number} has no cache: false in its with")
    if len({step.partition("        uses:")[2] for step in installs}) != 1:
        faults.append("the attempts differ in their action, env or with")
    for later, previous in (("second", "first"), ("third", "second")):
        pause = step_with(steps, f"id: pause-{later}")
        if len(pause) != 1 or "sleep 15" not in pause[0] or previous not in pause[0]:
            faults.append(f"no pause before the {later} attempt after a failure")
        elif steps.index(pause[0]) + 1 != steps.index(
            step_with(steps, f"id: {later}\n")[0]
        ):
            faults.append(f"the pause is not just before the {later} attempt")
    restore, save = restores[0], saves[0]
    if (
        not steps.index(restore)
        < steps.index(first)
        < steps.index(third)
        < steps.index(save)
    ):
        faults.append(
            "the archives are not restored before and saved after the install"
        )
    for step in (restore, save):
        if ARCHIVES not in step:
            faults.append("the cache holds more than the archives, or other ones")
    if "restore-keys" in restore or "\n        if:" in restore:
        faults.append("the restore is conditional or falls back to another lock file")
    faults += [f"the key lacks {p}" for p in KEY_PARTS if p not in restore]
    if "key: ${{ steps.restore.outputs.cache-primary-key }}" not in save:
        faults.append("the save is not under the key that was restored")
    if not all(
        p in save
        for p in (
            "success()",
            "cache-hit != 'true'",
            "github.event_name == 'push'",
            "github.event_name == 'workflow_dispatch'",
            "github.event.repository.default_branch",
        )
    ):
        faults.append("the archives are saved by a run other than the default branch's")
    return faults


def install_elsewhere_faults(workflows):
    """The workflows other than check.yml that use the setup action: it makes one attempt."""
    return [
        name
        for name, text in workflows.items()
        if name != "check.yml"
        and name not in PIPELINE_WORKFLOWS
        and SETUP_ACTION in text
    ]


def unpinned_faults(text):
    return [
        line.strip()
        for line in text.splitlines()
        if "uses:" in line and not re.search(r"@[0-9a-f]{40}\b", line)
    ]


def read_workflows():
    return {p.name: p.read_text() for p in WORKFLOWS.glob("*.yml")}


def test_check_workflow_downloads_tools_again():
    text = CHECK.read_text()
    assert tool_install_faults(text) == []
    assert install_elsewhere_faults(read_workflows()) == []
    assert unpinned_faults(text) == []


def test_check_workflow_downloads_tools_again_detects_violation():
    good = CHECK.read_text()
    assert tool_install_faults(good) == []
    attempt = good.index("      - id: first")
    # One attempt instead of three: the second and third are removed.
    second = good.index("      - id: pause-second")
    third_end = good.index("      - id: save")
    assert tool_install_faults(good[:second] + good[third_end:])
    # The last attempt is allowed to fail.
    last = good.index("      - id: third")
    assert tool_install_faults(
        good[:last]
        + good[last:].replace(
            "        uses:", "        continue-on-error: true\n        uses:", 1
        )
    )
    # An attempt that runs although the one before did not fail.
    assert tool_install_faults(
        good.replace(
            "if: steps.first.outcome == 'failure'\n        continue-on-error",
            "continue-on-error",
        )
    )
    # No pause.
    assert tool_install_faults(good.replace("sleep 15", "true"))
    # An unlocked install, and the tool cache of the setup action on.
    assert tool_install_faults(good.replace('MISE_LOCKED: "1"', "X: 1", 1))
    assert tool_install_faults(good.replace("cache: false", "cache: true", 1))
    # An attempt without its with: the cache setting under env, the version lost.
    with_block = "        with:\n          version: ${{ inputs.mise-version }}\n          working_directory: ${{ inputs.folder }}\n          cache: false\n"
    assert good.count(with_block) == 3
    assert tool_install_faults(good.replace(with_block, "          cache: false\n", 1))
    assert tool_install_faults(
        good.replace(with_block, "        with:\n          cache: false\n", 1)
    )
    # A cache that falls back to another lock file, or that is saved by any run.
    assert tool_install_faults(
        good.replace(
            "          path: ~/.cache/mise/downloads-cas\n          key: tool",
            "          path: ~/.cache/mise/downloads-cas\n          restore-keys: tool-\n          key: tool",
            1,
        )
    )
    assert tool_install_faults(
        good.replace("github.event.repository.default_branch", "github.ref_name")
    )
    assert tool_install_faults(
        good.replace("hashFiles(format('{0}/mise.lock', inputs.folder))", "'x'")
    )
    # The archives restored after the install.
    restore = good[good.index("      - id: restore") : attempt]
    moved = good.replace(restore, "").replace(
        "      - id: save", restore + "      - id: save"
    )
    assert tool_install_faults(moved)
    # A use of the setup action in another workflow, and an action not pinned by sha.
    assert install_elsewhere_faults({"other.yml": "uses: jdx/mise-action@" + "a" * 40})
    assert unpinned_faults("      - uses: jdx/mise-action@v5")
