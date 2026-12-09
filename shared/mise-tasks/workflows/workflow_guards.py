"""Guard checks of the GitHub workflows of a repository: what no workflow may do, and what an
agent workflow must do (the requirements of requirements/ named workflows-* and agent-jobs-*, the workflow guards).

The workflows are read by a reader of the block style that prettier writes, so that no YAML
library is needed in the repositories that call this through their `shared/` pointer. A file
the reader cannot read is a fault: nothing is assumed about it. Standard library only.

An agent workflow is a file `.github/workflows/agent-*.yml`; its jobs read the kill switch, the
repository variable AGENTS_ENABLED.

Usage: workflow_guards.py [--root DIR]
"""

import argparse
import fnmatch
import re
import sys
from pathlib import Path

AGENT_PREFIX = "agent-"
KILL_SWITCH = "vars.AGENTS_ENABLED == 'true'"
PULL_REQUEST_TRIGGERS = {
    "pull_request",
    "pull_request_review",
    "pull_request_review_comment",
}
# The runners of decision 2026-11-28-no-own-or-larger-runners-for-now: the one place to change.
STANDARD_RUNNERS = {"ubuntu-24.04", "ubuntu-26.04"}
# The first step of every job that runs steps: the audit of its network use and of its process.
HARDEN_RUNNER = "step-security/harden-runner@"
EGRESS_POLICIES = {"audit", "block"}
# Where the organization lists the actions its repositories may use; the owners GitHub owns need no entry.
ALLOWED_LIST = Path("infrastructure") / "source-control" / "organization.tf"
GITHUB_OWNED = {"actions", "github"}
# The job that the rule of main requires (rules.tf of infrastructure names it).
REQUIRED_JOB = "required"
REPORTER = "scheduled-failure.yml"
HEARTBEAT = "heartbeat.yml"
HEARTBEAT_STEP = "mise run pipeline:heartbeat"
HEARTBEAT_UNIT = Path("infrastructure") / "monitoring" / "heartbeat.tf"
KEY = re.compile(r"""^('[^']*'|"[^"]*"|[^\s'"#\-][^:]*|-[^\s:][^:]*):(?:\s+(.*))?$""")


class Unreadable(Exception):
    pass


def scalar(value):
    value = value.strip()
    if value[:1] in ("'", '"'):
        end = value.find(value[0], 1)
        return value[1:end] if end > 0 else value
    return re.sub(r"\s+#.*$", "", value)


class Reader:
    def __init__(self, text):
        self.lines = text.splitlines()
        self.at = 0

    def indent(self, line):
        return len(line) - len(line.lstrip(" "))

    def skip(self):
        while self.at < len(self.lines):
            stripped = self.lines[self.at].strip()
            if stripped and not stripped.startswith("#") and stripped != "---":
                return
            self.at += 1

    def node(self, indent):
        self.skip()
        if self.at >= len(self.lines) or self.indent(self.lines[self.at]) < indent:
            return None
        line = self.lines[self.at]
        here = self.indent(line)
        if line.strip() == "-" or line.strip().startswith("- "):
            return self.sequence(here)
        if line.strip()[0] in "[{":
            self.at += 1
            return self.flow(line.strip())
        return self.mapping(here)

    def flow(self, text):
        """A flow collection, kept as its text, to the line that closes it."""
        while text.count("[") + text.count("{") > text.count("]") + text.count("}"):
            if self.at >= len(self.lines):
                raise Unreadable("a flow collection is not closed")
            text += " " + self.lines[self.at].strip()
            self.at += 1
        return text

    def sequence(self, indent):
        items = []
        while True:
            self.skip()
            if self.at >= len(self.lines):
                return items
            line = self.lines[self.at]
            if self.indent(line) != indent or not (
                line.strip() == "-" or line.strip().startswith("- ")
            ):
                return items
            rest = line.strip()[1:].strip()
            if not rest:
                self.at += 1
                items.append(self.node(indent + 1))
            elif KEY.match(rest):
                self.lines[self.at] = " " * (indent + 2) + rest
                items.append(self.mapping(indent + 2))
            elif rest[0] in "[{":
                self.at += 1
                items.append(self.flow(rest))
            else:
                self.at += 1
                items.append(scalar(rest))

    def mapping(self, indent):
        result = {}
        while True:
            self.skip()
            if self.at >= len(self.lines):
                return result
            line = self.lines[self.at]
            if self.indent(line) != indent:
                if self.indent(line) > indent:
                    raise Unreadable(f"line {self.at + 1}: unexpected indent")
                return result
            match = KEY.match(line.strip())
            if not match:
                raise Unreadable(f"line {self.at + 1}: not a key")
            key = scalar(match[1])
            value = (match[2] or "").strip()
            self.at += 1
            if value[:1] in ("|", ">"):
                result[key] = self.block(indent)
            elif value[:1] in ("[", "{"):
                result[key] = self.flow(value)
            elif value and not value.startswith("#"):
                result[key] = self.plain(indent, value)
            else:
                self.skip()
                nested = self.at < len(self.lines) and (
                    self.indent(self.lines[self.at]) > indent
                    or (
                        self.indent(self.lines[self.at]) == indent
                        and self.lines[self.at].strip().startswith("- ")
                    )
                )
                result[key] = self.node(indent) if nested else None

    def plain(self, indent, value):
        text = value
        while self.at < len(self.lines):
            line = self.lines[self.at]
            if line.strip() and self.indent(line) > indent:
                text += " " + line.strip()
                self.at += 1
            elif not line.strip():
                self.at += 1
            else:
                break
        return scalar(text)

    def block(self, indent):
        body = []
        while self.at < len(self.lines):
            line = self.lines[self.at]
            if line.strip() and self.indent(line) <= indent:
                break
            body.append(line)
            self.at += 1
        return "\n".join(body)


