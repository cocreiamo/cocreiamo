"""The tasks of the root `mise.toml` that move, remove or publish things: each is run from
its own text, in a temporary repository, with stand-ins for the outside tools.

A task is read with `tomllib`, so the test runs what is written there and not a copy of it.
"""

import os
import re
import subprocess
import tomllib

import pytest
from standins import StandIns
from sysml_model import ROOT

MONOREPO = ROOT.parent
TASKS = tomllib.loads((MONOREPO / "mise.toml").read_text())["tasks"]


def commands_of(name):
    run = TASKS[name]["run"]
    return [run] if isinstance(run, str) else list(run)


def run_task(stand, name, cwd, **env):
    """Every command of the task in turn, stopping at the first that fails, as mise does."""
    result = None
    for command in commands_of(name):
        result = stand.run(["bash", "-c", "-o", "errexit", command], cwd=cwd, **env)
        if result.returncode != 0:
            break
    return result


def git(directory, *args, check=True):
    return subprocess.run(
        [
            "git",
            "-C",
            str(directory),
            "-c",
            "user.name=t",
            "-c",
            "user.email=t@e.test",
            "-c",
            "commit.gpgsign=false",
            *args,
        ],
        check=check,
        capture_output=True,
        text=True,
    )


@pytest.fixture
def stand(tmp_path):
    return StandIns(tmp_path / "stand")


@pytest.fixture
def repo(tmp_path):
    path = tmp_path / "repo"
    path.mkdir()
    git(path, "init", "-q", "-b", "main")
    return path


# ---- clean ---------------------------------------------------------------------------------


def test_clean_removes_only_the_caches(stand, repo):
    stand.add("bazelisk")
    removed = ["a/.cache/x", "a/b/.ruff_cache/x", ".pytest_cache/x", ".cache/x"]
    kept = [
        "third_party/p/.cache/x",
        ".worktrees/w/.cache/x",
        ".worktrees/w/.pytest_cache/x",
        "node_modules/m/.cache/x",
        "a/node_modules/m/.cache/x",
        "plain/file.txt",
    ]
    for name in removed + kept:
        (repo / name).parent.mkdir(parents=True, exist_ok=True)
        (repo / name).write_text("x")
    # A tracked file that merely has the name of a cache is not a directory: it stays.
    (repo / "docs").mkdir()
    (repo / "docs" / ".cache").write_text("tracked")
    git(repo, "add", "docs/.cache", "plain/file.txt")
    result = run_task(stand, "clean", repo)
    assert result.returncode == 0, result.stderr
    assert stand.calls("bazelisk") == ["clean"]
    for name in removed:
        assert not (repo / name).exists(), name
    for name in kept + ["docs/.cache"]:
        assert (repo / name).exists(), name


def test_clean_removes_only_the_caches_tracked_file_inside(stand, repo):
    stand.add("bazelisk")
    (repo / ".cache").mkdir()
    (repo / ".cache" / "tracked.txt").write_text("x")
    git(repo, "add", "-f", ".cache/tracked.txt")
    run_task(stand, "clean", repo)
    assert (repo / ".cache" / "tracked.txt").exists()


# ---- git:tidy -------------------------------------------------------------------------------


def test_tidy_removes_only_branches_whose_remote_is_gone(stand, tmp_path):
    remote = tmp_path / "remote.git"
    subprocess.run(
        ["git", "init", "-q", "--bare", "-b", "main", str(remote)], check=True
    )
    clone = tmp_path / "clone"
    subprocess.run(
        ["git", "clone", "-q", str(remote), str(clone)], check=True, capture_output=True
    )
    (clone / "f").write_text("x")
    git(clone, "add", "f")
    git(clone, "commit", "-qm", "first")
    git(clone, "push", "-q", "-u", "origin", "main")
    for branch in ("merged", "alive"):
        git(clone, "branch", branch)
        git(clone, "push", "-q", "-u", "origin", branch)
    git(clone, "branch", "local-only")
    worktree = tmp_path / "wt-merged"
    git(clone, "worktree", "add", "-q", str(worktree), "merged")
    git(remote, "branch", "-D", "merged")
    result = run_task(stand, "git:tidy", clone)
    assert result.returncode == 0, result.stderr
    branches = git(clone, "branch", "--format=%(refname:short)").stdout.split()
    assert sorted(branches) == ["alive", "local-only", "main"]
    assert not worktree.exists()


