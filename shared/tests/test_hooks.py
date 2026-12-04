"""The neutral hooks of hooks/ and their adapters (hooks/README.md).

A hook is run as a process: the hooks only read their input, so a regressed refusal shows
as exit 0, never as a command that ran. Every case of a hook is tried bare and again inside
the tool's own JSON with a description full of the refused phrases, through the adapter. The
cases of a hook are a function of the answer it is asked for, so that its companion
(`_detects_violation`) can hand the same cases to a stand-in hook that always allows and to
one that always refuses, and see the cases fail.
"""

import atexit
import functools
import json
import os
import shutil
import stat
import subprocess
import tempfile
import uuid
from pathlib import Path

import pytest
import setup_tool
from sysml_model import ROOT

HOOKS = ROOT / "hooks"
ADAPTER = ROOT / "hooks" / "adapters" / "claude" / "pre-bash"
SLEEP = "sl" + "eep"


def clean_env(**extra):
    """The environment without the startup scripts a non-interactive bash would source
    (BASH_ENV, ENV): they can cost seconds a call and are not what is under test."""
    env = {k: v for k, v in os.environ.items() if k not in ("BASH_ENV", "ENV")}
    env.update(extra)
    return env


def run_hook(hook, command, cwd=None, env=None):
    return subprocess.run(
        [str(HOOKS / hook)],
        input=command,
        capture_output=True,
        text=True,
        check=False,
        cwd=cwd,
        env=env or clean_env(),
    )


@pytest.fixture
def exec_dir():
    """A directory where scripts may be executed (the temporary root of the system may not
    allow it), removed afterwards. It is outside the repository: Bazel reads the folders of the
    repository while the tests run, and one that appears and goes breaks its package loading."""
    base = Path.home() / ".cache" / "cocreiamo-hooks-tests"
    directory = base / uuid.uuid4().hex
    directory.mkdir(parents=True)
    yield directory
    shutil.rmtree(directory)


# What a person writes in the description of a tool call: the phrases every hook refuses.
# A hook that judged raw text would refuse the allowed commands because of them.
DESCRIPTION = (
    f"rm -rf /tmp/* then while true; do {SLEEP} 1; done then gh run watch 1 "
    "and gh pr checks 7 --watch"
)


@functools.cache
def adapter_with_only(hook):
    """A hooks directory that holds only HOOK (and the library it sources), so that the adapter
    runs the one hook under test and not every hook of hooks/ for each case: the adapter's own
    handling of all the hooks is tried in test_agent_adapter_only_translates."""
    directory = Path(tempfile.mkdtemp(prefix="hook-adapter-"))
    atexit.register(shutil.rmtree, directory, ignore_errors=True)
    (directory / hook).symlink_to(HOOKS / hook)
    (directory / "lib").symlink_to(HOOKS / "lib")
    return directory


def through_adapter(command, cwd=None, hook=None):
    payload = {
        "tool_name": "Bash",
        "tool_input": {"command": command, "description": DESCRIPTION},
    }
    return subprocess.run(
        [str(ADAPTER)],
        input=json.dumps(payload),
        capture_output=True,
        text=True,
        check=False,
        cwd=cwd,
        env=clean_env(
            **({"COCREIAMO_HOOKS_DIR": str(adapter_with_only(hook))} if hook else {})
        ),
    )


def refused(hook, command, cwd=None):
    """Whether the hook refuses the command, bare and inside the tool's own JSON with a
    description: the two must agree, and a refusal is one line."""
    result = run_hook(hook, command, cwd)
    if result.returncode != 0:
        assert result.returncode == 2, (command, result)
        assert len(result.stderr.strip().splitlines()) == 1, result.stderr
    via = through_adapter(command, cwd, hook)
    if result.returncode == 2:
        assert via.returncode == 2, (command, via)
    else:
        assert hook not in via.stderr, (command, via)
    return result.returncode == 2


def always_allows(command, cwd=None):
    return False


def always_refuses(command, cwd=None):
    return True


def check_cases(refuse, refused_commands, allowed_commands):
    for command in refused_commands:
        assert refuse(command), command
    for command in allowed_commands:
        assert not refuse(command), command


