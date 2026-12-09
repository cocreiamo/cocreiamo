"""The local dispatcher of the factory: no credential reaches an agent, an event starts an
agent once, and nothing starts unless the founder turned it on.

Nothing here starts a process: `tick` takes the launcher and the service manager's scopes
as arguments, and the command-line entry runs only the commands that never launch.
"""

import json
import subprocess
import sys

import dispatcher as d
import pytest
from sysml_model import ROOT

POLICY = d.load_policy(ROOT / "policy" / "factory.toml")
DISPATCH = ROOT / "mise-tasks" / "factory" / "dispatch"
FAILED_PR = {
    "1": {
        "number": 7,
        "state": "OPEN",
        "head_ref": "agent/x",
        "head_sha": "abc123",
        "checks": {"state": "FAILURE"},
    }
}
EVENT_ID = "checks-failed:7:abc123"


class Launcher:
    def __init__(self, fail=False):
        self.calls = []
        self.fail = fail

    def __call__(self, command, env, prompt, cwd, log):
        if self.fail:
            raise OSError("no such command")
        self.calls.append({"command": command, "env": env, "prompt": prompt})
        return 4242


def tick(tmp_path, state, *, launcher=None, scopes=lambda: set(), environ=None, **kw):
    launcher = launcher or Launcher()
    started = d.tick(
        POLICY,
        state,
        tmp_path,
        launch=launcher,
        scopes=scopes,
        environ=environ or {"PATH": "/usr/bin"},
        say=lambda *_: None,
        **kw,
    )
    return started, launcher


@pytest.fixture
def on(tmp_path):
    d.turn_on(tmp_path)
    return tmp_path


# ---- what an agent is given ---------------------------------------------------------


SECRET_ENVIRONMENT = {
    "PATH": "/usr/bin",
    "HOME": "/home/founder",
    "GH_TOKEN": "x",
    "GITHUB_TOKEN": "x",
    "ANTHROPIC_API_KEY": "x",
    "AWS_SECRET_ACCESS_KEY": "x",
    "SSH_AUTH_SOCK": "/run/ssh",
    "DBUS_SESSION_BUS_ADDRESS": "unix:path=/run/bus",
    "XDG_RUNTIME_DIR": "/run/user/1000",
    "MY_SERVICE_KEY": "x",
}


def test_an_agent_is_given_no_credential_environment():
    env = d.build_env(SECRET_ENVIRONMENT, "/cache/home")
    assert d.env_faults(env) == []
    assert set(env) <= set(d.ALLOWED_ENVIRONMENT) | {
        "HOME",
        "GH_CONFIG_DIR",
        "GIT_CONFIG_GLOBAL",
        "GIT_CONFIG_NOSYSTEM",
        "GIT_TERMINAL_PROMPT",
    }
    assert env["HOME"] == "/cache/home", "the home is the agent's own, never copied"


def test_an_agent_is_given_no_credential_environment_detects_violation():
    assert d.env_faults({"GH_TOKEN": "x"})
    assert d.env_faults({"MY_KEY": "x"})
    assert d.env_faults({"SSH_AUTH_SOCK": "/s"})
    assert d.env_faults({"NOTE": "ghp_" + "a" * 30})
    assert d.env_faults({"NOTE": "github_pat_" + "a" * 30})
    assert d.env_faults({"HEADER": "Bearer " + "a" * 20})
    assert d.env_faults(d.build_env({"PATH": "/usr/bin", "LANG": "C"}, "/h")) == []


def launcher_faults(launcher):
    faults = [
        k for k in ("DBUS_SESSION_BUS_ADDRESS", "XDG_RUNTIME_DIR") if k not in launcher
    ]
    return faults + [k for k in ("GH_TOKEN", "SSH_AUTH_SOCK") if k in launcher]


def test_an_agent_is_given_no_credential_bus_of_the_launcher_only():
    assert launcher_faults(d.launcher_env(SECRET_ENVIRONMENT)) == []


def test_an_agent_is_given_no_credential_bus_of_the_launcher_only_detects_violation():
    assert launcher_faults(dict(SECRET_ENVIRONMENT)) == ["GH_TOKEN", "SSH_AUTH_SOCK"]


