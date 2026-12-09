"""The lifecycle of worktrees and branches and the budget of the disk
(mise-tasks/worktrees/worktrees_tool.py).

The decisions are functions of the facts they are given, the clock included, and each
companion feeds one a realistic violation. Scratch repositories prove that the commands act
on what they were told to and on nothing else.
"""

import os
import subprocess
import tomllib
from datetime import date

import pytest
import setup_tool
import worktrees_tool as wt
from sysml_model import ROOT, thresholds

MONOREPO = ROOT.parent
TODAY = date(2026, 12, 10)


@pytest.fixture(autouse=True)
def nothing_outside_the_scratch_directory(tmp_path, monkeypatch):
    """No test reaches the Bazel output bases of the machine or asks GitHub for anything."""
    monkeypatch.setenv("BAZEL_USER_ROOT", str(tmp_path / "no-bazel"))
    monkeypatch.setattr(wt, "pull_requests", lambda root: {})


def git(where, *args):
    return subprocess.run(
        [
            "git",
            "-C",
            str(where),
            "-c",
            "user.name=t",
            "-c",
            "user.email=t@e.test",
            "-c",
            "commit.gpgsign=false",
            *args,
        ],
        check=True,
        capture_output=True,
        text=True,
    )


def repository(tmp_path):
    """A clone with main pushed, a top-level folder `src`, one `third_party/fork` and a file."""
    remote = tmp_path / "remote.git"
    subprocess.run(
        ["git", "init", "-q", "--bare", "-b", "main", str(remote)], check=True
    )
    clone = tmp_path / "clone"
    subprocess.run(
        ["git", "clone", "-q", str(remote), str(clone)], check=True, capture_output=True
    )
    for name in (
        "src/a.txt",
        "third_party/fork/b.txt",
        "third_party/fork2/c.txt",
        "root.txt",
    ):
        (clone / name).parent.mkdir(parents=True, exist_ok=True)
        (clone / name).write_text("x")
    git(clone, "add", ".")
    git(clone, "commit", "-qm", "first")
    git(clone, "push", "-q", "-u", "origin", "main")
    return clone


def fact(**changes):
    base = {
        "current": False,
        "pr_state": None,
        "upstream_gone": False,
        "on_remote": True,
        "clean": True,
        "last_commit": TODAY,
        "locked": None,
        "alive": lambda _: False,
    }
    return {**base, **changes}


# ---- a worktree checks out no third_party unless asked ------------------------------------


def test_a_worktree_checks_out_no_third_party_unless_asked(tmp_path):
    clone = repository(tmp_path)
    assert wt.sparse(clone) == "the main checkout is left whole"
    assert (clone / "third_party/fork/b.txt").exists()
    worktree = tmp_path / "wt"
    git(clone, "worktree", "add", "-q", "-b", "feature", str(worktree))
    assert (worktree / "third_party/fork/b.txt").exists()
    assert "sparse checkout of 1 folders" in wt.sparse(worktree)
    assert (worktree / "src/a.txt").exists() and (worktree / "root.txt").exists()
    assert not (worktree / "third_party").exists()
    wt.third_party(worktree, ["fork"])
    assert (worktree / "third_party/fork/b.txt").exists()
    assert not (worktree / "third_party/fork2/c.txt").exists()
    assert wt.sparse(worktree) == "already decided for this worktree"
    assert wt.sparse_directories(["src", "third_party", ".github"]) == [
        ".github",
        "src",
    ]
    assert not (clone / "third_party").is_symlink()
    settings = setup_tool.with_worktree_settings({}, [".claude", "src", "third_party"])
    assert settings["worktree"]["sparsePaths"] == [".claude", "src"]
    assert setup_tool.worktree_drift(settings, [".claude", "src", "third_party"]) == []
    committed = setup_tool.read_settings(MONOREPO / ".claude/settings.json")
    folders = setup_tool.top_level_directories(MONOREPO)
    assert setup_tool.worktree_drift(committed, folders) == []


