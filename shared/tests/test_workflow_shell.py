"""The logic that lives in the shell of a workflow step, run against stand-ins.

A step is found by a line of its own and its `run:` text is executed with bash, with the
variables the workflow gives it, in a temporary directory; the outside tools it calls
(`npx wrangler`, `skopeo`) are stand-ins that record their calls, so nothing real starts.
"""

import json
import os
import re
import stat
import subprocess

import pytest
from standins import StandIns
from sysml_model import ROOT

WORKFLOWS = ROOT.parent / ".github" / "workflows"


def run_text(workflow, marker):
    """The text of the `run:` of the step that holds `marker` (the first `run:` at or after
    the marker line, at the indentation of a step's keys)."""
    lines = (WORKFLOWS / workflow).read_text().splitlines()
    start = next(i for i, line in enumerate(lines) if marker in line)
    for i in range(start, len(lines)):
        found = re.match(r"^(\s*)(?:- )?run: (.*)$", lines[i])
        if not found:
            continue
        indent, rest = found.groups()
        if rest.strip() != "|":
            return rest
        body = []
        for line in lines[i + 1 :]:
            if line.strip() and len(line) - len(line.lstrip()) <= len(indent):
                break
            body.append(line)
        margin = min(len(x) - len(x.lstrip()) for x in body if x.strip())
        return "\n".join(x[margin:] for x in body) + "\n"
    raise AssertionError(f"no run after {marker}")


def bash(stand, text, cwd, **env):
    return stand.run(["bash", "-c", text], cwd=cwd, **env)


# ---- ci.yml: the one required check ------------------------------------------------------


def required_job(ci_text):
    """The lines of the job `required` of ci.yml and the names of every other job."""
    jobs = re.findall(r"(?m)^  ([a-z][a-z0-9-]*):\n", ci_text.split("\njobs:\n", 1)[1])
    body = ci_text.split("\n  required:\n", 1)[1].split("\n\n  ", 1)[0]
    return body, [job for job in jobs if job != "required"]


def required_job_faults(ci_text):
    """Why the one required check could pass with a red job, or [] when it cannot."""
    body, others = required_job(ci_text)
    faults = []
    if "if: always()" not in body:
        faults.append("required does not run when a job it needs failed")
    if "re-actors/alls-green@" not in body or "jobs: ${{ toJSON(needs) }}" not in body:
        faults.append("required does not judge the results of the jobs it needs")
    needed = re.search(r"needs:\s*\[([^\]]*)\]", body)
    missing = (
        set(others) - {n.strip() for n in needed.group(1).split(",")}
        if needed
        else set(others)
    )
    if missing:
        faults.append(f"required does not need {sorted(missing)}")
    return faults


def test_the_required_check_fails_on_a_failed_or_cancelled_job():
    assert required_job_faults((WORKFLOWS / "ci.yml").read_text()) == []


def test_the_required_check_fails_on_a_failed_or_cancelled_job_detects_violation():
    real = (WORKFLOWS / "ci.yml").read_text()
    for broken in (
        real.replace("if: always()", "if: success()", 1),
        real.replace("jobs: ${{ toJSON(needs) }}", "jobs: '{}'", 1),
        re.sub(r"(needs:\s*\[\s*)changes,\s*", r"\1", real, count=1),
    ):
        assert required_job_faults(broken), "a required check that passes a red job"


# ---- deploy-build-cache.yml: the secrets file ---------------------------------------------


SECRETS_STEP = run_text(
    "deploy-build-cache.yml", "Deploy with the secrets of the storage"
)
FULL = {
    "R2_ACCOUNT_ID": "account",
    "R2_PARENT_ACCESS_KEY_ID": "key-id",
    "R2_PARENT_SECRET_ACCESS_KEY": "s3cr3t-value",
}


@pytest.fixture
def storage(tmp_path):
    stand = StandIns(tmp_path)
    # Records what the file looked like while the Worker was being deployed.
    stand.add(
        "npx",
        """f="${@: -1}"
stat -c '%a' "$f" > "$FAKE_DIR/mode"
cat "$f" > "$FAKE_DIR/content"
echo "$f" > "$FAKE_DIR/path"
""",
    )
    runner_temp = tmp_path / "runner"
    runner_temp.mkdir()
    return stand, runner_temp


def deploy(storage, step=None, **secrets):
    stand, runner_temp = storage
    return bash(
        stand, step or SECRETS_STEP, stand.dir, RUNNER_TEMP=str(runner_temp), **secrets
    )


