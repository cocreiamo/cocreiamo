"""Every security policy file of the repository sends reporters to private reporting and
states the acknowledgement time. The text is checked; keeping the promise is for people
(vulnerabilityReportIsTakenPrivatelyAndAcknowledged)."""

import re
import subprocess

from sysml_model import ROOT

REPOSITORY = ROOT.parent
LIMIT_DAYS = 7


def policies():
    listed = subprocess.run(
        [
            "git",
            "ls-files",
            "--",
            "SECURITY.md",
            "**/SECURITY.md",
            ":(exclude)third_party/**",
        ],
        cwd=REPOSITORY,
        capture_output=True,
        text=True,
        check=True,
    ).stdout.split()
    return {name: (REPOSITORY / name).read_text() for name in listed}


def policy_faults(name, text):
    faults = []
    if not re.search(
        r"\bprivately\b|private vulnerability reporting", text, re.IGNORECASE
    ):
        faults.append(f"{name}: names no private reporting")
    days = [
        int(d)
        for d in re.findall(r"acknowledgement within (\d+) days", text, re.IGNORECASE)
    ]
    if not days or max(days) > LIMIT_DAYS:
        faults.append(f"{name}: states no acknowledgement within {LIMIT_DAYS} days")
    return faults


def test_every_security_policy_names_private_reporting():
    found = policies()
    assert "SECURITY.md" in found
    assert [f for name, text in found.items() for f in policy_faults(name, text)] == []


def test_every_security_policy_names_private_reporting_detects_violation():
    real = (REPOSITORY / "SECURITY.md").read_text()
    assert policy_faults("SECURITY.md", real) == []
    assert policy_faults(
        "a.md",
        real.replace("privately", "").replace(
            "private vulnerability reporting", "reporting"
        ),
    )
    assert policy_faults("a.md", real.replace("within 7 days", "within 30 days"))
    assert policy_faults("a.md", real.replace("acknowledgement within 7 days", "reply"))
