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
    return run_commands(stand, commands_of(name), cwd, **env)


def run_commands(stand, commands, cwd, **env):
    result = None
    for command in commands:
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


def clean_faults(stand, repo, commands):
    """The paths a clean by `commands` removes that it must keep, or keeps that it must remove."""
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
    result = run_commands(stand, commands, repo)
    assert result.returncode == 0, result.stderr
    assert stand.calls("bazelisk") == ["clean"]
    return [n for n in removed if (repo / n).exists()] + [
        n for n in kept + ["docs/.cache"] if not (repo / n).exists()
    ]


def test_clean_removes_only_the_caches(stand, repo):
    assert clean_faults(stand, repo, commands_of("clean")) == []


def test_clean_removes_only_the_caches_detects_violation(stand, repo):
    careless = [
        c.replace(" ':(exclude,glob)third_party/**'", "") for c in commands_of("clean")
    ]
    assert careless != commands_of("clean")
    assert clean_faults(stand, repo, careless) == ["third_party/p/.cache/x"]


def test_clean_removes_only_the_caches_tracked_file_inside(stand, repo):
    stand.add("bazelisk")
    (repo / ".cache").mkdir()
    (repo / ".cache" / "tracked.txt").write_text("x")
    git(repo, "add", "-f", ".cache/tracked.txt")
    run_task(stand, "clean", repo)
    assert (repo / ".cache" / "tracked.txt").exists()


# ---- git:tidy -------------------------------------------------------------------------------


def tidy_survivors(stand, tmp_path, commands):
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
    result = run_commands(stand, commands, clone)
    branches = git(clone, "branch", "--format=%(refname:short)").stdout.split()
    return result.returncode, sorted(branches), worktree.exists()


def test_tidy_removes_only_branches_whose_remote_is_gone(stand, tmp_path):
    assert tidy_survivors(stand, tmp_path, commands_of("git:tidy")) == (
        0,
        ["alive", "local-only", "main"],
        False,
    )


def test_tidy_removes_only_branches_whose_remote_is_gone_detects_violation(
    stand, tmp_path
):
    everything = [
        c.replace('$2 == "[gone]"', '$2 != "[gone]"') for c in commands_of("git:tidy")
    ]
    assert everything != commands_of("git:tidy")
    assert tidy_survivors(stand, tmp_path, everything) != (
        0,
        ["alive", "local-only", "main"],
        False,
    )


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


def hook_calls(formatters, repo, commands):
    stage(repo, **{"a.toml": "a = 1\n", "b.py": "x = 1\n", "c.md": "# c\n"})
    result = run_commands(formatters, commands, repo)
    assert result.returncode == 0, result.stderr
    return {t: formatters.calls(t) for t in ("taplo", "ruff", "prettier")}


HOOK_CALLS = {
    "taplo": ["fmt --check a.toml"],
    "ruff": ["check b.py", "format --check b.py"],
    "prettier": ["--check --ignore-unknown a.toml b.py c.md"],
}


def test_the_pre_commit_hook_gives_each_formatter_only_its_files(formatters, repo):
    assert hook_calls(formatters, repo, commands_of("pre-commit")) == HOOK_CALLS


def test_the_pre_commit_hook_gives_each_formatter_only_its_files_detects_violation(
    formatters, repo
):
    unfiltered = [
        c.replace("grep -E '\\.toml$' | ", "") for c in commands_of("pre-commit")
    ]
    assert unfiltered != commands_of("pre-commit")
    calls = hook_calls(formatters, repo, unfiltered)
    assert calls["taplo"] != HOOK_CALLS["taplo"]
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


HOOKS = ("pre-commit", "commit-msg", "pre-push", "post-merge")


def hooks_not_installed(repo, commands):
    """The hooks that running `commands` in `repo` leaves missing or not executable."""
    stand = StandIns(repo.parent / "stand")
    result = run_commands(stand, commands, repo)
    assert result.returncode == 0, result.stderr
    missing = []
    for hook in HOOKS:
        path = repo / ".git" / "hooks" / hook
        if not (path.is_file() and os.access(path, os.X_OK)):
            missing.append(hook)
        else:
            assert f"mise run {hook}" in path.read_text() or hook in path.read_text()
    return missing