def secrets_file_faults(storage, step):
    """What is wrong with the way `step` hands the secrets to the Worker, or [] when nothing."""
    stand, runner_temp = storage
    result = deploy(storage, step, **FULL)
    assert result.returncode == 0, result.stderr
    faults = []
    if not stand.calls("npx")[0].startswith("wrangler deploy --secrets-file "):
        faults.append("the secrets are not given as a file")
    if (stand.dir / "mode").read_text().strip() != "600":
        faults.append("the file is readable by others")
    if json.loads((stand.dir / "content").read_text()) != FULL:
        faults.append("the file does not hold the secrets")
    path = (stand.dir / "path").read_text().strip()
    if not path.startswith(str(runner_temp)):
        faults.append("the file is inside the checkout")
    if os.path.exists(path):
        faults.append("the file is not removed when the step ends")
    if "s3cr3t-value" in result.stdout + result.stderr + "".join(stand.calls("npx")):
        faults.append("a secret is printed or passed as an argument")
    return faults


def test_the_secrets_reach_the_worker_through_a_private_file(
    storage,
):
    assert secrets_file_faults(storage, SECRETS_STEP) == []


@pytest.mark.parametrize(
    "old, new, fault",
    [
        (
            "trap 'rm -f \"$secrets_file\"' EXIT",
            "true",
            "the file is not removed when the step ends",
        ),
        (
            '--tmpdir="$RUNNER_TEMP"',
            "--tmpdir=.",
            "the file is inside the checkout",
        ),
        (
            "npx wrangler",
            'chmod 644 "$secrets_file"; npx wrangler',
            "the file is readable by others",
        ),
    ],
)
def test_the_secrets_reach_the_worker_through_a_private_file_detects_violation(
    storage, old, new, fault
):
    broken = SECRETS_STEP.replace(old, new)
    assert broken != SECRETS_STEP
    assert fault in secrets_file_faults(storage, broken)


@pytest.mark.parametrize("missing", sorted(FULL))
def test_an_empty_secret_stops_the_deploy_before_wrangler(storage, missing):
    stand, runner_temp = storage
    result = deploy(storage, **{**FULL, missing: ""})
    assert result.returncode != 0
    assert missing in result.stderr
    assert stand.calls("npx") == []
    assert list(runner_temp.iterdir()) == [], "no file is left behind"


def test_an_empty_secret_stops_the_deploy_before_wrangler_detects_violation(storage):
    # Without the guard of the step the deploy would go ahead with an empty value.
    stand, _ = storage
    unguarded = re.sub(r"\| with_entries\(.*\)' >", "' >", SECRETS_STEP)
    assert unguarded != SECRETS_STEP
    bash(
        stand,
        unguarded,
        stand.dir,
        RUNNER_TEMP=str(storage[1]),
        **{**FULL, "R2_ACCOUNT_ID": ""},
    )
    assert stand.calls("npx"), "a step with no guard deploys with an empty secret"


# ---- deploy-status.yml: migrate, then deploy ---------------------------------------------


MIGRATE = run_text(
    "deploy-status.yml", "Apply the migrations of the database, then deploy"
)


MIGRATE_ORDER = [
    "wrangler d1 migrations apply status --remote",
    "wrangler deploy",
]


def migrate_calls(tmp_path, step):
    stand = StandIns(tmp_path)
    stand.add("npx")
    result = bash(stand, step, tmp_path)
    assert result.returncode == 0
    return stand.calls("npx")


def test_the_migrations_are_applied_before_the_code_that_needs_them(tmp_path):
    assert migrate_calls(tmp_path, MIGRATE) == MIGRATE_ORDER


def test_the_migrations_are_applied_before_the_code_that_needs_them_detects_violation(
    tmp_path,
):
    lines = MIGRATE.splitlines()
    first, second = (i for i, x in enumerate(lines) if x.startswith("npx wrangler"))
    lines[first], lines[second] = lines[second], lines[first]
    assert migrate_calls(tmp_path, "\n".join(lines) + "\n") != MIGRATE_ORDER


def test_the_migrations_are_applied_before_the_code_that_needs_them_failed_migration_stops_the_deploy(
    tmp_path,
):
    stand = StandIns(tmp_path)
    stand.add("npx", '[ "$2" != d1 ]')
    result = bash(stand, MIGRATE, tmp_path)
    assert result.returncode != 0
    assert stand.calls("npx") == ["wrangler d1 migrations apply status --remote"]


# ---- apply.yml: did a handover change ------------------------------------------------------


CHANGE = run_text("apply.yml", "id: handover")


def git(directory, *args):
    subprocess.run(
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
        check=True,
        capture_output=True,
    )