def load(text):
    document = Reader(text).node(0)
    if not isinstance(document, dict):
        raise Unreadable("not a mapping")
    return document


def triggers(document):
    on = document.get("on", document.get(True))
    if isinstance(on, dict):
        return set(on)
    if isinstance(on, list):
        return set(on)
    if isinstance(on, str):
        return {t.strip() for t in on.strip("[]").split(",") if t.strip()}
    return set()


def jobs_of(document):
    jobs = document.get("jobs")
    return jobs if isinstance(jobs, dict) else {}


def steps_of(job):
    steps = job.get("steps") if isinstance(job, dict) else None
    return [s for s in steps or [] if isinstance(s, dict)]


def strings_in(value):
    if isinstance(value, str):
        yield value
    elif isinstance(value, dict):
        for key, item in value.items():
            yield key
            yield from strings_in(item)
    elif isinstance(value, list):
        for item in value:
            yield from strings_in(item)


def is_agent_workflow(name):
    return Path(name).name.startswith(AGENT_PREFIX)


def pull_request_target_faults(name, document):
    if "pull_request_target" in triggers(document):
        return [f"{name}: runs on pull_request_target"]
    return []


def shell_expression_faults(name, document):
    """The good case is a shell that holds no expression: what it needs arrives through `env`."""
    faults = []
    for job_id, job in jobs_of(document).items():
        for step in steps_of(job):
            code = step.get("run")
            with_ = step.get("with") if isinstance(step.get("with"), dict) else {}
            script = (
                with_.get("script")
                if str(step.get("uses", "")).startswith("actions/github-script@")
                else None
            )
            for source, body in (("run", code), ("script", script)):
                if isinstance(body, str) and "${{" in body:
                    faults.append(f"{name}: job {job_id} has an expression in {source}")
    return faults


def permissions_ok(value):
    return isinstance(value, dict) or value == "{}"


def permission_faults(name, document):
    faults = []
    if "permissions" not in document:
        faults.append(f"{name}: no permissions at the top")
    elif not permissions_ok(document["permissions"]):
        faults.append(f"{name}: permissions at the top are not a mapping")
    for job_id, job in jobs_of(document).items():
        if not isinstance(job, dict) or "permissions" not in job:
            faults.append(f"{name}: job {job_id} has no permissions")
        elif not permissions_ok(job["permissions"]):
            faults.append(f"{name}: job {job_id} permissions are not a mapping")
    return faults


