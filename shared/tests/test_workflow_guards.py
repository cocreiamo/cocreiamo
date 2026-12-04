"""The guard checks of the workflows: what no workflow may do, and what an agent workflow must do.

Each check runs on the workflows of this repository and finds nothing; its companion hands it
a deliberately wrong workflow and expects the fault to be named.
"""

import re
import tomllib

from sysml_model import ROOT
from workflow_guards import check_directory, faults_of

WORKFLOWS = ROOT.parent / ".github" / "workflows"
TASK = ROOT / "mise-tasks" / "workflows" / "check"
GOOD = """name: Good
on:
  push:
permissions:
  contents: read
jobs:
  build:
    runs-on: ubuntu-24.04
    timeout-minutes: 5
    permissions:
      contents: read
    steps:
      - env:
          TITLE: ${{ github.event.head_commit.message }}
        run: echo "$TITLE"
"""
GOOD_AGENT = """name: Agent
on:
  workflow_dispatch:
permissions: {}
jobs:
  write:
    if: vars.AGENTS_ENABLED == 'true'
    runs-on: ubuntu-24.04
    timeout-minutes: 30
    environment: writer
    permissions:
      contents: read
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ github.event.repository.default_branch }}
          persist-credentials: false
      - env:
          TASK: ${{ inputs.task }}
        run: echo "$TASK"
"""


def passes(guard):
    assert check_directory(ROOT, guard) == []
    assert faults_of(guard, "good.yml", GOOD) == []
    assert faults_of(guard, "agent-good.yml", GOOD_AGENT) == []


def test_workflows_never_run_on_pull_request_target():
    passes("pullRequestTarget")


def test_workflows_never_run_on_pull_request_target_detects_violation():
    for on in ("pull_request_target:", "[push, pull_request_target]"):
        bad = (
            GOOD.replace("  push:\n", f"  {on}\n")
            if on.endswith(":")
            else GOOD.replace("on:\n  push:\n", f"on: {on}\n")
        )
        assert faults_of("pullRequestTarget", "bad.yml", bad)
    assert faults_of("pullRequestTarget", "bad.yml", "name: x\nnot a key\n")


def test_workflow_shell_holds_no_expression():
    passes("shellExpression")


def test_workflow_shell_holds_no_expression_detects_violation():
    inline = GOOD.replace(
        'run: echo "$TITLE"', "run: echo ${{ github.event.pull_request.title }}"
    )
    assert faults_of("shellExpression", "bad.yml", inline)
    block = GOOD.replace(
        'run: echo "$TITLE"',
        "run: |\n          echo start\n          echo ${{ inputs.x }}",
    )
    assert faults_of("shellExpression", "bad.yml", block)
    script = GOOD.replace(
        'run: echo "$TITLE"',
        "uses: actions/github-script@"
        + "a" * 40
        + "\n        with:\n          script: |\n            core.info('${{ github.event.issue.title }}')",
    )
    assert faults_of("shellExpression", "bad.yml", script)


def test_workflows_declare_minimal_permissions():
    passes("permissions")


def test_workflows_declare_minimal_permissions_detects_violation():
    assert faults_of(
        "permissions",
        "bad.yml",
        GOOD.replace("permissions:\n  contents: read\njobs", "jobs"),
    )
    assert faults_of(
        "permissions",
        "bad.yml",
        GOOD.replace(
            "permissions:\n  contents: read\njobs", "permissions: write-all\njobs"
        ),
    )
    assert faults_of(
        "permissions",
        "bad.yml",
        GOOD.replace(
            "permissions:\n  contents: read\njobs", "permissions: read-all\njobs"
        ),
    )
    assert faults_of(
        "permissions",
        "bad.yml",
        GOOD.replace("    permissions:\n      contents: read\n", ""),
    )
    assert faults_of(
        "permissions",
        "bad.yml",
        GOOD.replace(
            "    permissions:\n      contents: read\n", "    permissions: write-all\n"
        ),
    )


def test_every_job_has_timeout():
    passes("timeout")


def test_every_job_has_timeout_detects_violation():
    assert faults_of("timeout", "bad.yml", GOOD.replace("    timeout-minutes: 5\n", ""))
    called = GOOD.replace(
        "    runs-on: ubuntu-24.04\n    timeout-minutes: 5\n",
        "    uses: ./.github/workflows/x.yml\n",
    )
    assert faults_of("timeout", "good.yml", called) == []


def test_agent_jobs_never_check_out_pull_request_code():
    passes("agentCheckout")


def test_agent_jobs_never_check_out_pull_request_code_detects_violation():
    head = GOOD_AGENT.replace(
        "${{ github.event.repository.default_branch }}",
        "${{ github.event.pull_request.head.sha }}",
    )
    assert faults_of("agentCheckout", "agent-bad.yml", head)
    other = GOOD_AGENT.replace(
        "ref: ${{ github.event.repository.default_branch }}", "repository: someone/fork"
    )
    assert faults_of("agentCheckout", "agent-bad.yml", other)
    on_pull_request = GOOD_AGENT.replace("  workflow_dispatch:\n", "  pull_request:\n")
    assert faults_of("agentCheckout", "agent-bad.yml", on_pull_request)
    secret = GOOD_AGENT.replace("    environment: writer\n", "").replace(
        "      - env:\n          TASK",
        "      - env:\n          KEY: ${{ secrets.AGENT_KEY }}\n          TASK",
    )
    assert faults_of(
        "agentCheckout", "agent-bad.yml", secret.replace("default_branch", "head_ref")
    )
    assert faults_of("agentCheckout", "bad.yml", head) == []