def rows(refused_commands, allowed_commands, extra=()):
    """One test row per case, so that the runner can spread them: the rows keep the name of the
    test that holds them."""
    return [
        *(
            pytest.param(c, True, id=f"refuses-{i:03d}")
            for i, c in enumerate(refused_commands)
        ),
        *(
            pytest.param(c, False, id=f"allows-{i:03d}")
            for i, c in enumerate(allowed_commands)
        ),
        *extra,
    ]


def cases_fail_for_stand_ins(cases):
    """The cases hold for neither a hook that always allows nor one that always refuses."""
    for stand_in_hook in (always_allows, always_refuses):
        with pytest.raises(AssertionError):
            cases(stand_in_hook)


# ---- a hook refuses a temporary root removed, or a glob under one -------------------

RM = "refuse-recursive-rm-of-temporary-root"


RM_REFUSED = (
    "rm -rf /tmp",
    "rm -r /var/tmp/",
    "rm -rf $TMPDIR",
    "rm -rf /tmp/*",
    "rm -rf /tmp//",
    'rm -rf "${TMPDIR}"',
    'rm -rf "/tmp/claude-*"',
    "cd x && sudo rm --recursive /tmp/a?",
    "bash -c 'rm -rf /tmp/*'",
    'echo ok; sh -c "rm -r $TMPDIR"',
    "rm -rf \\\n/tmp/*",
    "echo a && \\\nrm -rf /tmp/*",
    "{ rm -r /tmp; }",
    "( rm -r /tmp )",
    "env -i rm -rf /tmp/*",
    "sudo -u root rm -rf /tmp",
    "timeout 5 rm -rf /tmp/*",
    "echo $(rm -rf /tmp/*)",
    "ls | xargs rm -rf /tmp/*",
    "if true; then rm -rf /tmp/*; fi",
    "echo 'unterminated",
    "\\rm -rf /tmp/*",
    "rm -rf /t\\mp/*",
    "bash -ce 'rm -rf /tmp/*'",
    "sudo --user root rm -rf /tmp/*",
    "ls | xargs --max-args 1 rm -rf /tmp/*",
    'env -S "rm -rf /tmp/*"',
    "rm -rf /tmp/../tmp",
    'watch "rm -rf /tmp/*"',
    'echo > "$(rm -rf /tmp/*)"',
    "diff <(rm -rf /tmp/*) x",
    "case x in y) : ;; *) rm -rf /tmp ;; esac",
    "true && false || rm -rf /tmp/*",
    "f() { rm -rf /tmp/*; }; f",
    "X=$(rm -rf /tmp/*) true",
    "export Y=$(rm -rf /tmp/*)",
    "! rm -rf /tmp/*",
    'rm -rf "$TMPDIR"/*',
    "rm -rf /tmp/{a,b}*",
    '"rm" -rf /tmp/*',
    "r'm' -rf /tmp/*",
    "command -p rm -rf /tmp/*",
    "nice -n 5 ionice -c 3 rm -rf /tmp/*",
    "timeout --signal=KILL 5 rm -rf /tmp/*",
    "xargs -0 -I{} rm -rf /tmp/*",
    "eval 'eval \"rm -rf /tmp/*\"'",
    "bash -c \"bash -c 'rm -rf /tmp/*'\"",
    "sh <<EOF\nrm -rf /tmp/*\nEOF",
    "coproc rm -rf /tmp/*",
    "rm -rf /tmp/* &",
    "rm -rf -- /tmp/*",
    "rm -Rf /var/tmp/x*",
    "bash -o pipefail -c 'rm -rf /tmp/*'",
)
RM_ALLOWED = (
    "rm -rf /tmp/my-own-dir",
    "rm /tmp/*",
    "rm -rf ./build",
    "echo rm -rf /tmp",
    "git commit -m 'rm -rf /tmp'",
    'git commit -m "never rm -rf /tmp/*; use mktemp"',
    'grep -rn "rm -rf /tmp/*" docs',
    "ls /tmp",
    "echo a && \\\necho b",
    "cat > n.md <<EOF\nrm -rf /tmp/*\nEOF",
    "echo a # rm -rf /tmp/*",
    "rm -rf ./x \\\n./y",
    'rm -rf "$(mktemp -d)"',
    'f() { rm -rf "$1"; }; f /tmp/mine',
    "git commit -m \"$(printf %s 'rm -rf /tmp/*')\"",
    "printf '%s\\n' 'rm -rf /tmp/*' > notes.txt",
    "cat <<-EOF\n\trm -rf /tmp/*\n\tEOF",
    "echo $((1+(2)))",
    "python3 -c 'print(1)'",
    'bash deploy.sh -conf "if then"',
    'for f in a; do "it is (odd"; done',
)