def test_a_worktree_checks_out_no_third_party_unless_asked_detects_violation():
    settings = setup_tool.with_worktree_settings({}, ["src", "third_party"])
    faults = setup_tool.worktree_drift(settings, ["src", "new_folder", "third_party"])
    assert faults and "sparsePaths" in faults[0]
    assert setup_tool.worktree_drift({}, [])
    assert "third_party" in wt.EXCLUDED


# ---- finished work is removed, never by force -----------------------------------------------


def test_a_worktree_of_a_merged_or_closed_branch_is_removed():
    for state in ("MERGED", "CLOSED"):
        assert wt.verdict(fact(pr_state=state), TODAY)[0] == "remove"
    assert wt.verdict(fact(upstream_gone=True), TODAY)[0] == "remove"


def test_a_worktree_of_a_merged_or_closed_branch_is_removed_detects_violation():
    assert wt.verdict(fact(pr_state="OPEN", upstream_gone=True), TODAY)[0] == "keep"
    assert wt.verdict(fact(), TODAY)[0] == "keep"
    assert wt.verdict(fact(pr_state="MERGED", current=True), TODAY)[0] == "keep"


def test_an_agent_worktree_is_removed_when_its_work_is_pushed_and_its_pull_request_is_merged_or_closed(
    tmp_path, monkeypatch
):
    lock = "claude agent agent-a1 (pid 4194000 start 5)"
    assert wt.verdict(fact(pr_state="MERGED", locked=lock), TODAY)[0] == "remove"
    clone = repository(tmp_path)
    worktree = tmp_path / "agent"
    git(clone, "worktree", "add", "-q", "-b", "worktree-agent-a1", str(worktree))
    git(clone, "worktree", "lock", "--reason", lock, str(worktree))
    git(clone, "push", "-q", "origin", "worktree-agent-a1")
    monkeypatch.setattr(
        wt, "pull_requests", lambda root: {"worktree-agent-a1": "MERGED"}
    )
    monkeypatch.setattr(wt, "pid_alive", lambda pid: False)
    wt.tidy(clone, TODAY, cwd=tmp_path)
    assert not worktree.exists()
    assert (
        "worktree-agent-a1"
        not in git(clone, "branch", "--format=%(refname:short)").stdout
    )


def test_an_agent_worktree_is_removed_when_its_work_is_pushed_and_its_pull_request_is_merged_or_closed_detects_violation():
    lock = "claude agent agent-a1 (pid 77 start 5)"
    running = fact(pr_state="MERGED", locked=lock, alive=lambda pid: pid == 77)
    assert wt.verdict(running, TODAY)[0] == "keep"
    assert wt.verdict(fact(pr_state="MERGED", locked="by hand"), TODAY)[0] == "keep"
    assert not wt.unlockable("by hand", lambda _: False)
    assert wt.unlockable(lock, lambda _: False)
    assert not wt.unlockable(lock, lambda _: True)


def test_a_worktree_is_removed_only_when_clean_and_on_the_remote(tmp_path):
    assert wt.verdict(fact(pr_state="MERGED", clean=False), TODAY)[0] == "keep"
    assert wt.verdict(fact(pr_state="MERGED", on_remote=False), TODAY)[0] == "keep"
    clone = repository(tmp_path)
    clean = tmp_path / "clean"
    dirty = tmp_path / "dirty"
    unpushed = tmp_path / "unpushed"
    for name, path in (("clean", clean), ("dirty", dirty), ("unpushed", unpushed)):
        git(clone, "worktree", "add", "-q", "-b", name, str(path))
        git(clone, "push", "-q", "-u", "origin", name)
        git(clone, "push", "-q", "origin", "--delete", name)
    (dirty / "new.txt").write_text("not committed")
    (unpushed / "n.txt").write_text("x")
    git(unpushed, "add", "n.txt")
    git(unpushed, "commit", "-qm", "only here")
    git(clone, "fetch", "-q", "--prune")
    lines = wt.tidy(clone, TODAY, cwd=tmp_path)
    assert not clean.exists()
    assert dirty.exists() and unpushed.exists()
    assert any("dirty" in line and "not committed" in line for line in lines)
    assert any(
        "unpushed" in line and "no branch of the remote" in line for line in lines
    )
    branches = git(clone, "branch", "--format=%(refname:short)").stdout.split()
    assert sorted(branches) == ["dirty", "main", "unpushed"]


