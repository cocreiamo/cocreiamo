"""The guard checks of the workflows: what no workflow may do, and what an agent workflow must do.

Each check runs on the workflows of this repository and finds nothing; its companion hands it
a deliberately wrong workflow and expects the fault to be named.
"""

import re
import tomllib

from sysml_model import ROOT
from workflow_guards import allowed_patterns, check_directory, faults_of

WORKFLOWS = ROOT.parent / ".github" / "workflows"
TASK = ROOT / "mise-tasks" / "workflows" / "check"
GOOD = """name: Good
on:
  push:
defaults:
  run:
    shell: bash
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
defaults:
  run:
    shell: bash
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


def test_every_workflow_step_runs_bash_with_pipefail():
    passes("shell")
    assert check_directory(REPOSITORY, "shell") == []


def test_every_workflow_step_runs_bash_with_pipefail_detects_violation():
    without = GOOD.replace("defaults:\n  run:\n    shell: bash\n", "")
    assert without != GOOD
    assert faults_of("shell", "bad.yml", without)
    for shell in ("sh", "bash -e {0}", "pwsh"):
        step = GOOD.replace(
            "      - env:", f"      - shell: {shell}\n        env:", 1
        )
        assert faults_of("shell", "bad.yml", step), shell
        job = GOOD.replace(
            "    steps:", f"    defaults:\n      run:\n        shell: {shell}\n    steps:", 1
        )
        assert faults_of("shell", "bad.yml", job), shell
    named = GOOD.replace(
        "      - env:", "      - shell: bash --noprofile --norc -eo pipefail {0}\n        env:", 1
    )
    assert faults_of("shell", "good.yml", named) == []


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


# ---- the security workflows --------------------------------------------------------

HARDEN = (
    "      - uses: step-security/harden-runner@a0aec960f8e7f7f2a0335a089fb53d28a4bedeab # v2.24.0\n"
    "        with:\n"
    "          egress-policy: audit\n"
)
HARDENED = GOOD.replace("    steps:\n", "    steps:\n" + HARDEN)
REPOSITORY = ROOT.parent


def test_every_job_hardens_its_runner_first():
    assert check_directory(REPOSITORY, "hardenedRunner") == []
    assert faults_of("hardenedRunner", "good.yml", HARDENED) == []
    called = "name: Caller\non:\n  push:\njobs:\n  build:\n    uses: ./.github/workflows/x.yml\n"
    assert faults_of("hardenedRunner", "good.yml", called) == []


def test_every_job_hardens_its_runner_first_detects_violation():
    assert faults_of("hardenedRunner", "bad.yml", GOOD)
    second = GOOD.replace(
        "    steps:\n", "    steps:\n      - run: echo hello\n" + HARDEN
    )
    assert faults_of("hardenedRunner", "bad.yml", second)
    no_policy = HARDENED.replace(
        "          egress-policy: audit\n", "          disable-sudo: true\n"
    )
    assert faults_of("hardenedRunner", "bad.yml", no_policy)


LISTED = [
    "jdx/mise-action@*",
    "google/osv-scanner-action/osv-scanner-action@*",
    "step-security/harden-runner@*",
]
TF = 'patterns_allowed = [\n  "a/b@*",\n  "c/d/e@*",\n]\nother = ["x/y@*"]\n'


def test_every_action_is_on_the_organizations_allowed_list():
    assert check_directory(REPOSITORY, "allowedActions") == []
    ours = HARDENED + (
        "      - uses: jdx/mise-action@3277a0f272901982804abc53abd93520db809be4 # v5.4.0\n"
        "      - uses: google/osv-scanner-action/osv-scanner-action@32d3cd48 # v2.7.1\n"
        "      - uses: actions/checkout@3d3c42e5 # v7.0.1\n"
        "      - uses: ./local\n"
    )
    assert faults_of("allowedActions", "good.yml", ours, LISTED) == []
    assert allowed_patterns(TF) == ["a/b@*", "c/d/e@*"]


def test_every_action_is_on_the_organizations_allowed_list_detects_violation():
    unlisted = HARDENED + "      - uses: someone/else@0123456789abcdef # v1\n"
    (fault,) = faults_of("allowedActions", "bad.yml", unlisted, LISTED)
    assert "someone/else" in fault and "patterns_allowed" in fault
    subpath = (
        HARDENED + "      - uses: google/osv-scanner-action@0123456789abcdef # v1\n"
    )
    assert faults_of("allowedActions", "bad.yml", subpath, LISTED)


def missing(text, *needles):
    """The needles a workflow text lacks."""
    return [needle for needle in needles if needle not in text]


def schedule_faults(text):
    """What a workflow lacks to run on a pull request and on a schedule."""
    from workflow_guards import load, triggers

    return [
        event
        for event in ("pull_request", "schedule")
        if event not in triggers(load(text))
    ]


def test_parsers_are_fuzzed_on_change_and_weekly():
    from fuzz_workflow_reader import one_input

    text = (WORKFLOWS / "fuzzing.yml").read_text()
    assert schedule_faults(text) == []
    assert missing(text, "google/clusterfuzzlite/actions/run_fuzzers@") == []
    # Each workflow of the repository cut at a few places, and with a few odd bytes put in:
    # nothing but a reported fault may come out of the reader.
    for path in sorted(WORKFLOWS.glob("*.yml")):
        seed = path.read_bytes()
        step = max(1, len(seed) // 25)
        for at in range(0, len(seed), step):
            one_input(seed[:at])
            one_input(seed[:at] + b"\x00[{:- #'\"\t" + seed[at + 1 :])
    for blob in (
        b"",
        b"\xff\xfe",
        b"- - -",
        b"a:\n  - b:\n -c",
        b"{[",
        b"|\n",
        b"? x",
        b"a: |\n",
    ):
        one_input(blob)


def test_parsers_are_fuzzed_on_change_and_weekly_detects_violation():
    text = (WORKFLOWS / "fuzzing.yml").read_text()
    no_schedule = text.replace('  schedule:\n    - cron: "11 3 * * 4"\n', "")
    assert schedule_faults(no_schedule) == ["schedule"]
    assert missing(
        text.replace("run_fuzzers", "run_other"), "clusterfuzzlite/actions/run_fuzzers@"
    )


ZAP = ROOT / "mise-tasks" / "security" / "show-zap-targets"
ZAP_RULES = REPOSITORY / ".github" / "zap" / "rules.tsv"


def zap_targets(tmp_path, config, sites=""):
    import subprocess

    folder = tmp_path / "services" / "a"
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "wrangler.jsonc").write_text(config)
    return subprocess.run(
        ["bash", str(ZAP)],
        check=False,
        cwd=tmp_path,
        env={"PATH": "/usr/bin:/bin", "ZAP_SITE_URLS": sites},
        capture_output=True,
        text=True,
    )


def zap_rule_faults(text):
    """An accepted finding whose line above is not a comment giving its reason."""
    faults = []
    previous = ""
    for number, line in enumerate(text.splitlines(), 1):
        if line.strip() and not line.startswith("#") and not previous.startswith("#"):
            faults.append(f"line {number}: an accepted finding has no reason above it")
        previous = line
    return faults


def test_public_endpoints_are_scanned_dynamically(tmp_path):
    import json

    result = zap_targets(
        tmp_path,
        '{\n  // "AUDIENCE" in a comment is not read\n  "vars": {\n    "AUDIENCE": "https://one.example.test",\n  },\n}\n',
        "https://site.example.test https://other.example.test/path",
    )
    assert result.returncode == 0, result.stderr
    key, value = result.stdout.strip().split("=", 1)
    assert key == "targets"
    assert sorted(json.loads(value)) == [
        "https://one.example.test",
        "https://other.example.test/path",
        "https://site.example.test",
    ]
    zap = (WORKFLOWS / "zap.yml").read_text()
    assert missing(zap, "fail_action: false", "schedule:", "show-zap-targets") == []
    assert zap_rule_faults(ZAP_RULES.read_text()) == []
    empty = zap_targets(tmp_path / "none", '{ "name": "x" }\n')
    assert empty.stdout.strip() == "targets=[]"


def test_public_endpoints_are_scanned_dynamically_detects_violation(tmp_path):
    assert (
        zap_targets(
            tmp_path, '{\n  "AUDIENCE": "http://plain.example.test",\n}\n'
        ).returncode
        != 0
    )
    injected = zap_targets(tmp_path / "two", "{ }\n", 'https://a.example.test"],"x":["')
    assert injected.returncode != 0
    assert zap_rule_faults("10020\tIGNORE\t(Anti-clickjacking)\n")
    assert (
        zap_rule_faults("# accepted: not framed by design\n10020\tIGNORE\t(x)\n") == []
    )


RELEASE_STEPS = (
    "cosign sign",
    "anchore/sbom-action@",
    "actions/attest-build-provenance@",
)


def test_released_artefacts_carry_provenance_and_bill_of_materials():
    assert missing((WORKFLOWS / "publish.yml").read_text(), *RELEASE_STEPS) == []
    action = (
        REPOSITORY / ".github" / "actions" / "attest-worker" / "action.yml"
    ).read_text()
    assert (
        missing(action, "anchore/sbom-action@", "actions/attest-build-provenance@")
        == []
    )
    for name in ("build-cache", "sites", "status"):
        deploy = (WORKFLOWS / f"deploy-{name}.yml").read_text()
        assert missing(deploy, "./.github/actions/attest-worker", "needs: attest") == []


def test_released_artefacts_carry_provenance_and_bill_of_materials_detects_violation():
    publish = (WORKFLOWS / "publish.yml").read_text()
    for step in RELEASE_STEPS:
        assert missing(publish.replace(step, "removed"), step) == [step]


def test_artefacts_and_dependencies_are_scanned_for_known_vulnerabilities():
    osv = (WORKFLOWS / "osv-scanner.yml").read_text()
    assert schedule_faults(osv) == ["pull_request"]
    for lock in ("package-lock.json", "pnpm-lock.yaml", "uv.lock"):
        assert (REPOSITORY / lock).is_file()
        assert missing(osv, f"--lockfile={lock}", "upload-sarif") == []
    assert (
        missing((WORKFLOWS / "weekly.yml").read_text(), "task: vulnerabilities:scan")
        == []
    )


def test_artefacts_and_dependencies_are_scanned_for_known_vulnerabilities_detects_violation():
    osv = (WORKFLOWS / "osv-scanner.yml").read_text()
    assert missing(osv.replace("--lockfile=uv.lock", ""), "--lockfile=uv.lock")
    assert schedule_faults(osv.replace("  schedule:\n", "  push:\n")) == [
        "pull_request",
        "schedule",
    ]