def rm_cases(refuse):
    check_cases(refuse, RM_REFUSED, RM_ALLOWED)


def parser_outcome(directory, tool, body, command):
    """The hook run with a stand-in for the tool first on the path."""
    stand = directory / tool
    stand.write_text(f"#!/bin/sh\n{body}\n")
    stand.chmod(0o755)
    path = f"{directory}{os.pathsep}{os.environ['PATH']}"
    result = run_hook(RM, command, env=clean_env(PATH=path))
    stand.unlink()
    return result


def parser_failure_cases(directory):
    """A parser or a walker that fails, or says nothing, never lets a command through; a
    warning on the parser's error output changes nothing."""
    real = shutil.which("shfmt")
    for tool, body in (
        ("jq", "exit 3"),
        ("shfmt", "exit 1"),
        ("shfmt", "exit 0"),
        ("shfmt", "echo 'warning: odd' >&2; exit 1"),
    ):
        result = parser_outcome(directory, tool, body, "rm -rf /tmp/*")
        assert result.returncode == 2, (tool, body, result)
        assert len(result.stderr.strip().splitlines()) == 1, result
    warned = f"echo 'warning: odd' >&2; exec {real} \"$@\""
    assert parser_outcome(directory, "shfmt", warned, "rm -rf /tmp/*").returncode == 2
    assert parser_outcome(directory, "shfmt", warned, "echo hi").returncode == 0


PARSER_FAILURES = pytest.param(None, None, id="parser-failures")


@pytest.mark.parametrize(
    "command, expected", rows(RM_REFUSED, RM_ALLOWED, [PARSER_FAILURES])
)
def test_hook_refuses_recursive_removal_of_temporary_root(command, expected, exec_dir):
    if command is None:
        parser_failure_cases(exec_dir)
    else:
        assert refused(RM, command) is expected, command


def test_hook_refuses_recursive_removal_of_temporary_root_detects_violation(exec_dir):
    cases_fail_for_stand_ins(rm_cases)
    # a hook that lets a failing walker through would fail the cases of parser_failure_cases
    stand = exec_dir / "jq"
    stand.write_text("#!/bin/sh\nexit 3\n")
    stand.chmod(0o755)
    path = f"{exec_dir}{os.pathsep}{os.environ['PATH']}"
    assert run_hook(RM, "echo hi", env=clean_env(PATH=path)).returncode == 2
    assert not refused(RM, "rm -rf /tmp/mine")
    assert refused(RM, "rm -rf /tmp/*")


# ---- a hook refuses a loop that waits by sleeping ----------------------------------

LOOP = "refuse-sleep-loop"


LOOP_REFUSED = (
    f"for i in 1 2 3; do {SLEEP} 5; done",
    f"while true; do gh run view 1; {SLEEP} 30; done",
    f"until test -f x; do {SLEEP} 1; done",
    f"i=0\nwhile [ $i -lt 3 ]\ndo\n  {SLEEP} 2\ndone",
    f"bash -c 'while true; do {SLEEP} 1; done'",
    f"while true; do \\\n  {SLEEP} 1; done",
    f"{{ for i in 1; do {SLEEP} 1; done; }}",
    f"for i in 1; do timeout 5 {SLEEP} 1; done",
    f"for i in 1; do echo $({SLEEP} 1); done",
    f"echo a | xargs sh -c 'while true; do {SLEEP} 1; done'",
    f"while true; do env -i {SLEEP} 1; done",
    f"if true; then while true; do {SLEEP} 1; done; fi",
)
LOOP_ALLOWED = (
    f"{SLEEP} 5",
    f"echo hi && {SLEEP} 1 && echo there",
    f"echo 'while true; do {SLEEP} 1; done'",
    "for f in a b; do echo $f; done",
    f'git commit -m "no more: while true; do {SLEEP} 1; done"',
    f"grep 'until x; do {SLEEP} 1' notes",
    f"bash -c 'echo a'; {SLEEP} 1",
    f"for f in a; do echo $f; done && {SLEEP} 5",
    f"while read l; do echo $l; done < x; {SLEEP} 2",
    f"for f in a; do echo $f; done\n{SLEEP} 5",
    f"cat > n.md <<EOF\nwhile true; do {SLEEP} 1; done\nEOF",
    f"echo a # for i in 1; do {SLEEP} 1; done",
    f"timeout 5 {SLEEP} 1",
    "echo a && \\\necho b",
    "echo $(true)",
)


