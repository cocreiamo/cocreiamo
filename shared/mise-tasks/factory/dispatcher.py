"""The local dispatcher of the factory: it wakes agents on the founder's machine.

It reads the local state that the one observer keeps (`.cache/gh/state.json`) and
derives events from it; for each event of a kind that the policy names a role for, and
only while the founder has turned the dispatcher on, it starts one agent, in its own
scope of the user's service manager under a memory limit, with an environment and a home
folder of its own that hold no route to a credential of the forge. It reads nothing else:
where it learns what happened is the file of the observer, never the platform
(`dispatcherNeverPollsTheForge`).

Everything between reading the ledger and writing it runs under one lock, so that two
dispatchers never start one event twice nor pass the concurrency
(`concurrentDispatchersNeverExceedTheLimits`); agents that run are counted from the
service manager's active scopes, never from a process number.

The agent runtime is a port. The policy (`policy/factory.toml`) names the runtime and
holds the command of its adapter; the dispatcher knows no runtime. Preparing the work of
an agent (the files it reads, the files it writes, the privileged step that commits what
it wrote) is the step of the port of TASK-356: here an agent starts in an empty folder
with a prompt that names its role and the event.

The filesystem is still readable by absolute path: the dedicated home is not an isolation
(TASK-373 holds the open decision).

The numbers of the limits are in the model (`dispatcherWakesOneRunPerEvent`,
`agentIsLaunchedUnderMemoryCap`); a test compares the policy with them.
"""

import contextlib
import fcntl
import json
import os
import re
import subprocess
import threading
import time
import tomllib
from pathlib import Path

# The names of the environment that an agent is given from the dispatcher's own. A list
# of what is allowed, never the environment less a list of what is forbidden; the home
# folder and the few names below it are set, never copied (`agentStepHoldsNoForgeToken`).
ALLOWED_ENVIRONMENT = (
    "PATH",
    "USER",
    "LOGNAME",
    "SHELL",
    "LANG",
    "LC_ALL",
    "TERM",
    "TMPDIR",
    "TZ",
)
# What only the command that asks the service manager for a scope is given: the bus it
# talks to. The agent never has them: they lead to the session's keyring and key agents.
LAUNCHER_ENVIRONMENT = (
    "PATH",
    "LANG",
    "LC_ALL",
    "XDG_RUNTIME_DIR",
    "DBUS_SESSION_BUS_ADDRESS",
)
# What a name or a value of an agent's environment must never be.
FORBIDDEN_NAME = re.compile(
    r"TOKEN|SECRET|(^|_)PAT$|PASSWORD|PASSWD|CREDENTIAL|API_KEY|_KEY$|^SSH_AUTH_SOCK$"
    r"|^GPG_AGENT_INFO$|^GIT_ASKPASS$|^ANTHROPIC_|^XDG_RUNTIME_DIR$"
    r"|^DBUS_SESSION_BUS_ADDRESS$",
    re.IGNORECASE,
)
FORBIDDEN_VALUE = re.compile(
    r"gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|bearer\s+\S{16,}",
    re.IGNORECASE,
)
# Files and folders of a home that lead to a credential of a forge or of a key.
HOME_ROUTES = (
    ".ssh",
    ".gnupg",
    ".netrc",
    ".git-credentials",
    ".config/gh/hosts.yml",
    ".config/git/credentials",
    ".config/glab-cli",
    ".local/share/keyrings",
    ".aws",
    ".docker/config.json",
)
HOME_SCAN_FILES = 2000
HOME_SCAN_BYTES = 200_000
# What of the state may reach a prompt: an identifier, never free text.
SAFE = re.compile(r"[A-Za-z0-9][A-Za-z0-9_.:/-]{0,79}")
AGENT_BRANCH = "agent/"
FAILED = ("FAILURE", "ERROR")
SCOPE_PREFIX = "factory-agent-"


# ---- the policy and the switch --------------------------------------------------------------


def load_policy(path):
    return tomllib.loads(Path(path).read_text())


def kill_switch_set(cache):
    """Set unless the founder has turned the dispatcher on: no mark, a mark that cannot
    be read or that says something else all leave it set."""
    try:
        return (Path(cache) / "on").read_text().strip() != "on"
    except OSError, ValueError:
        return True


def turn_on(cache):
    cache = Path(cache)
    cache.mkdir(parents=True, exist_ok=True)
    (cache / "on").write_text("on\n")
    return cache


def turn_off(cache):
    cache = Path(cache)
    (cache / "on").unlink(missing_ok=True)
    return cache