def test_a_worktree_is_removed_only_when_clean_and_on_the_remote_detects_violation():
    removable = fact(pr_state="CLOSED")
    assert wt.verdict(removable, TODAY)[0] == "remove"
    assert wt.verdict({**removable, "clean": False}, TODAY)[0] != "remove"
    assert wt.verdict({**removable, "on_remote": False}, TODAY)[0] != "remove"
    source = (MONOREPO / "shared/mise-tasks/worktrees/worktrees_tool.py").read_text()
    assert "--force" not in source and '"-f"' not in source


# ---- a local branch lives at most seven days without a pull request ---------------------------


def test_a_local_branch_lives_at_most_seven_days_without_a_pull_request(model):
    values = thresholds(model)["aLocalBranchLivesAtMostSevenDaysWithoutAPullRequest"]
    limit = {name: int(value) for name, (value, _) in values.items()}
    assert limit == {
        "maxDaysLocalBranchWithoutPullRequest": wt.LIMITS[
            "maxDaysLocalBranchWithoutPullRequest"
        ]
    }
    old = fact(last_commit=date(2026, 12, 2))
    assert wt.verdict(old, TODAY)[0] == "remove"
    assert wt.verdict(fact(last_commit=date(2026, 12, 3)), TODAY)[0] == "keep"


def test_a_local_branch_lives_at_most_seven_days_without_a_pull_request_detects_violation():
    old = fact(last_commit=date(2026, 12, 2))
    assert wt.verdict({**old, "on_remote": False}, TODAY)[0] == "stale"
    assert wt.verdict({**old, "pr_state": "OPEN"}, TODAY)[0] == "keep"
    assert wt.verdict(fact(last_commit=date(2026, 12, 3)), TODAY)[0] == "keep"


# ---- the disk has a budget ---------------------------------------------------------------------


def test_worktrees_and_caches_stay_under_the_disk_budget(model, tmp_path):
    values = thresholds(model)["worktreesAndCachesStayUnderTheDiskBudget"]
    limit = {name: int(value) for name, (value, _) in values.items()}
    assert limit == {
        "maxGigabytesOfWorktreesAndCaches": wt.LIMITS[
            "maxGigabytesOfWorktreesAndCaches"
        ]
    }
    assert wt.over_budget({"a": 59 * 1024**3}, 60) == []
    cache = tmp_path / "cache"
    cache.mkdir()
    (cache / "blob").write_bytes(b"x" * 100_000)
    assert wt.size_of(cache) >= 100_000
    hook = [
        t
        for t in tomllib.loads((MONOREPO / "mise.toml").read_text())["tasks"][
            "session:tidy"
        ]["run"]
    ]
    assert hook == ["mise run git:tidy", "mise run disk:check"]
    settings = setup_tool.with_worktree_settings({}, [])
    assert setup_tool.has_session_entry(settings)


def test_worktrees_and_caches_stay_under_the_disk_budget_detects_violation(tmp_path):
    faults = wt.over_budget({"a": 40 * 1024**3, "b": 21 * 1024**3}, 60)
    assert len(faults) == 1 and "61.0 GB" in faults[0]


# ---- the session starts by tidying -------------------------------------------------------------


def test_a_session_starts_by_tidying_and_reporting_the_disk():
    committed = setup_tool.read_settings(MONOREPO / ".claude/settings.json")
    assert setup_tool.has_session_entry(committed)
    assert (
        setup_tool.worktree_drift(committed, setup_tool.top_level_directories(MONOREPO))
        == []
    )


