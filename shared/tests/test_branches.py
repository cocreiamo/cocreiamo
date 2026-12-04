"""The report of old work branches (mise-tasks/branches/branches_check.py).

The logic is a function of its inputs, the clock included; the companion feeds it old and
exempt branches. A scratch repository proves that the reading of the remote refs works.
"""

import subprocess
from datetime import date

import branches_check as bc
from sysml_model import thresholds

TODAY = date(2026, 12, 10)


def test_work_branches_are_short_lived(model, tmp_path):
    values = thresholds(model)["workBranchesAreShortLived"]
    assert {name: int(value) for name, (value, _) in values.items()} == bc.LIMITS
    fresh = [("work/2026-12-09-x", date(2026, 12, 8)), ("fix/a", date(2026, 12, 10))]
    assert bc.branch_faults(fresh, TODAY) == []

    origin = tmp_path / "origin"
    clone = tmp_path / "clone"
    git = ["git", "-c", "user.name=t", "-c", "user.email=t@example.com"]
    subprocess.run([*git, "init", "-q", "-b", "main", str(origin)], check=True)
    subprocess.run(
        [*git, "-C", str(origin), "commit", "-q", "--allow-empty", "-m", "x"],
        check=True,
    )
    subprocess.run([*git, "-C", str(origin), "branch", "fix/old"], check=True)
    subprocess.run([*git, "clone", "-q", str(origin), str(clone)], check=True)
    names = {name for name, _ in bc.remote_branches(clone)}
    assert {"main", "fix/old"} <= names
    assert bc.run(clone, date.today()) == 0
    assert bc.run(clone, date(2999, 1, 1)) == 1


def test_work_branches_are_short_lived_detects_violation():
    old = [("work/2026-12-01-x", date(2026, 12, 1)), ("feat/y", date(2026, 12, 7))]
    faults = bc.branch_faults(old, TODAY)
    assert len(faults) == 2 and "work/2026-12-01-x" in faults[1]
    assert bc.branch_faults([("feat/y", date(2026, 12, 8))], TODAY) == []
    assert bc.branch_faults([("feat/y", date(2026, 12, 7))], TODAY), "3 days"
    exempt = [
        ("main", date(2020, 1, 1)),
        ("green/www", date(2020, 1, 1)),
        ("backport/1.2", date(2020, 1, 1)),
        ("renovate/node-26.x", date(2020, 1, 1)),
    ]
    assert bc.branch_faults(exempt, TODAY) == []