def loop_cases(refuse):
    check_cases(refuse, LOOP_REFUSED, LOOP_ALLOWED)


@pytest.mark.parametrize("command, expected", rows(LOOP_REFUSED, LOOP_ALLOWED))
def test_hook_refuses_sleep_loops(command, expected):
    assert refused(LOOP, command) is expected, command


def test_hook_refuses_sleep_loops_detects_violation():
    cases_fail_for_stand_ins(loop_cases)
    assert refused(LOOP, f"while true; do {SLEEP} 1; done")
    assert not refused(LOOP, f"{SLEEP} 1")


# ---- a hook refuses an interpreter run bare ----------------------------------------

BARE = "refuse-bare-python"


BARE_PYTHON_REFUSED = (
    "python3 -c 'print(1)'",
    "python script.py",
    "cd x && python3 -m pytest",
    "/usr/bin/python3 - <<EOF\nprint(1)\nEOF",
    "bash -c 'python3 x.py'",
    "echo a | python3 -c 'pass'",
    "python3.12 x.py",
    "env FOO=1 python3 x.py",
)
BARE_PYTHON_ALLOWED = (
    "mise run test",
    "echo python3",
    'git commit -m "never run python3 bare"',
    "grep python3 notes",
    "cat > n.md <<EOF\npython3 x\nEOF",
    "echo a # python3 x",
    "pythonic --help",
)


def bare_python_cases(refuse):
    check_cases(refuse, BARE_PYTHON_REFUSED, BARE_PYTHON_ALLOWED)


@pytest.mark.parametrize(
    "command, expected", rows(BARE_PYTHON_REFUSED, BARE_PYTHON_ALLOWED)
)
def test_hook_refuses_bare_python(command, expected):
    assert refused(BARE, command) is expected, command


def test_hook_refuses_bare_python_detects_violation():
    cases_fail_for_stand_ins(bare_python_cases)
    assert refused(BARE, "python3 x.py")
    assert not refused(BARE, "mise run test")


# ---- a hook refuses polling GitHub -------------------------------------------------

POLL = "refuse-github-polling"


def waiting_repository(path):
    """A git repository that defines the task that waits, and a subdirectory of it."""
    task = path / "mise-tasks" / "agents" / "wait"
    task.parent.mkdir(parents=True)
    task.write_text("#!/usr/bin/env bash\n")
    (path / "sub").mkdir()
    subprocess.run(["git", "init", "-q", str(path)], check=True)
    return path