def test_a_session_starts_by_tidying_and_reporting_the_disk_detects_violation():
    assert not setup_tool.has_session_entry({})
    assert not setup_tool.has_session_entry(
        {"hooks": {"SessionStart": [{"hooks": [{"type": "command", "command": "ls"}]}]}}
    )
    once = setup_tool.with_worktree_settings({}, [])
    assert setup_tool.with_worktree_settings(once, []) == once


# ---- caches are shared and bounded; the output base goes with its worktree ---------------------


def bazelrc():
    lines = (MONOREPO / ".bazelrc").read_text().splitlines()
    flags = {}
    for line in lines:
        parts = line.split(maxsplit=1)
        if len(parts) == 2 and parts[1].startswith("--"):
            name, _, value = parts[1].partition("=")
            flags[(parts[0], name)] = value
    return flags


def test_builds_share_one_bounded_cache_in_the_home_directory():
    flags = bazelrc()
    assert flags[("common", "--repository_cache")].startswith("~/.cache/")
    assert flags[("build", "--disk_cache")].startswith("~/.cache/")
    assert flags[("build", "--experimental_disk_cache_gc_max_size")]
    assert flags[("build", "--experimental_disk_cache_gc_max_age")]


def test_builds_share_one_bounded_cache_in_the_home_directory_detects_violation():
    text = "build --disk_cache=/home/someone/cache\n"
    assert not text.split("=")[1].startswith("~/.cache/")
    assert ("build", "--experimental_disk_cache_gc_max_size") in bazelrc()


def test_the_output_base_of_a_removed_worktree_is_removed(tmp_path):
    root = tmp_path / "user_root"
    live = tmp_path / "workspace"
    live.mkdir()
    for name, workspace in (("kept", live), ("gone", tmp_path / "removed-worktree")):
        base = root / name
        base.mkdir(parents=True)
        (base / "DO_NOT_BUILD_HERE").write_text(str(workspace))
        (base / "blob").write_text("x")
    (root / "install").mkdir()
    lines = wt.remove_orphans(user_root=root)
    assert lines == [
        f"remove: Bazel output base {root / 'gone'}: its workspace is gone"
    ]
    assert (root / "kept").exists() and (root / "install").exists()
    assert not (root / "gone").exists()
    clone = repository(tmp_path)
    worktree = tmp_path / "w"
    git(clone, "worktree", "add", "-q", "-b", "done", str(worktree))
    git(clone, "push", "-q", "-u", "origin", "done")
    git(clone, "push", "-q", "origin", "--delete", "done")
    with (clone / ".git" / "info" / "exclude").open("a") as exclude:
        exclude.write("/bazel-*\n")
    (worktree / "bazel-out").symlink_to(tmp_path)
    calls = tmp_path / "calls"
    stand = tmp_path / "bin"
    stand.mkdir()
    (stand / "bazelisk").write_text(f'#!/bin/sh\necho "$PWD $*" >> {calls}\n')
    (stand / "bazelisk").chmod(0o755)
    old = os.environ["PATH"]
    os.environ["PATH"] = f"{stand}:{old}"
    try:
        wt.tidy(clone, TODAY, cwd=tmp_path)
    finally:
        os.environ["PATH"] = old
    assert calls.read_text().strip() == f"{worktree} clean --expunge"
    assert not worktree.exists()


def test_the_output_base_of_a_removed_worktree_is_removed_detects_violation(tmp_path):
    base = tmp_path / "gone"
    assert wt.orphaned_bases(
        {base: ("/no/such/dir", None)}, lambda p: False, lambda p: False
    ) == [base]
    assert (
        wt.orphaned_bases({base: ("/no/such/dir", 5)}, lambda p: False, lambda p: True)
        == []
    )
    assert (
        wt.orphaned_bases({base: ("/here", None)}, lambda p: True, lambda p: False)
        == []
    )
    assert wt.orphaned_bases({base: ("", None)}, lambda p: False, lambda p: False) == []