def timeout_faults(name, document):
    """A job that calls a reusable workflow has no timeout of its own: the called one has."""
    return [
        f"{name}: job {job_id} has no timeout-minutes"
        for job_id, job in jobs_of(document).items()
        if isinstance(job, dict) and "uses" not in job and "timeout-minutes" not in job
    ]


def holds_secrets(job):
    if "environment" in job or "secrets" in job:
        return True
    return any(re.search(r"secrets\.(?!GITHUB_TOKEN\b)", s) for s in strings_in(job))


def agent_checkout_faults(name, document):
    """A job of an agent workflow that holds a secret reads the default branch or nothing."""
    if not is_agent_workflow(name):
        return []
    from_pull_request = bool(triggers(document) & PULL_REQUEST_TRIGGERS)
    allowed_refs = {"${{ github.event.repository.default_branch }}"}
    faults = []
    for job_id, job in jobs_of(document).items():
        if not isinstance(job, dict) or not holds_secrets(job):
            continue
        for step in steps_of(job):
            if not str(step.get("uses", "")).startswith("actions/checkout@"):
                continue
            with_ = step.get("with") if isinstance(step.get("with"), dict) else {}
            if from_pull_request:
                faults.append(
                    f"{name}: job {job_id} holds a secret and checks out on a pull request"
                )
            elif "repository" in with_ or with_.get("ref", None) not in (
                None,
                *allowed_refs,
            ):
                faults.append(
                    f"{name}: job {job_id} holds a secret and checks out another ref"
                )
    return faults


def kill_switch_faults(name, document):
    if not is_agent_workflow(name):
        return []
    return [
        f"{name}: job {job_id} does not read the kill switch"
        for job_id, job in jobs_of(document).items()
        if not isinstance(job, dict) or KILL_SWITCH not in str(job.get("if", ""))
    ]


def runner_faults(name, document):
    """A job that runs a machine names a standard hosted runner; a reusable call has none."""
    faults = []
    for job_id, job in jobs_of(document).items():
        if not isinstance(job, dict) or "uses" in job:
            continue
        if job.get("runs-on") not in STANDARD_RUNNERS:
            faults.append(
                f"{name}: job {job_id} runs on {job.get('runs-on')!r}, not one of "
                f"{sorted(STANDARD_RUNNERS)}; a larger or own runner needs a decision"
            )
    return faults


def merge_queue_faults(name, document):
    """The workflow of the required check runs for pull requests and the merge queue, and its
    required job runs whatever the jobs it needs did."""
    job = jobs_of(document).get(REQUIRED_JOB)
    if not isinstance(job, dict):
        return []
    faults = [
        f"{name}: the required check does not run on {event}"
        for event in ("pull_request", "merge_group")
        if event not in triggers(document)
    ]
    if str(job.get("if", "")).strip() != "always()":
        faults.append(
            f"{name}: job {REQUIRED_JOB} can be skipped; give it if: always()"
        )
    return faults


def hardened_runner_faults(name, document):
    """A job that runs steps starts with the runner hardening, its egress policy named."""
    faults = []
    for job_id, job in jobs_of(document).items():
        steps = steps_of(job)
        if not steps:
            continue
        first = steps[0]
        configuration = first.get("with")
        policy = (
            configuration.get("egress-policy")
            if isinstance(configuration, dict)
            else None
        )
        if not str(first.get("uses", "")).startswith(HARDEN_RUNNER):
            faults.append(
                f"{name}: job {job_id} does not start with {HARDEN_RUNNER[:-1]}"
            )
        elif policy not in EGRESS_POLICIES:
            faults.append(
                f"{name}: job {job_id} gives the runner hardening no egress-policy of "
                f"{sorted(EGRESS_POLICIES)}"
            )
    return faults


def allowed_patterns(text):
    """The patterns of the organization's list of allowed actions, from the text of its unit."""
    block = re.search(r"patterns_allowed\s*=\s*\[(.*?)\]", text, re.DOTALL)
    return re.findall(r'"([^"]+)"', block[1]) if block else []


