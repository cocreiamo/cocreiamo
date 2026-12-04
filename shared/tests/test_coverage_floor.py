"""The floors of statement coverage (requirements `statementCoverageHasAFloor` and `coverageFloorsFollowTheMeasure`).

Each floor is a threshold of the model; the tool that fails below it (vitest of a Worker, coverage.py of a
folder's tools) holds the same number in its own configuration, and this check compares the two for every
component. It does not run a measurement: the coverage tasks do, and the ratchet reads their report.
"""

import tomllib

import pytest
import ratchet
from sysml_model import ROOT, thresholds

MONOREPO = ROOT.parent

# attribute of the model -> (kind, folder, file that holds the tool's floor)
COMPONENTS = {
    "sitesWorkerStatementCoveragePercent": (
        "vitest",
        "services/sites",
        "vitest.config.js",
    ),
    "statusWorkerStatementCoveragePercent": (
        "vitest",
        "services/status",
        "vitest.config.js",
    ),
    "buildCacheWorkerStatementCoveragePercent": (
        "vitest",
        "services/build-cache",
        "vitest.config.js",
    ),
    "sharedToolsStatementCoveragePercent": ("python", "shared", "pyproject.toml"),
    "infrastructureToolsStatementCoveragePercent": (
        "python",
        "infrastructure",
        "pyproject.toml",
    ),
    "architectureToolsStatementCoveragePercent": (
        "python",
        "architecture",
        "coverage.toml",
    ),
}


def component_faults(kind, config_text, mise_text, floor, runs_in_check):
    """The faults of one component: no floor, a floor other than the model's, or a task that does not run the ratchet."""
    faults = []
    found = ratchet.floor_of(kind, config_text)
    if found is None:
        faults.append("the configuration declares no statements floor")
    elif found != floor:
        faults.append(f"the configuration floor {found} is not the model's {floor}")
    tasks = tomllib.loads(mise_text)["tasks"]
    if "ratchet.py" not in str(tasks.get("test-coverage", {}).get("run", "")):
        faults.append("the test-coverage task does not run the ratchet")
    if runs_in_check and "test-coverage" not in tasks["check"].get("depends", []):
        faults.append("the check task does not depend on test-coverage")
    return faults


def values(model):
    held = thresholds(model)["statementCoverageHasAFloor"]
    found = {}
    for name in COMPONENTS:
        value, unit = held[name]
        assert unit is None, "a percent has no unit here"
        found[name] = int(value)
    return found


def test_statement_coverage_has_a_floor(model):
    floors = values(model)
    faults = []
    for name, (kind, folder, config) in COMPONENTS.items():
        base = MONOREPO / folder
        faults += [
            f"{folder}: {fault}"
            for fault in component_faults(
                kind,
                (base / config).read_text(),
                (base / "mise.toml").read_text(),
                floors[name],
                runs_in_check=kind == "vitest",
            )
        ]
    assert not faults, faults


def test_statement_coverage_has_a_floor_detects_violation():
    mise = '[tasks.check]\ndepends = ["test-coverage"]\n[tasks.test-coverage]\nrun = "x ratchet.py y"\n'
    config = "coverage: { thresholds: { statements: 94 } }"
    assert component_faults("vitest", config, mise, 94, True) == []
    assert component_faults("vitest", "test: {}", mise, 94, True)
    assert component_faults("vitest", config, mise, 95, True)
    assert component_faults(
        "vitest",
        config,
        '[tasks.check]\ndepends = ["lint"]\n[tasks.test-coverage]\nrun = "ratchet.py"\n',
        94,
        True,
    )
    assert component_faults(
        "vitest",
        config,
        '[tasks.check]\ndepends = ["test-coverage"]\n[tasks.test-coverage]\nrun = "npm"\n',
        94,
        True,
    )
    python = "[tool.coverage.report]\nfail_under = 50\n"
    assert component_faults("python", python, mise, 50, False) == []
    assert component_faults("python", python, mise, 51, False)
    assert component_faults("python", "", mise, 50, False)


def test_coverage_floors_follow_the_measure(model):
    held = thresholds(model)["coverageFloorsFollowTheMeasure"]
    points, unit = held["maxPointsAboveFloor"]
    assert unit is None and int(points) == int(ratchet.SLACK)
    assert not ratchet.ratchet_faults(98.41, 98)
    assert not ratchet.ratchet_faults(98.0, 98)
    assert not ratchet.ratchet_faults(99.0, 98)


def test_coverage_floors_follow_the_measure_detects_violation(tmp_path):
    assert ratchet.ratchet_faults(97.9, 98), "below the floor"
    assert ratchet.ratchet_faults(99.1, 98), "a floor left behind"
    assert ratchet.ratchet_faults(90.0, None), "no floor"
    summary = '{"total": {"statements": {"pct": 94.05}}}'
    assert ratchet.measured_of("vitest", summary) == pytest.approx(94.05)
    assert (
        ratchet.measured_of("python", '{"totals": {"percent_covered": 78.4}}') == 78.4
    )
    report = tmp_path / "r.json"
    report.write_text(summary)
    config = tmp_path / "c.js"
    config.write_text("coverage: { thresholds: { statements: 90 } }")
    assert ratchet.main(["ratchet.py", "vitest", str(report), str(config)]) == 1
    config.write_text("coverage: { thresholds: { statements: 94 } }")
    assert ratchet.main(["ratchet.py", "vitest", str(report), str(config)]) == 0
    assert ratchet.main(["ratchet.py"]) == 2