def test_every_installed_hook_names_a_task_that_exists_four_hooks(repo):
    assert hooks_not_installed(repo, commands_of("hooks:install")) == []


def test_every_installed_hook_names_a_task_that_exists_four_hooks_detects_violation(
    repo,
):
    kept = [c for c in commands_of("hooks:install") if "post-merge" not in c]
    assert len(kept) == len(HOOKS) - 1
    assert hooks_not_installed(repo, kept) == ["post-merge"]


def tasks_not_found(commands):
    return [c for c in commands if c.rsplit("--task ", 1)[1].strip() not in TASKS]


def test_every_installed_hook_names_a_task_that_exists():
    assert tasks_not_found(commands_of("hooks:install")) == []


def test_every_installed_hook_names_a_task_that_exists_detects_violation():
    renamed = [
        c.replace("--task pre-push", "--task no-such-task")
        for c in commands_of("hooks:install")
    ]
    assert tasks_not_found(renamed) == [
        "mise generate git-pre-commit --write --hook pre-push --task no-such-task"
    ]


# ---- setup, update ------------------------------------------------------------------------------


SETUP_CALLS = {
    "mise": ["install", "run hooks:install", "run //shared:setup"],
    "bazelisk": ["fetch //..."],
}


def setup_calls(stand, tmp_path, commands):
    for tool in SETUP_CALLS:
        stand.add(tool)
    # Both tools are the stand-ins: the commands are run as the task lists them, in order.
    for command in commands:
        assert stand.run(["bash", "-c", command], cwd=tmp_path).returncode == 0
    return {tool: stand.calls(tool) for tool in SETUP_CALLS}


def test_setup_runs_its_steps_in_order(stand, tmp_path):
    assert setup_calls(stand, tmp_path, commands_of("setup")) == SETUP_CALLS


def test_setup_runs_its_steps_in_order_detects_violation(stand, tmp_path):
    reversed_steps = list(reversed(commands_of("setup")))
    assert setup_calls(stand, tmp_path, reversed_steps) != SETUP_CALLS


UPDATE_CALLS = {
    "bazelisk": ["mod deps --lockfile_mode=update"],
    "uv": ["lock"],
    "pnpm": ["import"],
    "mise": ["lock", "run generate"],
}


def update_faults(stand, tmp_path, commands):
    """Why `commands` do not refresh the locks and then regenerate, or [] when they do."""
    for tool in [*UPDATE_CALLS, "npm"]:
        stand.add(tool)
    faults = []
    if commands[-1] != "mise run generate":
        faults.append("the generated files come last")
    for command in commands:
        assert stand.run(["bash", "-c", command], cwd=tmp_path).returncode == 0
    for tool, calls in UPDATE_CALLS.items():
        if stand.calls(tool) != calls:
            faults.append(f"{tool}: {stand.calls(tool)}")
    steps = [c.split()[0] for c in commands]
    if steps.index("pnpm") < steps.index("npm"):
        faults.append("the pnpm lock is imported before the npm lock it follows")
    return faults


def test_update_regenerates_the_files_after_the_locks(stand, tmp_path):
    assert update_faults(stand, tmp_path, commands_of("update")) == []


def test_update_regenerates_the_files_after_the_locks_detects_violation(
    stand, tmp_path
):
    commands = commands_of("update")
    generate_first = [commands[-1], *commands[:-1]]
    assert "the generated files come last" in update_faults(
        stand, tmp_path, generate_first
    )
    pnpm_first = [c for c in commands if c.startswith("pnpm")] + [
        c for c in commands if not c.startswith("pnpm")
    ]
    assert "the pnpm lock is imported before the npm lock it follows" in update_faults(
        StandIns(tmp_path / "other"), tmp_path, pnpm_first
    )


# ---- release:prepare, deploy, run: the components they name -----------------------------------------