def used_actions(value):
    """Every `uses` that names an action of a repository: not a local path, not an image."""
    if isinstance(value, dict):
        for key, item in value.items():
            if key == "uses" and isinstance(item, str):
                if not item.startswith(("./", "docker://")):
                    yield item.strip()
            else:
                yield from used_actions(item)
    elif isinstance(value, list):
        for item in value:
            yield from used_actions(item)


def allowed_action_faults(name, document, patterns):
    """An action that no pattern of the organization's list allows, and no GitHub-owned owner."""
    faults = []
    for action in sorted(set(used_actions(document))):
        if action.split("/")[0].lower() in GITHUB_OWNED:
            continue
        if not any(fnmatch.fnmatchcase(action.lower(), p.lower()) for p in patterns):
            faults.append(
                f"{name}: {action.split('@')[0]} is not on the organization's list of "
                f"allowed actions; add `owner/repo@*` to patterns_allowed in "
                f"{ALLOWED_LIST.as_posix()}"
            )
    return faults


def scheduled_failure_faults(name, document):
    """A workflow that runs on a schedule has a job that calls the reusable workflow which opens
    the work record of a failed run; it waits for every other job and runs whatever they did,
    for the schedule only. The good case is declared; a workflow without it is the fault."""
    if "schedule" not in triggers(document) or name == REPORTER:
        return []
    jobs = jobs_of(document)
    callers = {
        job_id: job
        for job_id, job in jobs.items()
        if isinstance(job, dict) and str(job.get("uses", "")).endswith(f"/{REPORTER}")
    }
    if not callers:
        return [
            (
                f"{name}: runs on a schedule and has no job that calls {REPORTER}; add the "
                "job of drift.yml's `failed-run`, so a failed scheduled run opens a work record"
            )
        ]
    faults = []
    for job_id, job in callers.items():
        needs = job.get("needs") or []
        if isinstance(needs, str):
            needs = [n.strip() for n in needs.strip("[]").split(",") if n.strip()]
        needs = set(needs)
        others = set(jobs) - set(callers)
        if others - needs:
            faults.append(
                f"{name}: job {job_id} does not wait for {sorted(others - needs)}; "
                "list every other job in its needs"
            )
        condition = str(job.get("if", ""))
        for part in ("always()", "github.event_name == 'schedule'", "failure"):
            if part not in condition:
                faults.append(f"{name}: the if of job {job_id} lacks {part!r}")
    return faults


def heartbeat_callers(document):
    return {
        job_id: job
        for job_id, job in jobs_of(document).items()
        if isinstance(job, dict) and str(job.get("uses", "")).endswith(f"/{HEARTBEAT}")
    }


def scheduled_heartbeat_faults(name, document):
    """A workflow that runs on a schedule pings its heartbeat at the end of a run that went well:
    a job that calls the reusable workflow, waits for every other job, names its own workflow and
    runs for the schedule only when a job succeeded and none failed; or a step that runs the
    heartbeat task of the platform. The good case is declared; a workflow without it is the fault."""
    if "schedule" not in triggers(document) or name in (REPORTER, HEARTBEAT):
        return []
    jobs = jobs_of(document)
    for job in jobs.values():
        if any(HEARTBEAT_STEP in str(step.get("run", "")) for step in steps_of(job)):
            return []
    callers = heartbeat_callers(document)
    if not callers:
        return [
            (
                f"{name}: runs on a schedule and tells no heartbeat; add the job "
                f"`heartbeat` that calls {HEARTBEAT}, so a schedule that stops is noticed"
            )
        ]
    faults = []
    reporters = {
        job_id
        for job_id, job in jobs.items()
        if isinstance(job, dict) and str(job.get("uses", "")).endswith(f"/{REPORTER}")
    }
    for job_id, job in callers.items():
        needs = job.get("needs") or []
        if isinstance(needs, str):
            needs = [n.strip() for n in needs.strip("[]").split(",") if n.strip()]
        others = set(jobs) - set(callers) - reporters
        if others - set(needs):
            faults.append(
                f"{name}: job {job_id} does not wait for {sorted(others - set(needs))}; "
                "list every other job in its needs"
            )
        condition = str(job.get("if", ""))
        for part in (
            "always()",
            "github.event_name == 'schedule'",
            "contains(needs.*.result, 'success')",
            "!contains(needs.*.result, 'failure')",
        ):
            if part not in condition:
                faults.append(f"{name}: the if of job {job_id} lacks {part!r}")
        given = job.get("with")
        if not isinstance(given, dict) or str(given.get("check")) != Path(name).stem:
            faults.append(
                f"{name}: job {job_id} must pass `check: {Path(name).stem}`, the name of the "
                "check in infrastructure/monitoring/"
            )
    return faults