def test_agent_jobs_read_kill_switch():
    passes("killSwitch")


def test_agent_jobs_read_kill_switch_detects_violation():
    assert faults_of(
        "killSwitch",
        "agent-bad.yml",
        GOOD_AGENT.replace("    if: vars.AGENTS_ENABLED == 'true'\n", ""),
    )
    assert faults_of(
        "killSwitch", "agent-bad.yml", GOOD_AGENT.replace("'true'", "'false'")
    )
    assert (
        faults_of(
            "killSwitch",
            "bad.yml",
            GOOD_AGENT.replace("    if: vars.AGENTS_ENABLED == 'true'\n", ""),
        )
        == []
    )


def task_faults(mise, task, workflow, pins):
    """The check task, the task of the workflows, the reusable workflow and the pins of the tools."""
    faults = []
    if "workflows:check" not in mise["tasks"]["root:check"].get("depends", []):
        faults.append("the root check task does not run workflows:check")
    for command in ("actionlint", "zizmor", "workflow_guards.py"):
        if command not in task:
            faults.append(f"the workflows task does not run {command}")
    if not re.search(r"(?m)^\s+task: root:check$", workflow):
        faults.append("the workflow of the checks does not run the root check")
    for tool in ("actionlint", "zizmor"):
        version = mise["tools"].get(tool, "")
        if not re.fullmatch(r"\d+\.\d+\.\d+", version):
            faults.append(f"{tool} is not pinned to an exact version")
        if f"[[tools.{tool}]]" not in pins:
            faults.append(f"{tool} is not in the lock file")
    return faults


def test_workflows_checked_as_one():
    root = ROOT.parent
    mise = tomllib.loads((root / "mise.toml").read_text())
    faults = task_faults(
        mise,
        TASK.read_text(),
        (WORKFLOWS / "ci.yml").read_text(),
        (root / "mise.lock").read_text(),
    )
    assert faults == []


def test_workflows_checked_as_one_detects_violation():
    mise = {
        "tasks": {"root:check": {"depends": ["workflows:check"]}},
        "tools": {"actionlint": "1.7.12", "zizmor": "1.33.1"},
    }
    task = "actionlint\nzizmor\nworkflow_guards.py"
    workflow = "      task: root:check\n"
    pins = "[[tools.actionlint]]\n[[tools.zizmor]]\n"
    assert task_faults(mise, task, workflow, pins) == []
    assert task_faults(
        {**mise, "tasks": {"root:check": {"depends": []}}}, task, workflow, pins
    )
    assert task_faults(mise, "actionlint\nzizmor", workflow, pins)
    assert task_faults(mise, task, "", pins)
    assert task_faults(
        {**mise, "tools": {"actionlint": "latest", "zizmor": "1.33.1"}},
        task,
        workflow,
        pins,
    )
    assert task_faults(
        {**mise, "tools": {"actionlint": "1.7", "zizmor": "1.33.1"}},
        task,
        workflow,
        pins,
    )
    assert task_faults(mise, task, workflow, "[[tools.actionlint]]\n")


def test_workflows_run_on_standard_hosted_runners():
    passes("hostedRunner")


def test_workflows_run_on_standard_hosted_runners_detects_violation():
    for runner in ("ubuntu-latest-16-cores", "self-hosted", "${{ matrix.os }}"):
        bad = GOOD.replace("runs-on: ubuntu-24.04", f"runs-on: {runner}")
        assert faults_of("hostedRunner", "bad.yml", bad)
    assert faults_of(
        "hostedRunner", "bad.yml", GOOD.replace("    runs-on: ubuntu-24.04\n", "")
    )


REQUIRED = """name: Checks
on:
  pull_request:
  merge_group:
permissions: {}
jobs:
  required:
    if: always()
    needs: [build]
    runs-on: ubuntu-24.04
    timeout-minutes: 5
    permissions: {}
    steps:
      - run: "true"
"""


def test_required_checks_run_in_the_merge_queue_and_are_never_skipped():
    passes("mergeQueue")
    assert faults_of("mergeQueue", "checks.yml", REQUIRED) == []
    real = (WORKFLOWS / "ci.yml").read_text()
    assert "\n  required:\n" in real, "the required check of the monorepo moved"


def test_required_checks_run_in_the_merge_queue_and_are_never_skipped_detects_violation():
    for bad in (
        REQUIRED.replace("  merge_group:\n", ""),
        REQUIRED.replace("  pull_request:\n", ""),
        REQUIRED.replace("    if: always()\n", ""),
        REQUIRED.replace("if: always()", "if: success()"),
    ):
        assert faults_of("mergeQueue", "checks.yml", bad)
    real = (WORKFLOWS / "ci.yml").read_text()
    assert faults_of("mergeQueue", "ci.yml", real.replace("  merge_group:\n", "", 1))