@pytest.fixture
def history(tmp_path):
    repo = tmp_path / "repo"
    repo.mkdir()
    git(repo, "init", "-q", "-b", "main")
    for folder in ("handovers", "apply"):
        (repo / "secrets" / folder).mkdir(parents=True)
        (repo / "secrets" / folder / "a.yaml").write_text("a\n")
    (repo / "other.txt").write_text("a\n")
    git(repo, "add", ".")
    git(repo, "commit", "-qm", "first")
    return repo


def reported(history, path, step):
    (history / path).parent.mkdir(exist_ok=True)
    with open(history / path, "a") as handle:
        handle.write("b\n")
    git(history, "add", ".")
    git(history, "commit", "-qm", "second")
    output = history / "output"
    result = bash(StandIns(history.parent), step, history, GITHUB_OUTPUT=str(output))
    assert result.returncode == 0, result.stderr
    return (output.read_text() if output.exists() else "") == "changed=true\n"


@pytest.mark.parametrize(
    "path, changed",
    [
        ("secrets/handovers/a.yaml", True),
        ("secrets/apply/a.yaml", True),
        ("other.txt", False),
        ("secrets/other.yaml", False),
    ],
)
def test_a_changed_handover_is_reported_by_the_last_commit(history, path, changed):
    assert reported(history, path, CHANGE) == changed


def test_a_changed_handover_is_reported_by_the_last_commit_detects_violation(history):
    blind = CHANGE.replace(" secrets/apply", "")
    assert blind != CHANGE
    assert not reported(history, "secrets/apply/a.yaml", blind)


# ---- plan.yml and drift.yml: is there a summary ---------------------------------------------


def summary_flag(tmp_path, step, content):
    if content is not None:
        (tmp_path / ".cache" / "pipeline").mkdir(parents=True)
        (tmp_path / ".cache" / "pipeline" / "summary.md").write_text(content)
    output = tmp_path / "output"
    result = bash(StandIns(tmp_path), step, tmp_path, GITHUB_OUTPUT=str(output))
    assert result.returncode == 0
    return output.read_text()


@pytest.mark.parametrize("workflow", ["drift.yml"])
@pytest.mark.parametrize(
    "content, found", [("a summary\n", "true"), ("", "false"), (None, "false")]
)
def test_the_summary_flag_is_true_only_for_a_non_empty_file(
    tmp_path, workflow, content, found
):
    step = run_text(workflow, "id: summary")
    assert summary_flag(tmp_path, step, content) == f"found={found}\n"


def test_the_summary_flag_is_true_only_for_a_non_empty_file_detects_violation(
    tmp_path,
):
    step = run_text("drift.yml", "id: summary")
    exists = step.replace("[ -s ", "[ -e ")
    assert exists != step
    assert summary_flag(tmp_path, exists, "") == "found=true\n", (
        "a step that tests the existence of the file reports an empty summary"
    )


# ---- check.yml: the key of the cache ----------------------------------------------------------


KEY = run_text("check.yml", 'echo "value=$(sed')


def cache_key(tmp_path, file_text, variable):
    (tmp_path / "keys.toml").write_text(file_text)
    output = tmp_path / "output"
    output.unlink(missing_ok=True)
    bash(
        StandIns(tmp_path),
        KEY,
        tmp_path,
        GITHUB_OUTPUT=str(output),
        KEY_FILE="keys.toml",
        KEY_VARIABLE=variable,
    )
    return output.read_text().strip()


def test_every_cache_key_a_workflow_asks_for_is_not_empty_key_is_the_named_line(
    tmp_path,
):
    assert cache_key(tmp_path, 'A = "1"\nB = "2"\n', "B") == "value=2"


def test_every_cache_key_a_workflow_asks_for_is_not_empty_empty_when_line_missing(
    tmp_path,
):
    assert cache_key(tmp_path, 'A = "1"\n', "B") == "value="


def input_default(workflow_text, name):
    """The default of an input of a reusable workflow, read line by line."""
    lines = workflow_text.splitlines()
    start = next(i for i, line in enumerate(lines) if line.strip() == f"{name}:")
    indent = len(lines[start]) - len(lines[start].lstrip())
    for line in lines[start + 1 :]:
        if line.strip() and len(line) - len(line.lstrip()) <= indent:
            break
        if line.strip().startswith("default:"):
            return line.split(":", 1)[1].strip()
    raise AssertionError(f"{name} has no default")