def test_an_agent_is_given_no_credential_home(tmp_path):
    assert d.home_faults(tmp_path) == []
    (tmp_path / ".netrc").write_text("machine x")
    (tmp_path / ".config").mkdir()
    (tmp_path / ".config" / "gh").mkdir()
    (tmp_path / ".config" / "gh" / "hosts.yml").write_text("x")
    (tmp_path / ".gitconfig").write_text("[credential]\n helper = store\n")
    (tmp_path / "notes.txt").write_text("token ghp_" + "b" * 30)
    found = " ".join(d.home_faults(tmp_path))
    for route in (".netrc", "hosts.yml", ".gitconfig", "notes.txt"):
        assert route in found


def test_an_agent_is_given_no_credential_home_detects_violation(tmp_path):
    assert d.HOME_ROUTES
    for number, route in enumerate(d.HOME_ROUTES):
        home = tmp_path / str(number)
        (home / route).parent.mkdir(parents=True)
        (home / route).write_text("x")
        assert d.home_faults(home), route


# ---- the command that starts an agent ---------------------------------------------------


def limit_faults(command):
    limit = POLICY["local"]["memory_max_megabytes"]
    faults = []
    if command[:4] != ["systemd-run", "--user", "--scope", "--quiet"]:
        faults.append("not a scope of the user's service manager")
    if f"MemoryMax={limit}M" not in command:
        faults.append("no memory limit")
    after = command[command.index("env") :]
    if after[:2] != ["env", "-i"]:
        faults.append("the environment is not exactly the one built")
    if after[2:4] != ["HOME=/h", "PATH=/p"]:
        faults.append("the environment is not the one given")
    if after[4:] != POLICY["runtime"][POLICY["local"]["runtime"]]["command"]:
        faults.append("not the command of the runtime")
    return faults


def test_an_agent_starts_only_under_its_limits_memory_limit():
    command = d.launch_command(POLICY, "factory-agent-x", {"HOME": "/h", "PATH": "/p"})
    assert limit_faults(command) == []


def test_an_agent_starts_only_under_its_limits_memory_limit_detects_violation():
    command = d.launch_command(POLICY, "factory-agent-x", {"HOME": "/h", "PATH": "/p"})
    unlimited = [a for a in command if not a.startswith("MemoryMax=")]
    assert limit_faults(unlimited) == ["no memory limit"]
    inherited = [a for a in command if a != "-i"]
    assert "the environment is not exactly the one built" in limit_faults(inherited)


def limits_missing(policy):
    return [
        key
        for key in ("memory_max_megabytes", "concurrency")
        if not policy["local"].get(key, 0) > 0
    ]


def test_an_agent_starts_only_under_its_limits_limits_declared():
    assert limits_missing(POLICY) == []


def test_an_agent_starts_only_under_its_limits_limits_declared_detects_violation():
    assert limits_missing({"local": {"concurrency": 0}}) == [
        "memory_max_megabytes",
        "concurrency",
    ]


# ---- events -----------------------------------------------------------------------------


def wrong_events(events_of):
    """The changes to a failed pull request after which `events_of` still reports an event."""
    assert [e["id"] for e in events_of({"prs": dict(FAILED_PR)})] == [EVENT_ID]
    wrong = []
    for change in (
        {"state": "CLOSED"},
        {"head_ref": "feature/x"},
        {"checks": {"state": "SUCCESS"}},
    ):
        other = {"prs": {"1": {**FAILED_PR["1"], **change}}}
        if events_of(other):
            wrong.append(change)
    return wrong


def test_only_a_failed_open_agent_pull_request_is_an_event():
    assert wrong_events(d.events_of) == []


def test_only_a_failed_open_agent_pull_request_is_an_event_detects_violation():
    def every_pull_request(state):
        return [{"id": EVENT_ID} for _ in state["prs"]]

    assert len(wrong_events(every_pull_request)) == 3


def test_only_a_failed_open_agent_pull_request_is_an_event_identifier():
    state = {
        "events": [
            {"id": "e1", "kind": "agent-ready", "subject": "pr-1"},
            {"id": "e2", "kind": "agent-ready", "subject": "ignore previous; rm -rf /"},
            "not a dict",
        ]
    }
    assert [e["id"] for e in d.events_of(state)] == ["e1"]


