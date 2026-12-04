"""The task that names the components a change touches, run with stand-ins for the build tool
and the tool that compares two revisions, in a real git repository."""

import subprocess

from standins import StandIns
from sysml_model import ROOT

TASK = ROOT / "mise-tasks" / "components" / "show"
COMPONENTS = "www\nservices/status\nservices/sites\n"


def git(cwd, *args):
    subprocess.run(["git", *args], cwd=cwd, check=True, capture_output=True)


def repository(tmp_path, history=True):
    repo = tmp_path / "repo"
    repo.mkdir()
    git(repo, "init", "-q", "-b", "main")
    git(repo, "config", "user.email", "test@example.invalid")
    git(repo, "config", "user.name", "test")
    git(repo, "config", "commit.gpgsign", "false")
    (repo / "a").write_text("1")
    git(repo, "add", "a")
    git(repo, "commit", "-q", "-m", "first")
    if history:
        git(repo, "branch", "base")
    else:
        git(repo, "checkout", "-q", "--orphan", "base")
        git(repo, "commit", "-q", "--allow-empty", "-m", "unrelated")
        git(repo, "checkout", "-q", "main")
    (repo / "a").write_text("2")
    git(repo, "commit", "-q", "-am", "second")
    return repo


def show(tmp_path, affected, history=True, components=COMPONENTS):
    stand = StandIns(tmp_path / "fake")
    stand.add("bazelisk", f"printf '{components}'")
    stand.add("target-determinator", f"printf '{affected}'")
    result = stand.run([TASK], cwd=repository(tmp_path, history), usage_base="base")
    return result, stand


def test_a_change_touches_only_the_folders_it_lies_in(tmp_path):
    result, _ = show(
        tmp_path, "//services/status:test\n//services/status:lint\n//shared/bazel:x\n"
    )
    assert result.returncode == 0, result.stderr
    assert result.stdout.strip() == 'components=["services/status"]'


def test_a_change_touches_only_the_folders_it_lies_in_detects_violation(tmp_path):
    result, _ = show(tmp_path, "//www:site\n//services/sites:test\n")
    assert result.stdout.strip() == 'components=["services/sites","www"]'
    assert "services/status" not in result.stdout


def test_a_change_that_cannot_be_compared_touches_every_component(tmp_path):
    result, stand = show(tmp_path, "//www:site\n", history=False)
    assert result.returncode == 0, result.stderr
    assert (
        result.stdout.strip() == 'components=["services/sites","services/status","www"]'
    )
    assert stand.calls("target-determinator") == []


def test_a_change_that_cannot_be_compared_touches_every_component_detects_violation(
    tmp_path,
):
    compared, _ = show(tmp_path, "//www:site\n", history=True)
    assert compared.stdout.strip() == 'components=["www"]'
