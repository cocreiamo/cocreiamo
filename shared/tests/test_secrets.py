"""The scan of the whole history for committed secrets (mise-tasks/secrets/check).

The companion test commits a secret-shaped value to a scratch repository, then removes it in
the next commit: the scan must still fail, because the history keeps it. The value is built
at run time, so no secret-shaped literal is written here (skills/running-tests/SKILL.md,
rule 13).
"""

import secrets
import string
import subprocess

from sysml_model import ROOT

TASK = ROOT / "mise-tasks" / "secrets" / "check"
GIT = [
    "git",
    "-c",
    "commit.gpgsign=false",
    "-c",
    "user.name=t",
    "-c",
    "user.email=t@t.test",
]


def git(directory, *arguments):
    return subprocess.run(
        [*GIT, "-C", str(directory), *arguments],
        check=True,
        capture_output=True,
        text=True,
    )


def scan(directory):
    return subprocess.run(
        [str(TASK), str(directory)], check=False, capture_output=True, text=True
    )


def secret_value():
    """A GitHub-token-shaped value, made now."""
    alphabet = string.ascii_letters + string.digits
    return "ghp_" + "".join(secrets.choice(alphabet) for _ in range(36))


def repository(directory, *files):
    """A scratch repository with one commit for each of `files` [(name, text)]."""
    directory.mkdir(parents=True)
    git(directory, "init", "--quiet", "--initial-branch=main")
    for name, text in files:
        (directory / name).write_text(text)
        git(directory, "add", name)
        git(directory, "commit", "--quiet", "-m", f"write {name}")
    return directory


def test_check_task_scans_history_for_committed_secrets(tmp_path):
    clean = repository(tmp_path / "clean", ("a.txt", "nothing here\n"))
    result = scan(clean)
    assert result.returncode == 0, result.stdout + result.stderr


def test_check_task_scans_history_for_committed_secrets_detects_violation(tmp_path):
    value = secret_value()
    leaked = repository(
        tmp_path / "leaked",
        ("token.txt", f"token = {value}\n"),
        ("token.txt", "removed\n"),
    )
    result = scan(leaked)
    assert result.returncode != 0, (
        "a secret removed from the files is still in the history"
    )
    assert value not in result.stdout + result.stderr, "the value is redacted"

    shallow = tmp_path / "shallow"
    subprocess.run(
        ["git", "clone", "--quiet", "--depth", "1", f"file://{leaked}", str(shallow)],
        check=True,
    )
    refused = scan(shallow)
    assert refused.returncode != 0
    assert "shallow" in refused.stderr

    empty = tmp_path / "empty"
    empty.mkdir()
    git(empty, "init", "--quiet")
    assert scan(empty).returncode != 0, "an empty history was not scanned"


def printed_value(task, tmp_path):
    """The output of `task` over a history that holds a secret, and the secret."""
    value = secret_value()
    leaked = repository(tmp_path / "leaked", ("token.txt", f"token = {value}\n"))
    result = subprocess.run(
        [str(task), str(leaked)], check=False, capture_output=True, text=True
    )
    assert result.returncode != 0
    assert "leaks found: 1" in result.stdout + result.stderr
    return result.stdout + result.stderr, value


def test_a_secret_finding_never_prints_its_value_scan(tmp_path):
    output, value = printed_value(TASK, tmp_path)
    assert value not in output
    assert value[:12] not in output, "not even a part of it"


def test_a_secret_finding_never_prints_its_value_scan_detects_violation(tmp_path):
    text = TASK.read_text()
    unredacted = text.replace(" --redact", " --verbose")
    assert unredacted != text
    task = tmp_path / "check"
    task.write_text(unredacted)
    task.chmod(0o755)
    output, value = printed_value(task, tmp_path)
    assert value in output, "a verbose scan without --redact prints the secret"