@contextlib.contextmanager
def locked(cache):
    """The one lock of the dispatchers of a machine: held from the reading of the ledger
    to its writing."""
    cache = Path(cache)
    cache.mkdir(parents=True, exist_ok=True)
    with open(cache / "lock", "w") as handle:
        fcntl.flock(handle, fcntl.LOCK_EX)
        try:
            yield
        finally:
            fcntl.flock(handle, fcntl.LOCK_UN)


# ---- events ------------------------------------------------------------------------------


def events_of(state):
    """The events of a state of the observer, as (id, kind, subject) with each part an
    identifier. Two sources: the pull requests of an agent whose checks failed (the
    observer's `prs`), and `events` that the observer may keep for what a pull request
    does not say (a label, an answer). Whatever is not an identifier is dropped."""
    found = []
    for pr in (state.get("prs") or {}).values():
        head = pr.get("head_ref") or ""
        if (
            pr.get("state") == "OPEN"
            and head.startswith(AGENT_BRANCH)
            and (pr.get("checks") or {}).get("state") in FAILED
        ):
            found.append(
                {
                    "id": f"checks-failed:{pr['number']}:{pr.get('head_sha')}",
                    "kind": "checks-failed",
                    "subject": f"pr-{pr['number']}",
                }
            )
    found += [e for e in state.get("events") or [] if isinstance(e, dict)]
    events = []
    for event in found:
        parts = [str(event.get(k)) for k in ("id", "kind", "subject")]
        if all(SAFE.fullmatch(p) for p in parts):
            events.append(dict(zip(("id", "kind", "subject"), parts)))
    return events


def unit_name(event_id):
    return SCOPE_PREFIX + re.sub(r"[^A-Za-z0-9_.-]", "-", event_id)


def prompt_for(event, role):
    return (
        f"You are the {role} of this repository, woken by the event {event['kind']} "
        f"on {event['subject']}.\nThe files prepared for you come with the port of "
        "TASK-356 and are not in your working folder yet: say so in your result and "
        "stop. You have no access to the platform that hosts the repository.\n"
    )


# ---- what an agent is given -----------------------------------------------------------------


def build_env(source, home):
    """The environment of an agent: the allowed names of the source, a home of its own,
    and the configuration that would lead elsewhere pointed at nothing (the platform's
    command line at an empty folder, git at no global or system file, no prompt)."""
    env = {k: source[k] for k in ALLOWED_ENVIRONMENT if k in source}
    env["HOME"] = str(home)
    env["GH_CONFIG_DIR"] = str(Path(home) / ".config" / "gh")
    env["GIT_CONFIG_GLOBAL"] = "/dev/null"
    env["GIT_CONFIG_NOSYSTEM"] = "1"
    env["GIT_TERMINAL_PROMPT"] = "0"
    return env


def launcher_env(source):
    return {k: source[k] for k in LAUNCHER_ENVIRONMENT if k in source}


def env_faults(env):
    """What in an environment may be a credential or the way to one: a name, or a value
    of any name."""
    found = [f"{k}: a name of a credential" for k in env if FORBIDDEN_NAME.search(k)]
    found += [
        f"{k}: a value shaped like a token"
        for k, v in env.items()
        if FORBIDDEN_VALUE.search(str(v))
    ]
    return found


def home_faults(home):
    """What in a home folder is a route to a credential: a known file or folder, a git
    configuration with a credential helper, a file that holds a token."""
    home = Path(home)
    found = [
        f"{route}: a route to a credential"
        for route in HOME_ROUTES
        if (home / route).exists()
    ]
    config = home / ".gitconfig"
    try:
        if "credential" in config.read_text().lower():
            found.append(".gitconfig: a credential helper")
    except OSError:
        pass
    # Only the files directly in the home and in its configuration folder are read for a
    # token, never what the runtime keeps below them (its transcripts grow without limit).
    for folder in (home, home / ".config"):
        try:
            names = sorted(folder.iterdir())[:HOME_SCAN_FILES]
        except OSError:
            continue
        for path in names:
            if not path.is_file() or path.is_symlink():
                continue
            try:
                text = path.read_bytes()[:HOME_SCAN_BYTES].decode("utf-8", "replace")
            except OSError:
                continue
            if FORBIDDEN_VALUE.search(text):
                found.append(f"{path.relative_to(home)}: a token")
    return found


def launch_command(policy, unit, agent_env):
    """The command of an agent: a scope of the user's service manager with its memory
    limit, then, under `env -i`, exactly the environment built for the agent and the
    command of the runtime that the policy names."""
    local = policy["local"]
    adapter = policy["runtime"][local["runtime"]]["command"]
    return [
        "systemd-run",
        "--user",
        "--scope",
        "--quiet",
        "--unit",
        unit,
        "-p",
        f"MemoryMax={local['memory_max_megabytes']}M",
        "--",
        "env",
        "-i",
        *[f"{k}={v}" for k, v in sorted(agent_env.items())],
        *adapter,
    ]


