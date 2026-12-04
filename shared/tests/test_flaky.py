"""The register of flaky tests (mise-tasks/flaky/flaky_check.py).

The logic is a function of its inputs, the clock included; the companion test feeds it
deliberately wrong entries.
"""

import subprocess
import sys
from datetime import date

import flaky_check as fc
from sysml_model import ROOT

TODAY = date(2026, 12, 10)
STATES = {"2026-12-03-fix-the-race": "open", "2026-12-03-old": "done"}
GOOD = {
    "test": "tests/test_x.py::test_y",
    "evidence": "failed 3 of 40 runs, 2026-12-01 to 2026-12-09",
    "work-item": "2026-12-03-fix-the-race",
    "registered": "2026-12-03",
    "expires": "2026-12-20",
}
RECORD = """---
type: work-item
state: {state}
owner: platform
author: platform / instance-1 (sonnet) from .github
created: "2026-12-03"
---

# A race

## Description

Text.

## Log

- 2026-12-03T00:00Z opened
"""


def faults(**changes):
    entry = {k: v for k, v in {**GOOD, **changes}.items() if v is not None}
    return fc.register_faults([entry], TODAY, STATES)


def test_flaky_tests_are_registered_with_owner_evidence_and_expiry(tmp_path):
    assert fc.register_faults([GOOD], TODAY, STATES) == []
    assert fc.register_faults([], TODAY, STATES) == []
    assert fc.register_faults([GOOD], TODAY, None) == [], "no work/ to look in"
    assert faults(expires="2026-12-10") == [], "the last day still holds"
    result = subprocess.run(
        [sys.executable, "-I", str(ROOT / "mise-tasks/flaky/flaky_check.py")],
        cwd=ROOT,
        check=False,
        capture_output=True,
        text=True,
    )
    assert result.returncode == 0, result.stdout + result.stderr
    assert fc.run(tmp_path, "tests/flaky.toml", TODAY) == 0, "no register is empty"


def test_flaky_tests_are_registered_with_owner_evidence_and_expiry_detects_violation(
    tmp_path,
):
    assert faults(expires="2026-12-09"), "expired"
    for field in fc.FIELDS:
        assert faults(**{field: None}), f"no {field}"
        assert faults(**{field: " "}), f"blank {field}"
    assert faults(expires="soon") and faults(registered="2026-13-01")
    assert faults(registered="2026-12-11", expires="2026-12-12"), "from the future"
    assert faults(expires="2026-12-02"), "expires before it was registered"
    assert faults(expires="2027-01-02") == [], "30 days exactly"
    assert faults(expires="2027-01-03"), "31 days"
    assert faults(**{"work-item": "2026-12-03-gone"}), "no such record"
    assert faults(**{"work-item": "2026-12-03-old"}), "a closed item owns nothing"
    assert fc.register_faults([GOOD, GOOD], TODAY, STATES), "listed twice"
    assert fc.register_faults([{**GOOD, "note": "x"}], TODAY, STATES), "unknown field"

    (tmp_path / "work").mkdir()
    (tmp_path / "work" / "2026-12-03-fix-the-race.md").write_text(
        RECORD.format(state="open")
    )
    (tmp_path / "tests").mkdir()
    register = tmp_path / "tests" / "flaky.toml"
    entry = "\n".join(f'{k} = "{v}"' for k, v in GOOD.items())
    register.write_text(f"[[flaky]]\n{entry}\n")
    assert fc.run(tmp_path, "tests/flaky.toml", TODAY) == 0
    assert fc.run(tmp_path, "tests/flaky.toml", date(2026, 12, 21)) == 1, "the clock"
    (tmp_path / "work" / "2026-12-03-fix-the-race.md").write_text(
        RECORD.format(state="done")
    )
    assert fc.run(tmp_path, "tests/flaky.toml", TODAY) == 1
    register.write_text("[[flaky]\n")
    assert fc.run(tmp_path, "tests/flaky.toml", TODAY) == 1, "not TOML"