def calls_of_check(workflow_text):
    """(key variable, key file) of every call of check.yml that sets a cache key; the file is
    the default of check.yml when the call names none."""
    default = input_default((WORKFLOWS / "check.yml").read_text(), "cache-key-file")
    found = []
    for block in re.split(r"(?m)^  \S.*:\n", workflow_text):
        variable = re.search(r"cache-key-variable: (\S+)", block)
        file = re.search(r"cache-key-file: (\S+)", block)
        if variable:
            found.append((variable.group(1), file.group(1) if file else default))
    return found


def empty_keys(tmp_path, asked, read):
    return [
        (variable, file)
        for variable, file in asked
        if cache_key(tmp_path, read(file), variable) == "value="
    ]


def test_every_cache_key_a_workflow_asks_for_is_not_empty(tmp_path):
    asked = []
    for workflow in WORKFLOWS.glob("*.yml"):
        asked += calls_of_check(workflow.read_text())
    assert asked, "the callers of check.yml set a key"
    assert empty_keys(tmp_path, asked, lambda f: (ROOT.parent / f).read_text()) == []


def test_every_cache_key_a_workflow_asks_for_is_not_empty_detects_violation(tmp_path):
    asked = [("PINNED", "keys.toml"), ("RENAMED", "keys.toml")]
    assert empty_keys(tmp_path, asked, lambda f: 'PINNED = "1"\n') == [
        ("RENAMED", "keys.toml")
    ]


# ---- publish.yml: the one call of the release copy ---------------------------------------------


PUBLISH = run_text("publish.yml", "SOURCE_IMAGE: ${{ inputs.source }}")


def publish_faults(tmp_path, step):
    """What is wrong with how `step` logs in and copies, or [] when nothing."""
    stand = StandIns(tmp_path)
    stand.add("skopeo", 'cat > "$FAKE_DIR/stdin"')
    (tmp_path / "releases").mkdir()
    copy = tmp_path / "releases" / "copy"
    copy.write_text('#!/bin/sh\nprintf \'%s\\n\' "$*" > "$FAKE_DIR/copy.args"\n')
    copy.chmod(copy.stat().st_mode | stat.S_IXUSR)
    result = bash(
        stand,
        step,
        tmp_path,
        TOKEN="tok-value",
        SOURCE_IMAGE="src@x",
        TARGET_IMAGE="tgt:1",
        GITHUB_ACTOR="bot",
    )
    assert result.returncode == 0, result.stderr
    faults = []
    if "tok-value" in "".join(stand.calls("skopeo")):
        faults.append("the token is an argument")
    stdin = tmp_path / "stdin"
    if not stdin.exists() or stdin.read_text().strip() != "tok-value":
        faults.append("the token does not reach the login by stdin")
    if (tmp_path / "copy.args").read_text().strip() != "src@x tgt:1":
        faults.append("the copy is not given the source and the target")
    return faults


def test_the_publish_step_logs_in_by_stdin(tmp_path):
    assert publish_faults(tmp_path, PUBLISH) == []


def test_the_publish_step_logs_in_by_stdin_detects_violation(tmp_path):
    by_argument = PUBLISH.replace('--password-stdin <<<"$TOKEN"', '--password "$TOKEN"')
    assert by_argument != PUBLISH
    assert "the token is an argument" in publish_faults(tmp_path, by_argument)


# ---- deploy-*.yml: a smoke test after the deploy, a rollback when it fails --------------------

WORKERS = ("build-cache", "sites", "status")
DEPLOY_STEP = {
    "build-cache": "Deploy with the secrets of the storage",
    "sites": "run: npx wrangler deploy",
    "status": "Apply the migrations of the database, then deploy",
}


def deploy_steps(worker):
    """The step blocks (as text) of the job `deploy` of a deploy workflow."""
    text = (WORKFLOWS / f"deploy-{worker}.yml").read_text()
    job = text.split("\n  deploy:\n", 1)[1]
    return re.split(r"(?m)^      (?=- )", job)[1:]


def deploy_faults(steps, worker):
    """What lacks to a deploy: the smoke test as the step after it and a rollback that
    follows only the failure of that smoke test."""
    faults = []
    at = next(i for i, s in enumerate(steps) if DEPLOY_STEP[worker] in s)
    smoke, rollback = ([*steps[at + 1 : at + 3], "", ""])[:2]
    if "id: smoke" not in smoke or "curl" not in smoke or "exit 1" not in smoke:
        faults.append("the step after the deploy is not the smoke test")
    if "wrangler rollback" not in rollback:
        faults.append("the step after the smoke test is not the rollback")
    if (
        "failure()" not in rollback
        or "steps.smoke.outcome == 'failure'" not in rollback
    ):
        faults.append("the rollback does not follow the failure of the smoke test")
    if "wrangler rollback" in "".join(steps[: at + 2]):
        faults.append("a rollback comes before the smoke test")
    return faults


