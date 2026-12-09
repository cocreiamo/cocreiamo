"""The weekly restore drill: the step that fetches the age identity, opens a stored backup with it
and wipes it, run against stand-ins; the report task; and the shape of the workflow.
"""

import base64
import json
import os
import re
import stat

import pytest
from standins import StandIns
from sysml_model import ROOT
from test_workflow_shell import WORKFLOWS, bash, run_text

WORKFLOW = "restore-drill.yml"
REPORT = ROOT / "mise-tasks" / "github" / "restore-drill-report"
IDENTITY = "AGE-SECRET-KEY-NOT-A-REAL-KEY"
TOKEN = "ya29.not-a-real-token"


def step():
    return run_text(WORKFLOW, "id: restore")


@pytest.fixture
def drill(tmp_path):
    stand = StandIns(tmp_path)
    answer = json.dumps(
        {"payload": {"data": base64.b64encode(IDENTITY.encode()).decode()}}
    )
    stand.file("answer.json", answer)
    stand.add("curl", 'cat > "$FAKE_DIR/stdin"; cat "$FAKE_DIR/answer.json"')
    stand.add(
        "mise",
        'f="$AGE_IDENTITY_FILE"; stat -c %a "$f" > "$FAKE_DIR/mode"; cat "$f" > "$FAKE_DIR/content"; '
        'echo "$f" > "$FAKE_DIR/path"; echo "$TMPDIR" > "$FAKE_DIR/tmpdir"; exit "${CHECK_EXIT:-0}"',
    )
    runner_temp = tmp_path / "runner"
    runner_temp.mkdir()
    return stand, runner_temp


def run_drill(drill, **extra):
    stand, runner_temp = drill
    env = {
        "RUNNER_TEMP": str(runner_temp),
        "GOOGLE_ACCESS_TOKEN": TOKEN,
        "SECRET_PROJECT": "project",
        "SECRET_LOCATION": "europe-west1",
        "SECRET_NAME": "backup-age-identity",
        **extra,
    }
    return bash(stand, step(), stand.dir, **env)


def test_the_restore_drill_opens_the_backup_with_an_identity_that_is_wiped(drill):
    stand, runner_temp = drill
    result = run_drill(drill)
    assert result.returncode == 0, result.stderr
    assert stand.calls("mise") == ["run //shared:github:check-backup"]
    assert (stand.dir / "content").read_text() == IDENTITY
    assert (stand.dir / "mode").read_text().strip() == "600"
    path = (stand.dir / "path").read_text().strip()
    assert path.startswith(str(runner_temp)), "inside the runner's temp"
    assert (stand.dir / "tmpdir").read_text().strip() == os.path.dirname(path), (
        "the backup is unpacked beside it"
    )
    assert list(runner_temp.iterdir()) == [], "nothing is left when the step ends"
    seen = (
        result.stdout
        + result.stderr
        + "".join(stand.calls("curl"))
        + "".join(stand.calls("mise"))
    )
    assert IDENTITY not in seen and TOKEN not in seen
    assert f"Authorization: Bearer {TOKEN}" in (stand.dir / "stdin").read_text()
    assert (
        "/locations/europe-west1/secrets/backup-age-identity/versions/latest:access"
        in stand.calls("curl")[0]
    )


def test_a_failed_check_still_wipes_the_identity(drill):
    _stand, runner_temp = drill
    result = run_drill(drill, CHECK_EXIT="1")
    assert result.returncode != 0
    assert list(runner_temp.iterdir()) == []


def test_a_refused_secret_stops_the_drill_before_the_check(drill):
    stand, runner_temp = drill
    stand.add("curl", "exit 22")
    result = run_drill(drill)
    assert result.returncode != 0
    assert stand.calls("mise") == []
    assert list(runner_temp.iterdir()) == []


def test_an_empty_secret_stops_the_drill_before_the_check(drill):
    stand, runner_temp = drill
    stand.file("answer.json", json.dumps({"payload": {"data": ""}}))
    result = run_drill(drill)
    assert result.returncode != 0
    assert stand.calls("mise") == []
    assert list(runner_temp.iterdir()) == []


def test_a_missing_access_token_stops_the_drill(drill):
    stand, runner_temp = drill
    result = run_drill(drill, GOOGLE_ACCESS_TOKEN="")
    assert result.returncode != 0
    assert stand.calls("curl") == [] and stand.calls("mise") == []
    assert list(runner_temp.iterdir()) == []


def test_the_restore_drill_workflow_reaches_google_cloud_by_federation_from_main_alone():
    text = (WORKFLOWS / WORKFLOW).read_text()
    assert re.search(r"(?m)^  schedule:|^    - cron: ", text)
    assert re.search(r"(?m)^defaults:\n  run:\n    shell: bash\n", text)
    assert "create_credentials_file: false" in text
    assert "token_format: access_token" in text
    assert not re.search(r"credentials_json|GOOGLE_CREDENTIALS|\.json\b.*secrets", text)
    drill_job = text.split("\n  drill:\n", 1)[1].split("\n  report:\n", 1)[0]
    assert "environment: restore-drill" in drill_job
    assert "id-token: write" in drill_job
    report_job = text.split("\n  report:\n", 1)[1]
    assert "environment: updates" in report_job
    assert "id-token" not in report_job
    assert "needs.drill.result == 'failure'" in report_job


@pytest.fixture
def report(tmp_path):
    stand = StandIns(tmp_path)
    work = tmp_path / "repo"
    work.mkdir()
    output = tmp_path / "output"
    return stand, work, output


def run_report(report, open_pr):
    stand, work, output = report
    stand.add("gh", f"cat <<'JSON'\n{open_pr}\nJSON" if open_pr else "true")
    return stand.run(
        [REPORT, "https://example.org/run/1", "the restore failed"],
        cwd=work,
        GITHUB_REPOSITORY="o/r",
        GITHUB_OUTPUT=str(output),
        usage_run_url="https://example.org/run/1",
        usage_failed_step="the restore failed",
    )


def test_a_failed_drill_is_recorded_as_a_work_item_on_a_branch_of_its_own(report):
    _stand, work, output = report
    result = run_report(report, "")
    assert result.returncode == 0, result.stderr
    out = dict(line.split("=", 1) for line in output.read_text().splitlines())
    assert out["branch"].startswith("restore-drill/")
    record = work / out["record"]
    text = record.read_text()
    assert "https://example.org/run/1" in text and "the restore failed" in text
    assert text.startswith("---\ntype: work-item\nstate: open\n")
    assert os.stat(REPORT).st_mode & stat.S_IXUSR
