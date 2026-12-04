"""The tests run side by side: they share nothing unless they declare it, and the workers come
from the capacity declared for the machine class (skills/running-tests/SKILL.md, rule 5)."""

import ast
import re
import tomllib

from sysml_model import ROOT, thresholds

TESTS = ROOT / "tests"
WRITES = {
    "mkdir",
    "write_text",
    "write_bytes",
    "touch",
    "unlink",
    "symlink_to",
    "rmtree",
}
UNIQUE = {"uuid", "tmp_path", "tmp_path_factory", "mkdtemp", "tempfile"}


def shared_name_faults(source):
    """The functions that write below the repository (a path built from ROOT) with no unique
    name: neither a uuid, nor a temporary directory of the runner or of the system."""
    faults = []
    for function in ast.walk(ast.parse(source)):
        if not isinstance(function, ast.FunctionDef):
            continue
        tainted = {"ROOT"}
        for _ in range(3):
            for node in ast.walk(function):
                if isinstance(node, ast.Assign) and tainted & names_in(node.value):
                    tainted |= {t.id for t in node.targets if isinstance(t, ast.Name)}
        written = [
            node.func.value
            for node in ast.walk(function)
            if isinstance(node, ast.Call)
            and isinstance(node.func, ast.Attribute)
            and node.func.attr in WRITES
        ]
        unique = UNIQUE & (names_in(function) | {a.arg for a in function.args.args})
        if any(tainted & names_in(w) for w in written) and not unique:
            faults.append(function.name)
    return faults


def names_in(node):
    return {n.id for n in ast.walk(node) if isinstance(n, ast.Name)}


def test_tests_declare_their_independence():
    faults = {
        path.name: found
        for path in sorted(TESTS.glob("test_*.py"))
        if (found := shared_name_faults(path.read_text()))
    }
    assert not faults, faults


def test_tests_declare_their_independence_detects_violation():
    fixed = "def test_a():\n    (ROOT / '.cache' / 'fixed').mkdir()\n"
    unique = (
        "def test_a():\n    (ROOT / '.cache' / uuid.uuid4().hex).mkdir()\n"
        "def test_b(tmp_path):\n    (tmp_path / 'x').write_text('x')\n"
    )
    assert shared_name_faults(fixed) == ["test_a"]
    assert shared_name_faults(unique) == []


def workers_faults(command, maximum):
    """What is wrong with the worker count a test command asks of pytest-xdist."""
    found = re.findall(r"(?:^|\s)(?:-n|--numprocesses)[ =](\S+)", command)
    faults = [
        f"{count}: not a declared number" for count in found if not count.isdigit()
    ]
    faults += [
        f"{count} workers, over the {maximum} declared"
        for count in found
        if count.isdigit() and int(count) > maximum
    ]
    return faults


def test_workers_follow_the_declared_capacity(model):
    value, unit = thresholds(model)["workersFollowTheDeclaredCapacity"][
        "maxTestWorkers"
    ]
    assert unit is None
    tasks = tomllib.loads((ROOT / "mise.toml").read_text())["tasks"]
    faults = workers_faults(tasks["test"]["run"], int(value))
    assert not faults, faults
    assert re.search(r"-n \d", tasks["test"]["run"]), "the test task runs no workers"


def test_workers_follow_the_declared_capacity_detects_violation():
    assert workers_faults("uv run pytest -n 4 tests", 4) == []
    assert workers_faults("uv run pytest -n auto tests", 4)
    assert workers_faults("uv run pytest -n 8 tests", 4)
    assert workers_faults("uv run pytest --numprocesses=logical", 4)
