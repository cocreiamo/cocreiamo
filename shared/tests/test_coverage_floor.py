"""The floors of statement coverage (requirement `statementCoverageHasAFloor`).

The floor is a threshold of the model; the tools that fail below it (vitest of a Worker, coverage.py of
the Python tools) hold the same number in their own configuration, and this check compares the two. It
discovers the components from the tree. It does not run a measurement: the coverage tasks do.
"""

import re
import tomllib

from sysml_model import ROOT, thresholds

MONOREPO = ROOT.parent
SKIPPED = {"node_modules", ".cache", ".worktrees", ".git", ".claude", "third_party"}
FLOOR = re.compile(r"thresholds:\s*\{\s*statements:\s*(\d+)\s*\}")


def workers():
    return sorted(
        p.parent
        for p in (MONOREPO / "services").glob("*/vitest.config.js")
        if not SKIPPED & set(p.parts)
    )


def worker_faults(config_text, mise_text, floor):
    """The faults of one Worker: no floor, a floor other than the model's, or a check that never runs coverage."""
    faults = []
    found = FLOOR.search(config_text)
    if not found:
        faults.append("vitest.config.js declares no statements threshold")
    elif int(found.group(1)) != floor:
        faults.append(f"vitest threshold {found.group(1)} is not the model's {floor}")
    check = tomllib.loads(mise_text)["tasks"]["check"].get("depends", [])
    if "test-coverage" not in check:
        faults.append("the check task does not depend on test-coverage")
    return faults


def tool_faults(pyproject_text, floor):
    report = (
        tomllib.loads(pyproject_text)
        .get("tool", {})
        .get("coverage", {})
        .get("report", {})
    )
    if report.get("fail_under") != floor:
        return [
            f"coverage fail_under {report.get('fail_under')} is not the model's {floor}"
        ]
    return []


def values(model):
    held = thresholds(model)["statementCoverageHasAFloor"]
    worker, unit = held["minWorkerStatementCoveragePercent"]
    tool, tool_unit = held["minToolStatementCoveragePercent"]
    assert unit is None and tool_unit is None, "a count of percent has no unit here"
    return int(worker), int(tool)


def test_statement_coverage_has_a_floor(model):
    worker, tool = values(model)
    assert workers(), "no Worker found: the root is wrong"
    faults = [
        f"{w.name}: {fault}"
        for w in workers()
        for fault in worker_faults(
            (w / "vitest.config.js").read_text(), (w / "mise.toml").read_text(), worker
        )
    ]
    faults += tool_faults((ROOT / "pyproject.toml").read_text(), tool)
    assert not faults, faults


def test_statement_coverage_has_a_floor_detects_violation():
    mise = '[tasks.check]\ndepends = ["test-coverage"]\n'
    config = "coverage: { thresholds: { statements: 94 } }"
    assert worker_faults(config, mise, 94) == []
    assert worker_faults("test: {}", mise, 94)
    assert worker_faults(config, mise, 95)
    assert worker_faults(config, '[tasks.check]\ndepends = ["lint"]\n', 94)
    assert tool_faults("[tool.coverage.report]\nfail_under = 50\n", 50) == []
    assert tool_faults("[tool.coverage.report]\nfail_under = 40\n", 50)
    assert tool_faults("", 50)