_CHILDREN = []


def start(command, env, prompt, cwd, log):
    """Start an agent and return its pid: the prompt on its standard input, its output
    in a log of the dispatcher's cache. `env` is the launcher's."""
    _CHILDREN[:] = [c for c in _CHILDREN if c.poll() is None]  # reap the ended
    cwd.mkdir(parents=True, exist_ok=True)
    log.parent.mkdir(parents=True, exist_ok=True)
    with open(log, "ab") as out:
        child = subprocess.Popen(
            command,
            env=env,
            cwd=cwd,
            stdin=subprocess.PIPE,
            stdout=out,
            stderr=subprocess.STDOUT,
            start_new_session=True,
        )
    _CHILDREN.append(child)
    child.stdin.write(prompt.encode())
    child.stdin.close()
    return child.pid


def active_scopes():
    """The names of the active scopes of the agents, from the user's service manager.
    A failure to ask raises: not knowing is not zero."""
    done = subprocess.run(
        [
            "systemctl",
            "--user",
            "list-units",
            "--type=scope",
            "--state=active",
            "--plain",
            "--no-legend",
            f"{SCOPE_PREFIX}*",
        ],
        capture_output=True,
        text=True,
        check=True,
    )
    return {
        line.split()[0].removesuffix(".scope")
        for line in done.stdout.splitlines()
        if line.strip()
    }


# ---- one reading of the state --------------------------------------------------------------


def _ledger(cache):
    try:
        return json.loads((Path(cache) / "handled.json").read_text())
    except OSError, ValueError:
        return {}


def _write_ledger(cache, ledger):
    path = Path(cache) / "handled.json"
    temporary = path.with_suffix(f".tmp-{os.getpid()}-{threading.get_ident()}")
    temporary.write_text(json.dumps(ledger, indent=1, sort_keys=True))
    temporary.replace(path)


def tick(
    policy,
    state,
    cache,
    launch=start,
    scopes=active_scopes,
    environ=None,
    say=print,
    now=time.time,
):
    """Read a state once, under the lock. Returns the ids of the events whose agent was
    started.

    An event is written to the ledger, with the name of its scope, before its agent
    starts and is never started again, whatever becomes of the agent: an agent that
    failed to start is reported, not retried, so that the worst of a fault is one event
    without an agent. An agent counts as running while its scope is active, and for the
    grace of the policy after its entry, while its scope may not be there yet."""
    cache = Path(cache)
    if kill_switch_set(cache) or not state:
        return []
    with locked(cache):
        return _tick(policy, state, cache, launch, scopes, environ, say, now)


def _tick(policy, state, cache, launch, scopes, environ, say, now):
    local = policy["local"]
    ledger = _ledger(cache)
    try:
        active = set(scopes())
    except (OSError, subprocess.CalledProcessError) as error:
        say(
            f"the active scopes cannot be read ({error.__class__.__name__}): none started"
        )
        return []
    home = cache / "home"
    (home / ".config" / "gh").mkdir(parents=True, exist_ok=True)
    unsafe = home_faults(home)
    if unsafe:
        say(
            f"the home of the agents holds a route to a credential: none started: {unsafe}"
        )
        return []
    grace = local["start_grace_seconds"]
    moment = now()
    # Every active scope of an agent counts, whoever's ledger it is in; an entry that has
    # no active scope yet counts for the grace after it. An entry of an older form (no
    # unit, no time) counts for nothing.
    young = {
        e.get("unit")
        for e in ledger.values()
        if moment - e.get("started_at", 0) < grace
    }
    running = len(active | (young - {None}))
    environ = os.environ if environ is None else environ
    started = []
    for event in events_of(state):
        role = local.get("roles", {}).get(event["kind"])
        if role is None or event["id"] in ledger:
            continue
        if running >= local["concurrency"]:
            break
        unit = unit_name(event["id"])
        ledger[event["id"]] = {"unit": unit, "started_at": moment}
        _write_ledger(cache, ledger)
        running += 1
        try:
            pid = launch(
                launch_command(policy, unit, build_env(environ, home)),
                launcher_env(environ),
                prompt_for(event, role),
                cache / "runs" / unit,
                cache / "logs" / f"{unit}.log",
            )
        except OSError as error:
            say(f"{event['id']}: not started: {error.__class__.__name__}")
            continue
        started.append(event["id"])
        say(f"{event['id']}: {role} started as {unit} (pid {pid})")
    return started