@pytest.mark.parametrize("worker", WORKERS)
def test_the_smoke_test_is_the_step_after_the_deploy_and_the_rollback_follows_its_failure(
    worker,
):
    assert deploy_faults(deploy_steps(worker), worker) == []


@pytest.mark.parametrize("worker", WORKERS)
def test_the_smoke_test_is_the_step_after_the_deploy_and_the_rollback_follows_its_failure_detects_violation(
    worker,
):
    steps = deploy_steps(worker)
    at = next(i for i, s in enumerate(steps) if DEPLOY_STEP[worker] in s)
    assert deploy_faults([*steps[: at + 1], *steps[at + 2 :]], worker)
    swapped = [*steps[: at + 1], steps[at + 2], steps[at + 1], *steps[at + 3 :]]
    assert deploy_faults(swapped, worker)
    always = steps[at + 2].replace("steps.smoke.outcome == 'failure'", "true")
    assert deploy_faults([*steps[: at + 2], always, *steps[at + 3 :]], worker)


def holds_a_secret(smoke):
    return "secrets." in smoke or "CLOUDFLARE_API_TOKEN" in smoke


@pytest.mark.parametrize("worker", WORKERS)
def test_the_smoke_test_holds_no_secret(worker):
    smoke = next(s for s in deploy_steps(worker) if "id: smoke" in s)
    assert not holds_a_secret(smoke)


@pytest.mark.parametrize("worker", WORKERS)
def test_the_smoke_test_holds_no_secret_detects_violation(worker):
    smoke = next(s for s in deploy_steps(worker) if "id: smoke" in s)
    assert holds_a_secret(
        smoke + "\n  env:\n    T: ${{ secrets.CLOUDFLARE_API_TOKEN }}\n"
    )


def smoke_run(tmp_path, worker, code, header, body):
    tmp_path.mkdir(parents=True, exist_ok=True)
    stand = StandIns(tmp_path)
    stand.add(
        "curl",
        f"""while [ $# -gt 0 ]; do case "$1" in
--output) o="$2"; shift;; --dump-header) h="$2"; shift;; esac; shift; done
printf '%s' '{body}' > "$o"; printf '%s\\n' '{header}' > "$h"; printf '{code}'""",
    )
    stand.add("sleep")
    text = run_text("deploy-" + worker + ".yml", "Smoke test the deployed Worker")
    return stand, bash(stand, text, tmp_path)


def test_the_smoke_test_of_sites_passes_on_a_page_and_fails_on_an_error(tmp_path):
    _, result = smoke_run(
        tmp_path / "a", "sites", 200, "Content-Type: text/html", "<html></html>"
    )
    assert result.returncode == 0, result.stderr
    bad, result = smoke_run(
        tmp_path / "b", "sites", 503, "Content-Type: text/plain", "not published"
    )
    assert result.returncode == 1
    assert len(bad.calls("curl")) == 6, "tried again before it gave up"


def test_the_smoke_test_of_status_checks_the_data_of_the_page(tmp_path):
    good = '{"host":"cocreiamo.com","paths":[]}'
    _, result = smoke_run(tmp_path / "a", "status", 200, "", good)
    assert result.returncode == 0, result.stderr
    _, result = smoke_run(tmp_path / "b", "status", 200, "", '{"error":"x"}')
    assert result.returncode == 1


def test_the_smoke_test_of_build_cache_needs_both_refusals(tmp_path):
    # The stand-in answers 404 not_found to everything: the 401 probe must fail it.
    _, result = smoke_run(tmp_path, "build-cache", 404, "", '{"error":"not_found"}')
    assert result.returncode == 1


def test_the_smoke_test_of_sites_passes_on_a_page_and_fails_on_an_error_detects_violation(
    tmp_path,
):
    _, result = smoke_run(tmp_path, "sites", 500, "Content-Type: text/plain", "error")
    assert result.returncode == 1


def test_the_smoke_test_of_status_checks_the_data_of_the_page_detects_violation(
    tmp_path,
):
    _, result = smoke_run(tmp_path, "status", 200, "", "{}")
    assert result.returncode == 1


def test_the_smoke_test_of_build_cache_needs_both_refusals_detects_violation(tmp_path):
    _, result = smoke_run(tmp_path, "build-cache", 500, "", '{"error":"x"}')
    assert result.returncode == 1