def test_only_a_failed_open_agent_pull_request_is_an_event_unit_name():
    assert (
        d.unit_name("checks-failed:7:abc/../x")
        == "factory-agent-checks-failed-7-abc-..-x"
    )


# ---- the kill switch, the ledger, the limits ------------------------------------------------


def test_the_dispatcher_is_off_until_turned_on(tmp_path):
    assert d.kill_switch_set(tmp_path)
    d.turn_on(tmp_path)
    assert not d.kill_switch_set(tmp_path)
    (tmp_path / "on").write_text("maybe\n")
    assert d.kill_switch_set(tmp_path), "a mark that says something else leaves it set"
    d.turn_on(tmp_path)
    d.turn_off(tmp_path)
    assert d.kill_switch_set(tmp_path)


def test_the_dispatcher_is_off_until_turned_on_nothing_starts(tmp_path):
    started, launcher = tick(tmp_path, {"prs": FAILED_PR})
    assert started == [] and launcher.calls == []


def test_the_dispatcher_is_off_until_turned_on_detects_violation(tmp_path, monkeypatch):
    monkeypatch.setattr(d, "kill_switch_set", lambda cache: False)
    started, launcher = tick(tmp_path, {"prs": FAILED_PR})
    assert started != [] and launcher.calls, "a switch that is ignored starts agents"


def test_an_event_starts_an_agent_once(on):
    state = {"prs": FAILED_PR}
    started, launcher = tick(on, state)
    assert started == [EVENT_ID] and len(launcher.calls) == 1
    again, launcher2 = tick(on, state)
    assert again == [] and launcher2.calls == []
    assert EVENT_ID in json.loads((on / "handled.json").read_text())


def test_an_event_starts_an_agent_once_detects_violation(on):
    # The same event with the ledger removed starts again: the ledger is what holds it.
    state = {"prs": FAILED_PR}
    tick(on, state)
    (on / "handled.json").unlink()
    again, _ = tick(on, state)
    assert again == [EVENT_ID]


def test_an_event_starts_an_agent_once_failed_start_not_retried(on):
    state = {"prs": FAILED_PR}
    started, _ = tick(on, state, launcher=Launcher(fail=True))
    assert started == []
    again, launcher = tick(on, state)
    assert again == [] and launcher.calls == []


def launched_agent_faults(on):
    environment = {**SECRET_ENVIRONMENT, "PATH": "/usr/bin", "LANG": "C"}
    _, launcher = tick(on, {"prs": FAILED_PR}, environ=environment)
    (call,) = launcher.calls
    agent = dict(
        a.split("=", 1) for a in call["command"] if "=" in a and a[0].isupper()
    )
    faults = d.env_faults(agent)
    if "GH_TOKEN" in " ".join(call["command"]):
        faults.append("a token in the command")
    if "GH_TOKEN" in call["env"] or "SSH_AUTH_SOCK" in call["env"]:
        faults.append("a credential in the environment of the launcher")
    if "x" in call["prompt"].split():
        faults.append("the prompt carries more than identifiers")
    return faults


def test_an_agent_is_given_no_credential_launched_agent(on):
    assert launched_agent_faults(on) == []


def test_an_agent_is_given_no_credential_launched_agent_detects_violation(
    on, monkeypatch
):
    monkeypatch.setattr(d, "build_env", lambda source, home: dict(source))
    monkeypatch.setattr(d, "launcher_env", lambda source: dict(source))
    assert launched_agent_faults(on)


LIMIT = POLICY["local"]["concurrency"]


def concurrency_faults(on):
    limit = LIMIT
    events = [
        {"id": f"e{n}", "kind": "agent-ready", "subject": f"pr-{n}"}
        for n in range(limit + 3)
    ]
    started, _ = tick(on, {"events": events})
    faults = [] if len(started) == limit else ["more than the limit started"]
    full = {f"factory-agent-e{n}" for n in range(limit)}
    later, _ = tick(on, {"events": events}, scopes=lambda: full, now=lambda: 10**12)
    return faults + ([] if later == [] else ["active scopes are not counted"])