def components():
    import json

    config = json.loads((MONOREPO / "release-please-config.json").read_text())
    manifest = json.loads((MONOREPO / ".release-please-manifest.json").read_text())
    return list(config["packages"]), manifest


def component_faults(root, folders, manifest):
    faults = []
    if sorted(folders) != sorted(manifest):
        faults.append("config and manifest name different folders")
    for folder in folders:
        build = root / folder / "BUILD.bazel"
        if not build.is_file() or "component(" not in build.read_text():
            faults.append(f"{folder} has no //{folder}:component to promote")
    return faults


def test_every_component_has_a_manifest_entry_and_a_build_target():
    folders, manifest = components()
    assert folders
    assert component_faults(MONOREPO, folders, manifest) == []


def test_every_component_has_a_manifest_entry_and_a_build_target_detects_violation(
    tmp_path,
):
    (tmp_path / "a").mkdir()
    (tmp_path / "a" / "BUILD.bazel").write_text('component(name = "a")\n')
    (tmp_path / "b").mkdir()
    (tmp_path / "b" / "BUILD.bazel").write_text("# no target\n")
    assert component_faults(tmp_path, ["a", "b", "c"], {"a": "1", "b": "1"}) == [
        "config and manifest name different folders",
        "b has no //b:component to promote",
        "c has no //c:component to promote",
    ]


def release_call(stand, tmp_path, commands):
    stand.add("release-please")
    result = run_commands(
        stand, commands, tmp_path, usage_component="services/status", GH_TOKEN="t"
    )
    assert result.returncode == 0, result.stderr
    (call,) = stand.calls("release-please")
    return call


def release_faults(call):
    expected = (
        "--target-branch=green/services/status",
        "--config-file=release-please-config.json",
        "--manifest-file=.release-please-manifest.json",
    )
    return [flag for flag in expected if flag not in call]


def test_a_release_pull_request_is_made_from_the_green_ref_of_the_component(
    stand, tmp_path
):
    call = release_call(stand, tmp_path, commands_of("release:prepare"))
    assert release_faults(call) == []


def test_a_release_pull_request_is_made_from_the_green_ref_of_the_component_detects_violation(
    stand, tmp_path
):
    from_main = [
        c.replace('"green/${usage_component}"', "main")
        for c in commands_of("release:prepare")
    ]
    assert from_main != commands_of("release:prepare")
    call = release_call(stand, tmp_path, from_main)
    assert release_faults(call) == ["--target-branch=green/services/status"]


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


def not_workspaces(root, workspaces):
    return [f for f in workspaces if not (root / f / "package.json").is_file()]


def run_call(stand, tmp_path, commands):
    stand.add("npm")
    result = run_commands(stand, commands, tmp_path, usage_folder="www")
    assert result.returncode == 0
    return stand.calls("npm")


def test_the_run_task_serves_only_a_workspace_of_the_monorepo(stand, tmp_path):
    import json

    workspaces = json.loads((MONOREPO / "package.json").read_text())["workspaces"]
    assert "www" in workspaces
    assert run_call(stand, tmp_path, commands_of("run")) == ["run dev --workspace www"]
    assert not_workspaces(MONOREPO, workspaces) == []


def test_the_run_task_serves_only_a_workspace_of_the_monorepo_detects_violation(
    stand, tmp_path
):
    (tmp_path / "site").mkdir()
    (tmp_path / "site" / "package.json").write_text("{}")
    assert not_workspaces(tmp_path, ["site", "gone"]) == ["gone"]
    unscoped = [
        c.replace(' --workspace "${usage_folder}"', "") for c in commands_of("run")
    ]
    assert unscoped != commands_of("run")
    assert run_call(stand, tmp_path, unscoped) != ["run dev --workspace www"]


# ---- links:check, vulnerabilities:scan -----------------------------------------------------------


def link_check_finds_dead_link(tmp_path, command):
    (tmp_path / "ok.md").write_text("[a](other.md)\n")
    (tmp_path / "other.md").write_text("x\n")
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
    return dead.returncode != 0


