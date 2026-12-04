import json
import re
from pathlib import Path

MONOREPO = Path(__file__).resolve().parents[2]
WORKFLOWS = MONOREPO / ".github" / "workflows"
CHECK_EVENTS = {"pull_request", "merge_group"}


def triggers(text):
    block = re.search(r"(?ms)^on:\n(.*?)^\S", text + "\nend")
    return set(re.findall(r"(?m)^  ([a-z_]+):", block.group(1))) if block else set()


def cancels(text):
    block = re.search(r"(?ms)^concurrency:\n(.*?)(?=^\S|\Z)", text)
    if not block:
        return None
    value = re.search(r"cancel-in-progress: *(.+)", block.group(1))
    return value.group(1).strip() if value else "false"


def moment_faults(name, text):
    if "DISABLED" in text[:2000]:
        return []
    events = triggers(text)
    cancel = cancels(text)
    if events & CHECK_EVENTS:
        if cancel is None or cancel == "false":
            return [
                f"{name}: a check of pull requests cancels the run a newer push supersedes; add concurrency with cancel-in-progress"
            ]
        return []
    if cancel not in (None, "false"):
        return [
            f"{name}: a workflow that is not a check of pull requests never cancels a run in progress; set cancel-in-progress: false"
        ]
    return []


def runner_versions():
    found = {}
    for path in sorted(WORKFLOWS.glob("*.yml")):
        for version in re.findall(r"mise-version: *([0-9.]+)", path.read_text()):
            found.setdefault(version, []).append(path.name)
    container = json.loads(
        (MONOREPO / ".devcontainer" / "devcontainer.json").read_text()
    )
    for feature, options in container.get("features", {}).items():
        if "/mise" in feature:
            found.setdefault(options.get("version", "?"), []).append(
                "devcontainer.json"
            )
    return found


def test_workflows_cancel_only_superseded_check_runs():
    faults = [
        f
        for p in sorted(WORKFLOWS.glob("*.yml"))
        for f in moment_faults(p.name, p.read_text())
    ]
    assert not faults, faults


def test_workflows_cancel_only_superseded_check_runs_detects_violation():
    check = "on:\n  pull_request:\n\njobs:\n"
    assert moment_faults("a.yml", check)
    assert moment_faults(
        "a.yml",
        check.replace(
            "\njobs", "\nconcurrency:\n  group: x\n  cancel-in-progress: false\njobs"
        ),
    )
    assert not moment_faults(
        "a.yml",
        check.replace(
            "\njobs", "\nconcurrency:\n  group: x\n  cancel-in-progress: true\njobs"
        ),
    )
    release = "on:\n  workflow_dispatch:\n\nconcurrency:\n  group: x\n  cancel-in-progress: true\njobs:\n"
    assert moment_faults("b.yml", release)
    assert not moment_faults("b.yml", release.replace("true", "false"))


def version_faults(found):
    if len(found) == 1:
        return []
    return [
        f"one version of the task runner everywhere; set every pin to one of {sorted(found)}: {found}"
    ]


def test_task_runner_version_is_the_same_everywhere():
    assert not version_faults(runner_versions())


def test_task_runner_version_is_the_same_everywhere_detects_violation():
    assert version_faults(
        {"2026.11.16": ["ci.yml"], "2026.11.10": ["devcontainer.json"]}
    )
    assert not version_faults({"2026.11.16": ["ci.yml", "devcontainer.json"]})
