"""A scheduled workflow tells a heartbeat at the end of a good run (skills/scheduling-checks).

Two things are checked: the guard, that every scheduled workflow of the repository has the job
that calls the one reusable workflow and its check is declared in code with its cron, and the
task that pings, run with a stand-in for `curl`.
"""

import re

from standins import StandIns
from sysml_model import ROOT
from workflow_guards import (
    HEARTBEAT_UNIT,
    check_directory,
    faults_of,
    heartbeat_table,
)

REPOSITORY = ROOT.parent
TASK = ROOT / "mise-tasks" / "workflows" / "ping-heartbeat"
URL = "https://hc-ping.com/0a1b2c3d-4e5f"

TABLE = {"nightly": ("17 4 * * *", 7200)}

GOOD = """name: Nightly
on:
  schedule:
    - cron: "17 4 * * *"
permissions: {}
jobs:
  check:
    runs-on: ubuntu-24.04
    timeout-minutes: 5
    permissions:
      contents: read
    steps:
      - run: echo hello
  heartbeat:
    needs: [check]
    if: ${{ always() && github.event_name == 'schedule' && contains(needs.*.result, 'success') && !contains(needs.*.result, 'failure') && !contains(needs.*.result, 'cancelled') }}
    permissions:
      contents: read
    uses: ./.github/workflows/heartbeat.yml
    with:
      check: nightly
    secrets: inherit
  failed-run:
    needs: [check, heartbeat]
    if: ${{ always() && github.event_name == 'schedule' && contains(needs.*.result, 'failure') }}
    permissions:
      contents: read
    uses: ./.github/workflows/scheduled-failure.yml
"""


def faults(text, name="nightly.yml"):
    return faults_of("scheduledHeartbeat", name, text, table=TABLE)


def ping(tmp_path, urls, check="backup"):
    stand = StandIns(tmp_path)
    stand.add("curl")
    result = stand.run(["bash", TASK, check], cwd=tmp_path, HEARTBEAT_URLS=urls)
    return stand, result


def case_guard_passes():
    assert check_directory(REPOSITORY, "scheduledHeartbeat") == []
    assert faults(GOOD) == []
    drift = (REPOSITORY / ".github" / "workflows" / "drift.yml").read_text()
    assert faults_of("scheduledHeartbeat", "drift.yml", drift) == []
    plain = re.sub(r"schedule:\n    - cron: .*\n", "push:\n", GOOD)
    plain = re.sub(r"  heartbeat:.*?(?=  failed-run:)", "", plain, flags=re.DOTALL)
    assert faults(plain) == []
    assert (REPOSITORY / ".github" / "workflows" / "heartbeat.yml").is_file()


def case_table_matches_the_workflows():
    unit = (REPOSITORY / HEARTBEAT_UNIT).read_text()
    table = heartbeat_table(unit)
    assert len(table) == 12
    for name, (_, grace) in table.items():
        assert 0 < grace <= 6 * 3600, name


def case_guard_detects_violation():
    without = re.sub(r"  heartbeat:.*?(?=  failed-run:)", "", GOOD, flags=re.DOTALL)
    assert faults(without), "no heartbeat job"
    for broken in (
        GOOD.replace("needs: [check]\n    if", "needs: []\n    if"),
        GOOD.replace("always() && ", ""),
        GOOD.replace("github.event_name == 'schedule' && ", ""),
        GOOD.replace("contains(needs.*.result, 'success') && ", ""),
        GOOD.replace("!contains(needs.*.result, 'failure') && ", ""),
        GOOD.replace("check: nightly", "check: other"),
        GOOD.replace("heartbeat.yml", "something-else.yml"),
        GOOD.replace('"17 4 * * *"', '"18 4 * * *"'),
    ):
        assert faults(broken), broken
    assert faults(GOOD, name="unknown.yml"), "no check declared for the workflow"
    real = (REPOSITORY / ".github" / "workflows" / "weekly.yml").read_text()
    assert faults_of(
        "scheduledHeartbeat", "weekly.yml", real.replace("heartbeat.yml", "x.yml")
    )


def test_every_scheduled_workflow_tells_a_heartbeat(tmp_path):
    case_guard_passes()
    case_table_matches_the_workflows()
    stand, result = ping(tmp_path, f'{{"backup": "{URL}"}}')
    assert result.returncode == 0, result.stderr
    (call,) = stand.calls("curl")
    assert call.endswith(URL) and "--fail" in call
    assert URL not in result.stdout + result.stderr


def test_every_scheduled_workflow_tells_a_heartbeat_detects_violation(tmp_path):
    case_guard_detects_violation()
    for urls in (
        "",
        "not json",
        "{}",
        f'{{"weekly": "{URL}"}}',
        '{"backup": "http://hc-ping.com/0a1b"}',
        '{"backup": "https://hc-ping.com.evil.test/0a1b"}',
        '{"backup": "https://hc-ping.com/0a1b?x=1"}',
    ):
        folder = tmp_path / str(abs(hash(urls)))
        folder.mkdir()
        stand, result = ping(folder, urls)
        assert result.returncode == 1, urls
        assert "no address yet" in result.stderr
        assert stand.calls("curl") == [], urls