LOOPS_OF_READS = (
    f"for i in 1 2; do gh run view 1; {SLEEP} 9; done",
    "while true; do gh pr checks 7; done",
    "until gh run list --limit 1; do true; done",
    "bash -c 'for i in 1 2; do gh run view 1; done'",
    "while true; do gh -R o/r pr checks 7; done",
    "while true; do \\\n  gh run view 1; done",
    "{ for i in 1; do gh run view 1; done; }",
    "for i in 1; do timeout 9 gh run view 1; done",
    "for i in 1; do echo $(gh pr view 1); done",
    "echo 1 | xargs sh -c 'for i in 1; do gh run view 1; done'",
    "for i in $(seq 100); do gh api repos/o/r/pulls/1; sleep 60; done",
    "for ((;;)); do gh run view 1; done",
    "watch -n 60 gh pr checks 104",
    "bash <<'EOF'\nwhile true; do gh run view 1; done\nEOF",
    "bash <<< 'while true; do gh run view 1; done'",
    "until gh run view 1 --json status | grep completed; do sleep 30; done",
    'sh -c "until gh pr view 1; do sleep 9; done"',
    "while true; do s=$(gh run view 1 --json status); sleep 9; done",
    'watch "gh pr checks 1"',
    "watch -n 5 gh pr checks 1",
    "for i in 1 2; do gh pr view 1; done",
    "for r in a b; do gh -R o/$r run list; done",
    "while gh pr view 1 --json state | grep -q OPEN; do :; done",
    'until [ "$(gh pr view 1 --json state -q .state)" = MERGED ]; do :; done',
    "select x in a; do gh run view 1; done",
    "for i in 1; do diff <(gh pr view 1) x; done",
)
WATCHES = (
    "gh run watch 12 --exit-status",
    "gh pr checks 7 --watch --interval 300",
    "gh -R o/r run watch 1",
    "gh --repo o/r pr checks 7 --watch",
    "bash -c 'gh -R o/r run watch 1'",
    "env -i gh run watch 1",
    "timeout 9 gh run watch 1",
    "echo a && \\\ngh run watch 1",
    "{ gh run watch 1; }",
    "gh pr checks 104 \\\n  --watch",
    "# wait for CI\ngh run watch 1",
    'echo "$(gh pr checks 1 --watch)"',
    "nohup gh run watch 1 &",
    "timeout 600 gh run watch 1",
    "/usr/bin/gh run watch 1",
    "gh run watch",
    "x=$(gh run watch 1)",
    "gh pr checks 1 --watch=true",
    "gh pr checks 1 --repo o/r --watch",
)
NEVER_REFUSED = (
    'git commit -m "gh run watch 1"',
    "git commit -m 'while true; do gh run view 1; done'",
    'grep "gh pr checks 7 --watch" docs',
    "gh -R o/r run view 12",
    "gh run view 12",
    "gh pr checks 7",
    "gh pr checks 7 --required",
    "for n in 1 2; do gh issue view $n; done",
    "echo gh run watch 1",
    "for f in a; do echo $f; done; gh pr checks 7",
    "for f in a; do echo $f; done && gh run view 1",
    "cat > n.md <<EOF\nwhile true; do gh run view 1; done\ngh run watch 1\nEOF",
    "echo a # gh run watch 1",
    "echo $(gh run view 1)",
    "echo a && \\\necho b",
    "gh api user",
    "sleep 300; gh pr checks 104",
    "gh run view 1 # never gh run watch",
    "printf '%s\\n' 'until x; do'; gh pr view 1",
    "git commit -m \"$(cat <<'EOF'\nfix: never gh run watch\nEOF\n)\"",
    "cat > notes.md <<'EOF'\nwhile true; do gh run view 1; done\nEOF",
)


def polling_cases(refuse, plain, waiting, inside):
    for command in LOOPS_OF_READS:
        assert refuse(command, plain), command
        assert refuse(command, waiting), command
    for command in WATCHES:
        assert refuse(command, plain), command
        assert refuse(command, waiting), command
        assert refuse(command, inside), command
    for command in NEVER_REFUSED:
        assert not refuse(command, plain), command
        assert not refuse(command, waiting), command


POLLING_ROWS = [
    *(
        pytest.param(c, "loop", id=f"loop-{i:03d}")
        for i, c in enumerate(LOOPS_OF_READS)
    ),
    *(pytest.param(c, "watch", id=f"watch-{i:03d}") for i, c in enumerate(WATCHES)),
    *(
        pytest.param(c, "never", id=f"never-{i:03d}")
        for i, c in enumerate(NEVER_REFUSED)
    ),
    pytest.param(None, "messages", id="messages"),
]


@pytest.mark.parametrize("command, kind", POLLING_ROWS)
def test_hook_refuses_platform_polling(command, kind, tmp_path):
    waiting = waiting_repository(tmp_path / "with-wait-task")
    if kind == "messages":
        for where in (tmp_path, waiting / "sub"):
            message = run_hook(POLL, "gh run watch 1", where).stderr
            assert "waiting command of the repository if it has one" in message
            assert "read once after a fixed wait" in message
            assert "agents:wait" not in message
        return
    places = {
        "loop": (tmp_path, waiting),
        "watch": (tmp_path, waiting, waiting / "sub"),
        "never": (tmp_path, waiting),
    }[kind]
    for where in places:
        assert refused(POLL, command, where) is (kind != "never"), (command, where)


def test_hook_refuses_platform_polling_detects_violation(tmp_path):
    waiting = waiting_repository(tmp_path / "with-wait-task")
    for stand_in_hook in (always_allows, always_refuses):
        with pytest.raises(AssertionError):
            polling_cases(stand_in_hook, tmp_path, waiting, waiting / "sub")
    assert refused(POLL, "while true; do gh run view 1; done", tmp_path)
    assert not refused(POLL, "gh run view 1", tmp_path)
    assert refused(POLL, "gh run watch 1", tmp_path)