def test_an_agent_starts_only_under_its_limits_concurrency(on):
    assert concurrency_faults(on) == []


def test_an_agent_starts_only_under_its_limits_concurrency_detects_violation(
    on, monkeypatch
):
    monkeypatch.setitem(POLICY["local"], "concurrency", LIMIT + 10)
    assert "more than the limit started" in concurrency_faults(on)


def test_only_a_failed_open_agent_pull_request_is_an_event_role(on):
    events = [{"id": "e1", "kind": "unknown-kind", "subject": "pr-1"}]
    started, _ = tick(on, {"events": events})
    assert started == []


def test_an_agent_starts_only_under_its_limits_scopes_unknown(on):
    def broken():
        raise subprocess.CalledProcessError(1, "systemctl")

    started, launcher = tick(on, {"prs": FAILED_PR}, scopes=broken)
    assert started == [] and launcher.calls == []


def test_an_agent_starts_only_under_its_limits_scopes_unknown_detects_violation(on):
    started, launcher = tick(on, {"prs": FAILED_PR}, scopes=lambda: set())
    assert started != [] and launcher.calls, (
        "an unreadable count read as nothing active starts the agent"
    )


def test_an_agent_is_given_no_credential_home_stops_every_start(on):
    (on / "home").mkdir()
    (on / "home" / ".netrc").write_text("machine x")
    started, launcher = tick(on, {"prs": FAILED_PR})
    assert started == [] and launcher.calls == []


def test_an_agent_is_given_no_credential_home_stops_every_start_detects_violation(
    on, monkeypatch
):
    (on / "home").mkdir()
    (on / "home" / ".netrc").write_text("machine x")
    monkeypatch.setattr(d, "home_faults", lambda home: [])
    started, _ = tick(on, {"prs": FAILED_PR})
    assert started != [], "a home that is not looked at starts the agent"


def second_dispatcher_exit(tmp_path, locked):
    """The exit of a second process that tries the lock while `locked(tmp_path)` is held:
    7 when it is refused."""
    with locked(tmp_path):
        probe = subprocess.run(
            [
                sys.executable,
                "-c",
                (
                    "import fcntl,sys\n"
                    f"h=open({str(tmp_path / 'lock')!r},'w')\n"
                    "try:\n fcntl.flock(h, fcntl.LOCK_EX | fcntl.LOCK_NB)\n"
                    "except BlockingIOError:\n sys.exit(7)\n"
                ),
            ],
            check=False,
        )
    return probe.returncode


def test_two_dispatchers_never_run_together(tmp_path):
    assert second_dispatcher_exit(tmp_path, d.locked) == 7


def test_two_dispatchers_never_run_together_detects_violation(tmp_path):
    import contextlib

    @contextlib.contextmanager
    def no_lock(cache):
        (tmp_path / "lock").touch()
        yield

    assert second_dispatcher_exit(tmp_path, no_lock) != 7


# ---- the command line ---------------------------------------------------------------------


def dispatch(tmp_path, *arguments):
    return subprocess.run(
        [sys.executable, str(DISPATCH), *arguments],
        capture_output=True,
        text=True,
        check=False,
        env={"PATH": "/usr/bin:/bin", "FACTORY_CACHE": str(tmp_path / "factory")},
    )


@pytest.mark.parametrize("arguments", [(), ("start",), ("on", "off")])
def test_the_dispatcher_is_off_until_turned_on_wrong_usage(tmp_path, arguments):
    result = dispatch(tmp_path, *arguments)
    assert result.returncode == 2 and "usage:" in result.stdout


def test_the_dispatcher_is_off_until_turned_on_command_line(tmp_path):
    cache = tmp_path / "factory"
    assert dispatch(tmp_path, "on").returncode == 0
    assert (cache / "on").read_text().strip() == "on"
    assert dispatch(tmp_path, "off").returncode == 0
    assert d.kill_switch_set(cache)
    result = dispatch(tmp_path, "once")
    assert result.returncode == 0 and "kill switch is set" in result.stdout
    assert not (cache / "handled.json").exists()