def test_tidy_removes_only_branches_whose_remote_is_gone_checked_out_branch(
    stand, tmp_path
):
    remote = tmp_path / "remote.git"
    subprocess.run(
        ["git", "init", "-q", "--bare", "-b", "main", str(remote)], check=True
    )
    clone = tmp_path / "clone"
    subprocess.run(
        ["git", "clone", "-q", str(remote), str(clone)], check=True, capture_output=True
    )
    (clone / "f").write_text("x")
    git(clone, "add", "f")
    git(clone, "commit", "-qm", "first")
    git(clone, "push", "-q", "-u", "origin", "main")
    git(clone, "checkout", "-q", "-b", "current")
    git(clone, "push", "-q", "-u", "origin", "current")
    git(remote, "branch", "-D", "current")
    run_task(stand, "git:tidy", clone)
    assert "current" in git(clone, "branch", "--format=%(refname:short)").stdout.split()


# ---- pre-commit -------------------------------------------------------------------------------


@pytest.fixture
def formatters(stand):
    for tool in ("prettier", "taplo", "typos", "ruff"):
        stand.add(tool)
    return stand


def stage(repo, **files):
    for name, text in files.items():
        (repo / name).write_text(text)
    git(repo, "add", "-A")


def test_the_pre_commit_hook_gives_each_formatter_only_its_files_empty_index(
    formatters, repo
):
    result = run_task(formatters, "pre-commit", repo)
    assert result.returncode == 0
    assert all(
        formatters.calls(t) == [] for t in ("prettier", "taplo", "typos", "ruff")
    )


def test_the_pre_commit_hook_gives_each_formatter_only_its_files(formatters, repo):
    stage(repo, **{"a.toml": "a = 1\n", "b.py": "x = 1\n", "c.md": "# c\n"})
    result = run_task(formatters, "pre-commit", repo)
    assert result.returncode == 0, result.stderr
    assert formatters.calls("taplo") == ["fmt --check a.toml"]
    ruff = formatters.calls("ruff")
    assert ruff == ["check b.py", "format --check b.py"]
    assert formatters.calls("prettier") == ["--check --ignore-unknown a.toml b.py c.md"]
    assert formatters.calls("typos") == ["a.toml b.py c.md"]


def test_the_pre_commit_hook_gives_each_formatter_only_its_files_deleted_file(
    formatters, repo
):
    stage(repo, **{"gone.py": "x = 1\n", "kept.md": "# k\n"})
    git(repo, "commit", "-qm", "first")
    (repo / "gone.py").unlink()
    git(repo, "add", "-A")
    run_task(formatters, "pre-commit", repo)
    assert formatters.calls("ruff") == []
    assert "gone.py" not in " ".join(formatters.calls("prettier"))


def test_the_pre_commit_hook_gives_each_formatter_only_its_files_formatter_fails(
    formatters, repo
):
    formatters.add("ruff", "exit 1")
    stage(repo, **{"b.py": "x=1\n"})
    assert run_task(formatters, "pre-commit", repo).returncode != 0


# ---- hooks ------------------------------------------------------------------------------------


def test_every_installed_hook_names_a_task_that_exists_four_hooks(repo):
    stand = StandIns(repo.parent / "stand")
    result = run_task(stand, "hooks:install", repo)
    assert result.returncode == 0, result.stderr
    for hook in ("pre-commit", "commit-msg", "pre-push", "post-merge"):
        path = repo / ".git" / "hooks" / hook
        assert path.is_file() and os.access(path, os.X_OK), hook
        assert f"mise run {hook}" in path.read_text() or hook in path.read_text()


def test_every_installed_hook_names_a_task_that_exists():
    for command in commands_of("hooks:install"):
        task = command.rsplit("--task ", 1)[1].strip()
        assert task in TASKS, command


# ---- setup, update ------------------------------------------------------------------------------


def test_setup_runs_its_steps_in_order(stand, tmp_path):
    for tool in ("mise", "bazelisk"):
        stand.add(tool)
    # Both tools are the stand-ins: the commands are run as the task lists them, in order.
    for command in commands_of("setup"):
        assert stand.run(["bash", "-c", command], cwd=tmp_path).returncode == 0
    assert stand.calls("mise") == ["install", "run hooks:install", "run //shared:setup"]
    assert stand.calls("bazelisk") == ["fetch //..."]


def test_update_regenerates_the_files_after_the_locks(stand, tmp_path):
    for tool in ("mise", "uv", "npm", "pnpm", "bazelisk"):
        stand.add(tool)
    commands = commands_of("update")
    assert commands[-1] == "mise run generate", "the generated files come last"
    for command in commands:
        assert stand.run(["bash", "-c", command], cwd=tmp_path).returncode == 0
    assert stand.calls("bazelisk") == ["mod deps --lockfile_mode=update"]
    assert stand.calls("uv") == ["lock"]
    assert stand.calls("pnpm") == ["import"], (
        "the pnpm lock follows the npm lock it is imported from"
    )
    assert stand.calls("mise") == ["lock", "run generate"]


# ---- release:prepare, deploy, run: the components they name -----------------------------------------