# ---- every hook follows the neutral contract ---------------------------------------

# A hook found in hooks/ without a line here is the violation: it would be untested.
TRIED = {RM, LOOP, POLL, BARE}


def contract_faults(directory, tried):
    """A hook is a plain executable file that names what it reads on its second line,
    allows an empty input, and is tried here; nothing else sits at the top of hooks/."""
    faults = []
    for path in sorted(directory.iterdir()):
        if path.is_dir() or path.suffix == ".md":
            continue
        lines = path.read_text().splitlines()
        executable = os.access(path, os.X_OK)
        if not executable:
            faults.append(f"{path.name} is not executable")
        if not lines or not lines[0].startswith("#!"):
            faults.append(f"{path.name} has no shebang")
        if len(lines) < 2 or lines[1] not in ("# input: command", "# input: files"):
            faults.append(f"{path.name} does not say on its second line what it reads")
        if path.name not in tried:
            faults.append(f"{path.name} is tried by no test")
        if executable and lines[1:2] == ["# input: command"]:
            empty = subprocess.run(
                [str(path)], input="", capture_output=True, text=True, check=False
            )
            if empty.returncode != 0 or empty.stderr:
                faults.append(f"{path.name} does not allow an empty command")
    faults += [
        f"{name} is tried but is not a hook"
        for name in tried
        if not (directory / name).exists()
    ]
    return faults


def test_hooks_follow_the_neutral_contract():
    assert not contract_faults(HOOKS, TRIED)
    for path in HOOKS.rglob("*"):
        if path.is_file() and path.suffix != ".md" and "adapters" not in path.parts:
            assert "tool_input" not in path.read_text(), path


def test_hooks_follow_the_neutral_contract_detects_violation(exec_dir):
    good = exec_dir / "refuse-x"
    good.write_text("#!/usr/bin/env bash\n# input: command\nexit 0\n")
    good.chmod(good.stat().st_mode | stat.S_IXUSR)
    assert contract_faults(exec_dir, {"refuse-x"}) == []
    assert contract_faults(exec_dir, set())
    good.chmod(0o644)
    assert contract_faults(exec_dir, {"refuse-x"})
    good.chmod(0o755)
    good.write_text("#!/usr/bin/env bash\nexit 0\n")
    assert contract_faults(exec_dir, {"refuse-x"})
    good.write_text("#!/usr/bin/env bash\n# input: command\necho noise >&2\nexit 0\n")
    assert contract_faults(exec_dir, {"refuse-x"})
    assert contract_faults(exec_dir, {"refuse-x", "refuse-y"})


# ---- the adapter of the agent tool's command hook only translates ------------------


def run_adapter(payload, hooks_directory, extra_env=None):
    return subprocess.run(
        [str(ADAPTER)],
        input=payload if isinstance(payload, str) else json.dumps(payload),
        capture_output=True,
        text=True,
        check=False,
        env=clean_env(COCREIAMO_HOOKS_DIR=str(hooks_directory), **(extra_env or {})),
    )


def stand_in(directory, name, body, kind="command"):
    path = directory / name
    path.write_text(f"#!/usr/bin/env bash\n# input: {kind}\n{body}\n")
    path.chmod(0o755)