def test_the_link_check_finds_a_dead_relative_link(tmp_path):
    assert link_check_finds_dead_link(tmp_path, commands_of("links:check")[0])


def test_the_link_check_finds_a_dead_relative_link_detects_violation(tmp_path):
    command = commands_of("links:check")[0]
    blind = command.replace("'**/*.md'", "'**/*.nothing'")
    assert blind != command
    assert not link_check_finds_dead_link(tmp_path, blind)


def scan_faults(stand, tmp_path, commands):
    stand.add("trivy")
    run_commands(stand, commands, tmp_path)
    (call,) = stand.calls("trivy")
    wanted = ("--exit-code 1", "--scanners vuln", "--skip-dirs third_party")
    return [flag for flag in wanted if flag not in call]


def test_the_vulnerability_scan_fails_on_a_finding(stand, tmp_path):
    assert scan_faults(stand, tmp_path, commands_of("vulnerabilities:scan")) == []


def test_the_vulnerability_scan_fails_on_a_finding_detects_violation(stand, tmp_path):
    reports_only = [
        c.replace("--exit-code 1", "--exit-code 0")
        for c in commands_of("vulnerabilities:scan")
    ]
    assert reports_only != commands_of("vulnerabilities:scan")
    assert scan_faults(stand, tmp_path, reports_only) == ["--exit-code 1"]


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


def adr_check(stand, tmp_path, commands):
    adr_folder(tmp_path, "good", GOOD_ADR)
    adr_folder(tmp_path, "bad", "garbage\n")
    (tmp_path / "none").mkdir()
    return run_commands(stand, commands, tmp_path, FOLDERS="good bad none")


def test_every_adr_of_a_folder_is_well_formed(stand, tmp_path):
    result = adr_check(stand, tmp_path, commands_of("adr:check"))
    assert result.returncode != 0, (
        "a malformed record in one folder fails the task for all"
    )
    assert "bad" in result.stderr + result.stdout


def test_every_adr_of_a_folder_is_well_formed_detects_violation(stand, tmp_path):
    forgiving = [c.replace("|| status=1", "|| true") for c in commands_of("adr:check")]
    assert forgiving != commands_of("adr:check")
    assert adr_check(stand, tmp_path, forgiving).returncode == 0, (
        "a task that forgets a failed folder passes a malformed record"
    )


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


# ---- typedCodeAndCueAreCheckedAtTheCommitMoment -----------------------------------------------
# A bridge: the link between a verification and its test is still read from the Python tests; the
# lane of shared/ moves it to `fitness()` of shared/core and deletes this one.

TYPED_PARTS = (
    "tsc -p tsconfig.json",
    "oxlint --deny-warnings",
    "cue fmt --check",
    "cue vet",
    "bin/vet.ts",
    "npm test",
)


def typed_check_faults(tasks):
    """What the commit moment of the monorepo does not run of the typed code and of CUE."""
    faults = []
    if "typed:check" not in tasks["root:check"]["depends"]:
        faults.append("root:check does not depend on typed:check")
    commands = " ".join(commands_of_in(tasks, "typed:check"))
    faults += [
        f"typed:check does not run {part}"
        for part in TYPED_PARTS
        if part not in commands
    ]
    return faults


def commands_of_in(tasks, name):
    run = tasks[name]["run"]
    return [run] if isinstance(run, str) else list(run)


def test_typed_code_and_cue_are_checked_at_the_commit_moment():
    assert typed_check_faults(TASKS) == []


def test_typed_code_and_cue_are_checked_at_the_commit_moment_detects_violation():
    without_cue = {
        **TASKS,
        "typed:check": {
            "run": [c for c in commands_of("typed:check") if "cue vet" not in c]
        },
    }
    assert typed_check_faults(without_cue) == ["typed:check does not run cue vet"]
    unwired = {**TASKS, "root:check": {"depends": []}}
    assert typed_check_faults(unwired) == ["root:check does not depend on typed:check"]
