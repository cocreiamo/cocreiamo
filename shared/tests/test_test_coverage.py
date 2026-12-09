"""Every pytest file of every tests/ folder is run by a target of the package that owns it.

The files are discovered from the tree and each is looked up in the BUILD.bazel of its package, so a new test file
that no target names fails here instead of running nowhere.
"""

import re
from pathlib import Path

MONOREPO = Path(__file__).resolve().parents[2]
SKIPPED = {
    "third_party",
    "node_modules",
    ".cache",
    ".worktrees",
    ".git",
    ".claude",
    "anima",
    "__pycache__",
}


def find_test_files(root):
    return sorted(
        p
        for p in root.rglob("test_*.py")
        if "tests" in p.relative_to(root).parts
        and not SKIPPED & set(p.relative_to(root).parts)
    )


def package_of(path, root):
    for parent in path.parents:
        if (parent / "BUILD.bazel").is_file():
            return parent
        if parent == root:
            break
    return None


def uncovered(root):
    missing = []
    for path in find_test_files(root):
        package = package_of(path, root)
        build = (package / "BUILD.bazel").read_text() if package else ""
        if not re.search(f'"{re.escape(path.name)}"', build):
            missing.append(str(path.relative_to(root)))
    return missing


def test_every_test_file_is_run_by_a_target():
    assert find_test_files(MONOREPO), "no test file found: the root is wrong"
    assert not uncovered(MONOREPO), (
        "test files that no pytest_suite names (add them to the BUILD.bazel of their package)"
    )


def test_every_test_file_is_run_by_a_target_detects_violation(tmp_path):
    (tmp_path / "pkg" / "tests").mkdir(parents=True)
    (tmp_path / "pkg" / "BUILD.bazel").write_text(
        'pytest_suite(hermetic = ["test_a.py"])\n'
    )
    (tmp_path / "pkg" / "tests" / "test_a.py").write_text("")
    (tmp_path / "pkg" / "tests" / "test_b.py").write_text("")
    assert uncovered(tmp_path) == ["pkg/tests/test_b.py"]


def mise_only_module():
    import importlib.util

    spec = importlib.util.spec_from_file_location(
        "mise_only_files",
        MONOREPO / "shared" / "mise-tasks" / "tests" / "mise_only_files.py",
    )
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def listed_but_missing(folder, listed):
    return [name for name in listed if not (folder / name).is_file()]


def test_every_test_file_is_run_by_a_target_or_by_the_test_task_detects_violation(
    tmp_path,
):
    (tmp_path / "tests").mkdir()
    (tmp_path / "tests" / "test_here.py").write_text("")
    assert listed_but_missing(
        tmp_path, ["tests/test_here.py", "tests/test_renamed.py"]
    ) == ["tests/test_renamed.py"]


def test_every_test_file_is_run_by_a_target_or_by_the_test_task():
    """The test task runs exactly the files the build keeps out of Bazel, each of which exists."""
    module = mise_only_module()
    listed = module.mise_only_files((MONOREPO / "shared" / "BUILD.bazel").read_text())
    assert listed, "the build of shared keeps no test out of Bazel"
    assert listed_but_missing(MONOREPO / "shared", listed) == []
    build = 'pytest_suite(\n    hermetic = ["test_a.py"],\n    mise_only = {\n        "test_b.py": "runs bazelisk",\n    },\n)\n'
    assert module.mise_only_files(build) == ["tests/test_b.py"]
    assert module.mise_only_files('pytest_suite(hermetic = ["test_a.py"])') is None