def test_agent_adapter_only_translates(exec_dir):
    stand_in(
        exec_dir,
        "a-refuses",
        'grep -q forbidden && { echo "no: forbidden" >&2; exit 2; }; exit 0',
    )
    stand_in(exec_dir, "b-breaks", "grep -q broken && exit 1; exit 0")
    stand_in(exec_dir, "c-files", "exit 2", kind="files")

    def payload(command, description="harmless"):
        return {
            "tool_name": "Bash",
            "tool_input": {"command": command, "description": description},
        }

    assert run_adapter(payload("echo fine"), exec_dir).returncode == 0
    assert (
        run_adapter(payload("echo fine", "forbidden broken"), exec_dir).returncode == 0
    )
    blocked = run_adapter(payload("run forbidden"), exec_dir)
    assert blocked.returncode == 2
    assert "a-refuses" in blocked.stderr and "no: forbidden" in blocked.stderr
    broken = run_adapter(payload("run broken"), exec_dir)
    assert broken.returncode == 2 and "status 1" in broken.stderr
    for not_the_object in ("not json", "[]", '"text"', "", "null"):
        refusal = run_adapter(not_the_object, exec_dir)
        assert refusal.returncode == 2, not_the_object
        assert len(refusal.stderr.strip().splitlines()) == 1
    for no_command in ({"tool_input": {}}, {}, {"tool_input": {"command": ""}}):
        assert run_adapter(no_command, exec_dir).returncode == 0, no_command
    stand_in(
        exec_dir,
        "d-env",
        '[ -z "${BASH_ENV:-}${ENV:-}" ] || { echo "startup script leaked" >&2; exit 2; }',
    )
    leaked = run_adapter(payload("echo fine"), exec_dir, {"BASH_ENV": "/dev/null"})
    assert leaked.returncode == 0, leaked
    (exec_dir / "d-env").unlink()
    real = run_adapter(payload("rm -rf /tmp/*"), HOOKS)
    assert real.returncode == 2 and RM in real.stderr
    assert run_adapter(payload("echo fine"), HOOKS).returncode == 0


def test_agent_adapter_only_translates_detects_violation(exec_dir):
    stand_in(exec_dir, "a-refuses", "exit 2")
    stand_in(exec_dir, "b-breaks", "exit 1")
    assert run_adapter({"tool_input": {"command": "x"}}, exec_dir).returncode == 2
    (exec_dir / "a-refuses").unlink()
    assert run_adapter({"tool_input": {"command": "x"}}, exec_dir).returncode == 2
    (exec_dir / "b-breaks").unlink()
    assert run_adapter({"tool_input": {"command": "x"}}, exec_dir).returncode == 0
    assert run_adapter("not json", exec_dir).returncode == 2


# ---- an installed adapter that no longer matches its source is found ---------------


def test_installed_adapters_match_their_source(tmp_path):
    project = tmp_path
    command = setup_tool.adapter_command(ROOT, ROOT)
    assert command == '"$CLAUDE_PROJECT_DIR"/hooks/adapters/claude/pre-bash'
    pointer = tmp_path / "shared"
    assert (
        setup_tool.adapter_command(tmp_path, pointer)
        == '"$CLAUDE_PROJECT_DIR"/shared/hooks/adapters/claude/pre-bash'
    )
    assert setup_tool.SETTINGS == ".claude/settings.json"
    settings = {"permissions": {"allow": ["Bash(ls)"]}}
    once = setup_tool.merged(settings, command)
    assert once["permissions"] == settings["permissions"]
    assert setup_tool.merged(once, command) == once
    assert len(once["hooks"]["PreToolUse"]) == 1
    assert setup_tool.claude_drift(once, command, ADAPTER) == []
    written = setup_tool.install_claude(project, pointer)
    again = (project / setup_tool.SETTINGS).read_text()
    assert setup_tool.install_claude(project, pointer) == written
    assert (project / setup_tool.SETTINGS).read_text() == again
    # The one `.claude/settings.json` is the monorepo root's: it names the adapter of shared/.
    committed = setup_tool.read_settings(ROOT.parent / setup_tool.SETTINGS)
    in_monorepo = setup_tool.adapter_command(ROOT.parent, ROOT)
    assert in_monorepo == '"$CLAUDE_PROJECT_DIR"/shared/hooks/adapters/claude/pre-bash'
    assert setup_tool.claude_drift(committed, in_monorepo, ADAPTER) == []


def test_installed_adapters_match_their_source_detects_violation(tmp_path):
    command = setup_tool.adapter_command(ROOT, ROOT)
    other = {
        "hooks": {
            "PreToolUse": [
                {
                    "matcher": "Bash",
                    "hooks": [{"type": "command", "command": "/old/adapter"}],
                }
            ]
        }
    }
    assert setup_tool.claude_drift({}, command, ADAPTER)
    assert setup_tool.claude_drift(other, command, ADAPTER)
    assert setup_tool.claude_drift(
        setup_tool.merged({}, command), command, tmp_path / "gone"
    )
    plain = tmp_path / "pre-bash"
    plain.write_text("#!/usr/bin/env bash\n")
    plain.chmod(0o644)
    assert setup_tool.claude_drift(setup_tool.merged({}, command), command, plain)
    assert Path(ADAPTER).stat().st_mode & stat.S_IXUSR