def components():
    import json

    config = json.loads((MONOREPO / "release-please-config.json").read_text())
    manifest = json.loads((MONOREPO / ".release-please-manifest.json").read_text())
    return list(config["packages"]), manifest


def test_every_component_has_a_manifest_entry_and_a_build_target():
    folders, manifest = components()
    assert folders
    assert sorted(folders) == sorted(manifest), (
        "config and manifest name the same folders"
    )
    for folder in folders:
        build = (MONOREPO / folder / "BUILD.bazel").read_text()
        assert "component(" in build, f"{folder} has no //{folder}:component to promote"


def test_a_release_pull_request_is_made_from_the_green_ref_of_the_component(
    stand, tmp_path
):
    stand.add("release-please")
    result = run_task(
        stand,
        "release:prepare",
        tmp_path,
        usage_component="services/status",
        GH_TOKEN="t",
    )
    assert result.returncode == 0, result.stderr
    (call,) = stand.calls("release-please")
    assert "--target-branch=green/services/status" in call
    assert "--config-file=release-please-config.json" in call
    assert "--manifest-file=.release-please-manifest.json" in call


# A component that is deployed by another workflow, named with the reason.
NOT_DEPLOYED_BY_ITS_OWN_WORKFLOW = {"www": "site.yml", "releases": "publish.yml"}


def test_every_component_has_the_deploy_workflow_the_deploy_task_starts():
    folders, _ = components()
    for folder in folders:
        name = f"deploy-{os.path.basename(folder)}.yml"
        elsewhere = NOT_DEPLOYED_BY_ITS_OWN_WORKFLOW.get(folder)
        if elsewhere is None:
            assert (MONOREPO / ".github" / "workflows" / name).is_file(), name
        else:
            assert (MONOREPO / ".github" / "workflows" / elsewhere).is_file(), elsewhere


def test_every_component_has_the_deploy_workflow_the_deploy_task_starts_detects_violation():
    folders, _ = components()
    undeclared = [
        f
        for f in folders
        if not (
            MONOREPO / ".github" / "workflows" / f"deploy-{os.path.basename(f)}.yml"
        ).is_file()
    ]
    assert sorted(undeclared) == sorted(NOT_DEPLOYED_BY_ITS_OWN_WORKFLOW), (
        "a component without a deploy workflow must be declared with the workflow that deploys it"
    )


def test_every_component_has_the_deploy_workflow_the_deploy_task_starts_named_by_the_folder(
    stand, tmp_path
):
    stand.add("gh")
    result = run_task(stand, "deploy", tmp_path, usage_component="services/status")
    assert result.returncode == 0, result.stderr
    assert stand.calls("gh") == ["workflow run deploy-status.yml"]


def test_the_run_task_serves_only_a_workspace_of_the_monorepo(stand, tmp_path):
    import json

    stand.add("npm")
    workspaces = json.loads((MONOREPO / "package.json").read_text())["workspaces"]
    assert "www" in workspaces
    result = run_task(stand, "run", tmp_path, usage_folder="www")
    assert result.returncode == 0
    assert stand.calls("npm") == ["run dev --workspace www"]
    for folder in workspaces:
        assert (MONOREPO / folder / "package.json").is_file(), folder


# ---- links:check, vulnerabilities:scan -----------------------------------------------------------


def test_the_link_check_finds_a_dead_relative_link(tmp_path):
    (tmp_path / "ok.md").write_text("[a](other.md)\n")
    (tmp_path / "other.md").write_text("x\n")
    command = commands_of("links:check")[0]
    clean = subprocess.run(
        ["bash", "-c", command],
        cwd=tmp_path,
        capture_output=True,
        text=True,
        check=False,
    )
    assert clean.returncode == 0, clean.stdout
    (tmp_path / "ok.md").write_text("[a](missing.md)\n")
    dead = subprocess.run(
        ["bash", "-c", command],
        cwd=tmp_path,
        capture_output=True,
        text=True,
        check=False,
    )
    assert dead.returncode != 0


def test_the_vulnerability_scan_fails_on_a_finding(stand, tmp_path):
    stand.add("trivy")
    run_task(stand, "vulnerabilities:scan", tmp_path)
    (call,) = stand.calls("trivy")
    assert "--exit-code 1" in call and "--scanners vuln" in call
    assert "--skip-dirs third_party" in call


# ---- adr:check -----------------------------------------------------------------------------------------

ADRS_TOML = (MONOREPO / "infrastructure" / "adrs.toml").read_text()
GOOD_ADR = """---
number: 1
title: A decision
status: accepted
date: 2026-12-01
decision-makers:
  - founder
---

# A decision

## Context and Problem Statement

A problem.

## Considered Options

- One

## Decision Outcome

Chosen option: "One", because it is the only one.
"""