def heartbeat_table(text):
    """The checks of the scheduled workflows declared in the unit: name to (schedule, grace)."""
    return {
        m.group(1): (m.group(2), int(m.group(3)))
        for m in re.finditer(
            r'"([\w-]+)"\s*=\s*\{\s*schedule\s*=\s*"([^"]+)",\s*grace\s*=\s*(\d+)\s*\}',
            text,
        )
    }


def heartbeat_table_faults(name, document, table):
    """A workflow that calls the heartbeat has a check declared in code, with its cron."""
    if not heartbeat_callers(document):
        return []
    crons = []
    on = document.get("on", document.get(True))
    schedule = on.get("schedule") if isinstance(on, dict) else None
    for entry in schedule if isinstance(schedule, list) else []:
        if isinstance(entry, dict):
            crons.append(str(entry.get("cron")))
    check = table.get(Path(name).stem)
    if check is None:
        return [
            f"{name}: has no check in {HEARTBEAT_UNIT.as_posix()}; declare it there"
        ]
    if crons != [check[0]]:
        return [
            (
                f"{name}: its cron {crons} is not the schedule {check[0]!r} of its check "
                f"in {HEARTBEAT_UNIT.as_posix()}"
            )
        ]
    return []


GUARDS = {
    "pullRequestTarget": pull_request_target_faults,
    "shellExpression": shell_expression_faults,
    "permissions": permission_faults,
    "timeout": timeout_faults,
    "agentCheckout": agent_checkout_faults,
    "killSwitch": kill_switch_faults,
    "hostedRunner": runner_faults,
    "mergeQueue": merge_queue_faults,
    "hardenedRunner": hardened_runner_faults,
    "scheduledFailure": scheduled_failure_faults,
    "scheduledHeartbeat": scheduled_heartbeat_faults,
}
ALLOWED_GUARD = "allowedActions"


def faults_of(guard, name, text, patterns=None, table=None):
    """The faults of one guard in one workflow, or of every guard when none is named. The list of
    allowed actions is read only when its patterns are given."""
    try:
        document = load(text)
    except Unreadable as error:
        return [f"{name}: cannot be read ({error})"]
    if guard == ALLOWED_GUARD:
        return allowed_action_faults(name, document, patterns or [])
    guards = [guard] if guard else list(GUARDS)
    faults = [fault for g in guards for fault in GUARDS[g](name, document)]
    if guard is None and patterns is not None:
        faults += allowed_action_faults(name, document, patterns)
    if guard in (None, "scheduledHeartbeat") and table is not None:
        faults += heartbeat_table_faults(name, document, table)
    return faults


def check_directory(root, guard=None):
    base = Path(root) / ".github"
    directory = base / "workflows"
    listed = Path(root) / ALLOWED_LIST
    patterns = allowed_patterns(listed.read_text()) if listed.is_file() else None
    unit = Path(root) / HEARTBEAT_UNIT
    table = heartbeat_table(unit.read_text()) if unit.is_file() else None
    faults = []
    for path in sorted([*directory.glob("*.yml"), *directory.glob("*.yaml")]):
        faults += faults_of(guard, path.name, path.read_text(), patterns, table)
    # A composite action runs inside the jobs that call it: its steps use actions too.
    if guard in (None, ALLOWED_GUARD) and patterns is not None:
        for path in sorted((base / "actions").glob("*/action.yml")):
            faults += faults_of(
                ALLOWED_GUARD, f"actions/{path.parent.name}", path.read_text(), patterns
            )
    return faults


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--root", default=".")
    arguments = parser.parse_args()
    faults = check_directory(arguments.root)
    for fault in faults:
        print(fault, file=sys.stderr)
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main())