def adr_folder(root, name, text):
    folder = root / name
    (folder / "docs" / "adr").mkdir(parents=True)
    (folder / "adrs.toml").write_text(ADRS_TOML)
    (folder / "docs" / "adr" / "0001-a-decision.md").write_text(text)


def test_every_adr_of_a_folder_is_well_formed(stand, tmp_path):
    adr_folder(tmp_path, "good", GOOD_ADR)
    adr_folder(tmp_path, "bad", "garbage\n")
    (tmp_path / "none").mkdir()
    result = run_task(stand, "adr:check", tmp_path, FOLDERS="good bad none")
    assert result.returncode != 0, (
        "a malformed record in one folder fails the task for all"
    )
    assert "bad" in result.stderr + result.stdout


def test_every_adr_of_a_folder_is_well_formed_passes_when_well_formed(stand, tmp_path):
    adr_folder(tmp_path, "good", GOOD_ADR)
    (tmp_path / "none").mkdir()
    result = run_task(stand, "adr:check", tmp_path, FOLDERS="good none")
    assert result.returncode == 0, result.stdout + result.stderr


def test_every_adr_of_a_folder_is_well_formed_runs_in_the_root_check():
    assert "adr:check" in TASKS["root:check"]["depends"]


# ---- the tasks the workflows run ---------------------------------------------------------------

WORKFLOWS = MONOREPO / ".github"


def folder_tasks(folder, root=MONOREPO):
    """The tasks of one folder, as `//<folder>:<task>` addresses them: its `mise.toml` and
    the files of its `mise-tasks/`, `_default` naming the group itself."""
    base = root / folder if folder else root
    names = set()
    config = base / "mise.toml"
    if config.is_file():
        names |= set(tomllib.loads(config.read_text()).get("tasks", {}))
    tasks = base / "mise-tasks"
    for path in tasks.rglob("*") if tasks.is_dir() else ():
        if path.is_file() and not path.suffix:
            inner = list(path.relative_to(tasks).parts)
            if inner[-1] == "_default":
                inner.pop()
            names.add(":".join(inner))
    return names


def task_exists(name, folders, root=MONOREPO):
    """A name with `//<folder>:` is looked up in that folder; a bare name in any folder the
    file runs commands in (its `working-directory:` values) or at the root."""
    if name.startswith("//"):
        folder, _, task = name[2:].partition(":")
        return task in folder_tasks(folder, root)
    return any(name in folder_tasks(folder, root) for folder in folders | {""})


def workflow_task_faults(text, root=MONOREPO, where="workflow"):
    folders = set(re.findall(r"working-directory:\s*['\"]?([\w./-]+)", text))
    faults = []
    for name in re.findall(r"mise run ([^\s\"'`|;&)]+)", text):
        if "$" not in name and not task_exists(name, folders, root):
            faults.append(
                f"{where}: `mise run {name}` names no task; write `//<folder>:{name}` or fix the name"
            )
    for block in re.split(r"\n\s*uses: \./\.github/workflows/check\.yml", text)[1:]:
        block = re.split(r"\n  \S", block, maxsplit=1)[0]
        folder = re.search(r"\n\s+folder:\s*['\"]?([^\s'\"]+)", block)
        task = re.search(r"\n\s+task:\s*['\"]?([^\s'\"]+)", block)
        if not folder or "${{" in folder.group(1):
            continue
        name = task.group(1) if task else "check"
        if "${{" in name:
            continue
        address = name if name.startswith("//") else f"//{folder.group(1)}:{name}"
        if not task_exists(address, set(), root):
            faults.append(
                f"{where}: check.yml is asked for `{address}`, which is no task"
            )
    return faults


def test_every_task_a_workflow_runs_exists():
    faults = []
    for path in sorted(WORKFLOWS.rglob("*.yml")):
        faults += workflow_task_faults(
            path.read_text(), where=str(path.relative_to(MONOREPO))
        )
    assert not faults, "\n".join(faults)


def test_every_task_a_workflow_runs_exists_detects_violation(tmp_path):
    (tmp_path / "shared" / "mise-tasks" / "components").mkdir(parents=True)
    (tmp_path / "shared" / "mise-tasks" / "components" / "promote").write_text("")
    (tmp_path / "mise.toml").write_text('[tasks.check]\nrun = "true"\n')
    good = "run: mise run //shared:components:promote x\nrun: mise run check\n"
    assert workflow_task_faults(good, tmp_path) == []
    assert workflow_task_faults('run: mise run components:promote "$C"\n', tmp_path)
    caller = (
        "jobs:\n  a:\n    uses: ./.github/workflows/check.yml\n"
        "    with:\n      folder: shared\n      task: components:show\n"
    )
    assert workflow_task_faults(caller, tmp_path)
    assert workflow_task_faults(caller.replace("show", "promote"), tmp_path) == []
