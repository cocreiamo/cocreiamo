"""Verifications of the pipeline that need only the repository.

They read the workflows and the tasks as they are written, and run the
filter of the public summary on a real plan. What only a run on GitHub can
show (the federation, the approval) is not verified here.
"""

import copy
import json
import re
import subprocess
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
WORKFLOWS = ROOT.parent / ".github" / "workflows"
TASKS = ROOT / "mise-tasks" / "pipeline"
MARKER = "marker-7f3a9c-never-public"


def workflow(name):
    loaded = yaml.safe_load((WORKFLOWS / name).read_text())
    # YAML reads the key "on" as the boolean true.
    loaded["on"] = loaded.pop(True)
    return loaded


def commands(job):
    return [step["run"] for step in job["steps"] if "run" in step]


def actions(job):
    return [step["uses"].split("@")[0] for step in job["steps"] if "uses" in step]


def tofu(directory, *arguments):
    return subprocess.run(
        ["tofu", *arguments],
        cwd=directory,
        check=True,
        capture_output=True,
        text=True,
    ).stdout


def workflows():
    return {path.name: workflow(path.name) for path in WORKFLOWS.glob("*.yml")}


def workflow_texts():
    return {path.name: path.read_text() for path in WORKFLOWS.glob("*.yml")}


# ---- No value of a resource in public -------------------------------------


def marked_plan(directory):
    """A real plan whose values, identifiers and sensitive values carry a marker."""
    (directory / "main.tf").write_text(
        f"""
        resource "terraform_data" "created" {{
          input = "{MARKER}"
        }}
        output "shown" {{
          value = "{MARKER}"
        }}
        output "hidden" {{
          value     = "{MARKER}"
          sensitive = true
        }}
        """
    )
    tofu(directory, "init", "-input=false")
    tofu(directory, "plan", "-input=false", "-out=plan")
    plan = json.loads(tofu(directory, "show", "-json", "plan"))
    assert MARKER in json.dumps(plan), "the plan does not carry the marker"
    # An adopted resource: the identifier it is adopted by is not public either.
    adopted = json.loads(json.dumps(plan["resource_changes"][0]))
    adopted["address"] = "terraform_data.adopted"
    adopted["change"]["actions"] = ["no-op"]
    adopted["change"]["importing"] = {"id": MARKER}
    plan["resource_changes"].append(adopted)
    (directory / "plan.json").write_text(json.dumps(plan))


def summary(directory, *filter_arguments):
    return subprocess.run(
        ["jq", "-r", "--arg", "unit", "example", *filter_arguments, "plan.json"],
        cwd=directory,
        check=True,
        capture_output=True,
        text=True,
    ).stdout


def log_faults(name, task):
    """Whatever OpenTofu prints goes to a file, never to the log of a job."""
    runs = re.findall(r"^terragrunt run .*?(?:\n\n|\Z)", task, re.DOTALL | re.MULTILINE)
    if not runs:
        return [f"{name}: no Terragrunt command"]
    return [
        f"{name}: a command prints to the log of the job"
        for run in runs
        if '>"$out/log/' not in run or "2>&1" not in run
    ]


def publication_faults(name, text):
    """A workflow reaches OpenTofu only through the tasks, and publishes the
    summary and nothing else."""
    faults = []
    for line in text.splitlines():
        command = re.match(r"\s*(- )?run:", line) or re.match(
            r"\s+(gh|mise|cat|printf) ", line
        )
        if command and re.search(r"\b(tofu|terragrunt)\b", line):
            faults.append(f"{name}: {line.strip()}")
    faults += [
        f"{name}: publishes {file}"
        for file in re.findall(r"(?:--body-file|cat) (\S+)", text)
        if file != ".cache/pipeline/summary.md"
    ]
    if "tg_comment" in text:  # GAP-002
        faults.append(f"{name}: the official action writes the comment")
    return faults


def test_no_resource_value_in_public(tmp_path):
    marked_plan(tmp_path)
    public = summary(tmp_path, "-f", str(TASKS / "summary.jq"))
    assert MARKER not in public
    assert "- `terraform_data.created`: create" in public
    assert "- `terraform_data.adopted`: import" in public
    assert "- `output.hidden`: create" in public
    assert public.startswith("**example**: 3 to create, 1 to import")

    for name in ("plan", "apply"):
        assert not log_faults(name, (TASKS / name).read_text())
    for name, text in workflow_texts().items():
        assert not publication_faults(name, text)


def test_no_resource_value_in_public_detects_violation(tmp_path):
    # A filter that passes a value on is seen: the marker is in what it prints.
    marked_plan(tmp_path)
    assert MARKER in summary(tmp_path, ".resource_changes[].change.after")

    task = (TASKS / "plan").read_text()
    assert log_faults("plan", task.replace(" 2>&1", "", 1))
    assert log_faults("plan", task.replace("terragrunt run", "terragrunt show"))

    name, text = "plan.yml", workflow_texts()["plan.yml"]
    assert publication_faults(name, text + "      - run: tofu show plan\n")
    assert publication_faults(
        name, text.replace(".cache/pipeline/summary.md", ".cache/pipeline/log/plan.log")
    )
    assert publication_faults(name, text + "          tg_comment: true\n")


def load_leak_check():
    from importlib.machinery import SourceFileLoader
    from importlib.util import module_from_spec, spec_from_loader

    loader = SourceFileLoader("leak_check", str(TASKS / "leak-check"))
    module = module_from_spec(spec_from_loader("leak_check", loader))
    loader.exec_module(module)
    return module


def private_values(directory):
    """What the daily search looks for, on a tree with one value that is
    private, one identifier that grants nothing and one file it cannot read."""
    leak_check = load_leak_check()
    subprocess.run(["git", "init", "-q", str(directory)], check=True)
    for name in (
        "dns/inputs.enc.yaml",
        "bootstrap/inputs.enc.yaml",
        "secrets/apply/X.enc.yaml",
    ):
        (directory / name).parent.mkdir(parents=True, exist_ok=True)
        (directory / name).write_text("encrypted")
    subprocess.run(["git", "add", "-A"], cwd=directory, check=True)
    clear = {
        "dns/inputs.enc.yaml": {
            "zones": {"plain-example-0": {"name": f"{MARKER}.example"}}
        },
        "bootstrap/inputs.enc.yaml": {
            "organization_id": "123456789012",
            "contacts": ["x"],
        },
    }

    def decrypt(path):
        name = str(path.relative_to(directory))
        if name not in clear:  # a file only another identity may read
            return subprocess.CompletedProcess([], 1, "", "denied")
        return subprocess.CompletedProcess([], 0, json.dumps(clear[name]), "")

    return leak_check, list(leak_check.private_values(directory, decrypt))


def test_no_private_value_in_a_public_log(tmp_path):
    # Part of the requirement on public values, at runtime: the daily search
    # of the public logs lets through an identifier that grants nothing.
    leak_check, values = private_values(tmp_path)
    assert [where for where, _ in values] == [
        "dns/inputs.enc.yaml: zones.plain-example-0.name"
    ]
    assert (
        leak_check.findings("nothing here\nrole 123456789012 assumed\n", values) == []
    )
    drift = workflow("drift.yml")["jobs"]["drift"]
    assert "mise run pipeline:leak-check" in commands(drift)


def test_no_private_value_in_a_public_log_detects_violation(tmp_path):
    # It finds a private value, and says where the value is kept, never the value.
    leak_check, values = private_values(tmp_path)
    log = f"step one\nrole 123456789012 assumed\nresolving {MARKER}.example\n"
    found = leak_check.findings(log, values)
    assert found == ["dns/inputs.enc.yaml: zones.plain-example-0.name"]
    assert MARKER not in "".join(found)


# ---- Every change is planned ----------------------------------------------


def planned_faults(plan, texts):
    """`plan` is the workflow of a pull request; `texts` {name: text} of all."""
    faults = []
    job = plan["jobs"].get("plan", {"steps": []})
    if "workflow_call" not in plan["on"]:
        faults.append("the plan is not a workflow the CI calls")
    ci = texts.get("ci.yml", "")
    if "uses: ./.github/workflows/plan.yml" not in ci:
        faults.append("a pull request starts no plan")
    elif not re.search(r"(?s)  required:.*?needs:\s*\[[^\]]*\bplan\b", ci):
        faults.append("a red plan does not stop a merge")
    if job.get("environment") != "plan":
        faults.append("the plan is not made with the identity that only reads")
    if "mise run pipeline:plan --affected" not in commands(job):
        faults.append("the changed units are not planned")
    if not any(
        "gh pr comment" in command and ".cache/pipeline/summary.md" in command
        for command in commands(job)
    ):
        faults.append("the summary is not written on the pull request")
    # Never the trigger that gives a fork the secrets of the repository.
    faults += [
        f"{name}: gives a fork the secrets of the repository"
        for name, text in texts.items()
        if "pull_request_target" in text
    ]
    return faults


def without_command(job, fragment):
    job["steps"] = [s for s in job["steps"] if fragment not in s.get("run", "")]


def test_every_change_planned():
    assert not planned_faults(workflow("plan.yml"), workflow_texts())


def test_every_change_planned_detects_violation():
    texts = workflow_texts()
    plan = workflow("plan.yml")

    changed = copy.deepcopy(plan)
    changed["on"] = {"push": None}
    assert planned_faults(changed, texts)

    assert planned_faults(
        plan, {**texts, "ci.yml": texts["ci.yml"].replace("        plan,\n", "")}
    )
    assert planned_faults(
        plan,
        {
            **texts,
            "ci.yml": texts["ci.yml"].replace("workflows/plan.yml", "workflows/x.yml"),
        },
    )

    changed = copy.deepcopy(plan)
    changed["jobs"]["plan"]["environment"] = "apply"
    assert planned_faults(changed, texts)

    for fragment in ("pipeline:plan", "gh pr comment"):
        changed = copy.deepcopy(plan)
        without_command(changed["jobs"]["plan"], fragment)
        assert planned_faults(changed, texts), fragment

    assert planned_faults(plan, {**texts, "new.yml": "on:\n  pull_request_target:\n"})


# ---- What is applied is the plan that was approved ------------------------


AUTO_ENVIRONMENT = "${{ needs.plan.outputs.auto == 'true' && 'apply-auto' || 'apply' }}"


def approved_faults(jobs, task):
    """`jobs` are the jobs of the workflow that applies; `task` the apply task."""
    faults = []
    apply = jobs["apply"]
    if apply.get("needs") != "plan":
        faults.append("the apply does not wait for the plan of its run")
    # The Environment that waits for the maintainer, or, only when the gate of the
    # plan job says so (ADR-0021), the one that has no reviewer.
    if apply.get("environment") != AUTO_ENVIRONMENT:
        faults.append("the apply does not wait for an approval")
    gate = [s for s in jobs["plan"]["steps"] if s.get("id") == "gate"]
    if (
        len(gate) != 1
        or gate[0].get("run", "").split(" -- ")[0] != "mise run pipeline:gate"
    ):
        faults.append("the choice of the approval is not made by the gate")
    if jobs["plan"].get("outputs", {}).get("auto") != "${{ steps.gate.outputs.auto }}":
        faults.append("the Environment is not chosen by the gate")
    if jobs["plan"].get("environment") != "plan":
        faults.append("the plan is not made with the identity that only reads")
    # The plans come from the artifact of this same run: no other run is named.
    downloads = [
        step
        for step in apply["steps"]
        if step.get("uses", "").startswith("actions/download-artifact@")
    ]
    uploads = [
        step["with"]["name"]
        for step in jobs["plan"]["steps"]
        if step.get("uses", "").startswith("actions/upload-artifact@")
    ]
    if len(downloads) != 1 or set(downloads[0]["with"]) != {"name", "path"}:
        faults.append("the plans applied are not the artifact of this run alone")
    elif uploads != [downloads[0]["with"]["name"]]:
        faults.append("the plans applied are not the ones this run saved")
    if commands(apply) != [
        "mise run pipeline:update-token-permissions",
        "mise run pipeline:apply",
        "mise run pipeline:handover",
    ]:
        faults.append("the apply runs something other than its three tasks")
    # The task applies saved plans and has no command that plans.
    if (
        "-- plan" in task
        or '--out-dir "$out/artifact/plans"' not in task
        or "-- apply -input=false" not in task
    ):
        faults.append("the task does not apply the saved plans as they are")
    return faults


def test_applied_plan_is_approved_plan():
    assert not approved_faults(
        workflow("apply.yml")["jobs"], (TASKS / "apply").read_text()
    )


def test_applied_plan_is_approved_plan_detects_violation():
    jobs = workflow("apply.yml")["jobs"]
    task = (TASKS / "apply").read_text()

    def changed(change):
        copied = copy.deepcopy(jobs)
        change(copied)
        return approved_faults(copied, task)

    def another_run(copied):
        download = next(
            step
            for step in copied["apply"]["steps"]
            if step.get("uses", "").startswith("actions/download-artifact@")
        )
        download["with"]["run-id"] = "1"

    def another_artifact(copied):
        upload = next(
            step
            for step in copied["plan"]["steps"]
            if step.get("uses", "").startswith("actions/upload-artifact@")
        )
        upload["with"]["name"] = "other"

    assert changed(lambda c: c["apply"].pop("needs"))
    assert changed(lambda c: c["apply"].pop("environment"))
    assert changed(lambda c: c["apply"].update(environment="apply-auto"))
    assert changed(
        lambda c: c["plan"]["steps"].pop(
            next(i for i, s in enumerate(c["plan"]["steps"]) if s.get("id") == "gate")
        )
    )
    assert changed(lambda c: c["plan"].update(environment="apply"))
    assert changed(another_run)
    assert changed(another_artifact)
    assert changed(
        lambda c: c["apply"]["steps"].append({"run": "mise run pipeline:plan"})
    )
    assert approved_faults(jobs, task + "\nterragrunt run --all -- plan\n")
    assert approved_faults(jobs, task.replace("-- apply -input=false", "-- apply"))


# ---- Two applies never overlap --------------------------------------------


def overlap_faults(found):
    """`found` is {file name: workflow}."""
    faults = []
    if found["apply.yml"].get("concurrency") != {
        "group": "apply",
        "cancel-in-progress": False,
    }:
        faults.append("applies are not run one at a time, each to its end")
    # No other workflow enters the Environment that can change resources.
    for name, loaded in found.items():
        if name == "apply.yml":
            continue
        faults += [
            f"{name}: {job} can change resources"
            for job, definition in loaded["jobs"].items()
            if definition.get("environment") == "apply"
        ]
    return faults


def test_no_overlapping_apply():
    assert not overlap_faults(workflows())


def test_no_overlapping_apply_detects_violation():
    found = workflows()

    changed = copy.deepcopy(found)
    changed["apply.yml"]["concurrency"]["cancel-in-progress"] = True
    assert overlap_faults(changed)

    changed = copy.deepcopy(found)
    del changed["apply.yml"]["concurrency"]
    assert overlap_faults(changed)

    changed = copy.deepcopy(found)
    changed["drift.yml"]["jobs"]["drift"]["environment"] = "apply"
    assert overlap_faults(changed)


# ---- Drift is reported ----------------------------------------------------


def drift_faults(drift):
    faults = []
    crons = [entry["cron"].split() for entry in drift["on"].get("schedule", [])]
    # At least once a day: every day of the month, every month, every weekday.
    if not any(cron[2:] == ["*", "*", "*"] for cron in crons):
        faults.append("the check does not run every day")
    job = drift["jobs"]["drift"]
    if job.get("environment") != "plan":
        faults.append("the check is not made with the identity that only reads")
    if "mise run pipeline:plan" not in commands(job):
        faults.append("not every unit is planned")
    if "google-github-actions/auth" not in actions(job):
        faults.append("the job does not sign in by federation")
    # The summary leaves the job that reads, as an artifact and nothing else, and
    # a second job, with the App that proposes updates, records it in a pull request.
    report = drift["jobs"].get("report", {"steps": []})
    steps = report.get("steps", [])
    if report.get("needs") != "drift":
        faults.append("the pull request is not written after the comparison")
    if report.get("environment") != "updates":
        faults.append("the pull request is not written with the App of the updates")
    if not any(
        "drift-report" in c and ".cache/pipeline/summary.md" in c
        for c in commands(report)
    ):
        faults.append(
            "a difference is not recorded as a pull request holding the summary"
        )
    # Only the plan decides: a later step of the job that fails (the search of
    # the logs) is no difference of the resources.
    condition = str(report.get("if", ""))
    if "needs.drift.result" in condition or "needs.drift.outputs.plan" not in condition:
        faults.append("a step other than the plan makes a failure a drift")
    token = [s for s in steps if "create-github-app-token" in s.get("uses", "")]
    asked = {k for s in token for k in s.get("with", {}) if k.startswith("permission-")}
    if asked != {"permission-contents", "permission-pull-requests"}:
        faults.append(f"the token of the pull request asks for {sorted(asked)}")
    if report.get("permissions", {}).get("id-token"):
        faults.append("the job that writes the pull request signs in to the cloud")
    return faults


def test_drift_reported():
    assert not drift_faults(workflow("drift.yml"))


def test_drift_reported_detects_violation():
    drift = workflow("drift.yml")

    def changed(change):
        copied = copy.deepcopy(drift)
        change(copied)
        return drift_faults(copied)

    def weekly(copied):
        copied["on"]["schedule"] = [{"cron": "17 4 * * 1"}]

    def no_sign_in(copied):
        job = copied["jobs"]["drift"]
        job["steps"] = [
            s
            for s in job["steps"]
            if "google-github-actions/auth" not in s.get("uses", "")
        ]

    assert changed(weekly)
    assert changed(lambda c: c["on"].pop("schedule"))
    assert changed(lambda c: c["jobs"]["drift"].update(environment="apply"))
    assert changed(lambda c: without_command(c["jobs"]["drift"], "pipeline:plan"))
    assert changed(lambda c: without_command(c["jobs"]["report"], "drift-report"))
    assert changed(lambda c: c["jobs"].pop("report"))
    assert changed(lambda c: c["jobs"]["report"].update(environment="plan"))
    assert changed(lambda c: c["jobs"]["report"].update(needs="other"))
    assert changed(no_sign_in)
    assert changed(
        lambda c: c["jobs"]["report"].update(
            {"if": "always() && needs.drift.result == 'failure'"}
        )
    )

    def wide_token(copied):
        step = next(
            s
            for s in copied["jobs"]["report"]["steps"]
            if "create-github-app-token" in s.get("uses", "")
        )
        step["with"]["permission-issues"] = "write"

    assert changed(wide_token)


HANDOVERS = ROOT / "secrets" / "handovers"


def handover_faults(lines, credentials, apply_job):
    """`lines` are the lines of the list, `credentials` the names only the
    identity that applies can decrypt, `apply_job` the job that applies."""
    faults = []
    for line in lines:
        fields = line.split()
        if not fields or fields[0].startswith("#"):
            continue
        if len(fields) not in (3, 4):
            faults.append(f"{line!r}: not a credential, a repository, an environment")
        elif fields[0] not in credentials:
            faults.append(f"{fields[0]}: not a credential of the identity that applies")
    run = commands(apply_job)
    if "mise run pipeline:handover" not in run:
        faults.append("the job that applies hands nothing over")
    elif run.index("mise run pipeline:handover") < run.index("mise run pipeline:apply"):
        faults.append("the handover comes before the apply")
    return faults


def apply_credentials():
    return {
        path.name.removesuffix(".enc.yaml")
        for path in (ROOT / "secrets" / "apply").glob("*.enc.yaml")
    }


def test_credentials_handed_over_by_the_pipeline():
    lines = HANDOVERS.read_text().splitlines()
    job = workflow("apply.yml")["jobs"]["apply"]
    assert not handover_faults(lines, apply_credentials(), job)
    # The task prints and writes no value: what it sends goes through a pipe.
    task = (ROOT / "mise-tasks" / "pipeline" / "handover").read_text()
    assert "--body" not in task and "set -x" not in task


def test_credentials_handed_over_by_the_pipeline_detects_violation():
    lines = HANDOVERS.read_text().splitlines()
    job = workflow("apply.yml")["jobs"]["apply"]
    known = apply_credentials()

    assert handover_faults([*lines, "NOT_A_CREDENTIAL anima promote"], known, job)
    assert handover_faults([*lines, "ONLY_TWO fields"], known | {"ONLY_TWO"}, job)
    assert handover_faults(lines, set(), job)
    without_command(job, "pipeline:handover")
    assert handover_faults(lines, known, job)


TOKEN_PERMISSIONS = ROOT / "secrets" / "token-permissions"


def token_permission_faults(lines, apply_job, task):
    """`lines` are the lines of the list, `apply_job` the job that applies,
    `task` the text of the task that gives the permissions."""
    faults = []
    for line in lines:
        fields = line.split()
        if not fields or fields[0].startswith("#"):
            continue
        if fields[0] not in ("plan", "apply") or len(fields) < 2:
            faults.append(f"{line!r}: not a token of the pipeline and a permission")
    run = commands(apply_job)
    if "mise run pipeline:update-token-permissions" not in run:
        faults.append("the job that applies gives no permission")
    elif run.index("mise run pipeline:update-token-permissions") > run.index(
        "mise run pipeline:apply"
    ):
        faults.append("the permissions come after the apply")
    # The credential that changes tokens reaches the addresses of tokens only.
    for line in task.splitlines():
        if (
            "CLOUDFLARE_BOOTSTRAP_TOKEN" in line
            and "call " in line
            and '"$tokens' not in line
        ):
            faults.append(
                f"the credential that changes tokens is used elsewhere: {line.strip()}"
            )
    if "DELETE" in task or "/value" in task:
        faults.append("the task removes a token or replaces its value")
    # Never strips a held permission: the token is read back and compared.
    if "the token is not what it was plus what was added" not in task:
        faults.append("the task does not check that the token kept what it held")
    return faults


def test_token_permissions_given_by_the_pipeline():
    lines = TOKEN_PERMISSIONS.read_text().splitlines()
    job = workflow("apply.yml")["jobs"]["apply"]
    task = (ROOT / "mise-tasks" / "pipeline" / "update-token-permissions").read_text()
    assert not token_permission_faults(lines, job, task)
    assert "set -x" not in task


def test_token_permissions_given_by_the_pipeline_detects_violation():
    lines = TOKEN_PERMISSIONS.read_text().splitlines()
    job = workflow("apply.yml")["jobs"]["apply"]
    task = (ROOT / "mise-tasks" / "pipeline" / "update-token-permissions").read_text()

    assert token_permission_faults([*lines, "someone Workers Scripts Write"], job, task)
    assert token_permission_faults([*lines, "apply"], job, task)
    elsewhere = task + '\ncall "$CLOUDFLARE_BOOTSTRAP_TOKEN" GET /zones\n'
    assert token_permission_faults(lines, job, elsewhere)
    assert token_permission_faults(
        lines, job, task + '\ncall "$own" DELETE "$tokens/$id"\n'
    )
    assert token_permission_faults(
        lines, job, task.replace("the token is not what it was plus", "")
    )
    without_command(job, "pipeline:update-token-permissions")
    assert token_permission_faults(lines, job, task)


# R48: the Apps, which no unit manages, are described by files that the plan
# compares with the platform. The comparison itself needs the platform; here,
# that every file can be compared and that every plan compares them.
OURS = {
    "name",
    "url",
    "description",
    "public",
    "hook_attributes",
    "default_permissions",
    "default_events",
}
THEIRS = {"name", "owner", "default_permissions", "default_events"}


def apps_violations(apps, plan_task):
    found = []
    for file in sorted(apps.glob("*.json")):
        manifest = json.loads(file.read_text())
        expected = THEIRS if "owner" in manifest else OURS
        # An App left with no installation says so; the plan then compares no installation.
        expected = expected | ({"installed"} & set(manifest))
        if set(manifest) != expected:
            found.append(f"{file.name}: keys {sorted(set(manifest) ^ expected)}")
        if file.stem != manifest.get("name", "").lower():
            found.append(f"{file.name}: not named after its App")
    if '"$(dirname "$0")/apps"' not in plan_task.read_text():
        found.append("the plan does not compare the Apps")
    return found


def test_github_apps_from_manifests():
    assert list((ROOT / "apps").glob("*.json"))
    assert apps_violations(ROOT / "apps", TASKS / "plan") == []


def test_github_apps_from_manifests_detects_violation(tmp_path):
    (tmp_path / "apps").mkdir()
    (tmp_path / "apps" / "other.json").write_text(
        json.dumps({"name": "cocreiamo-x", "default_permissions": {}})
    )
    (tmp_path / "plan").write_text("terragrunt run --all\n")
    assert len(apps_violations(tmp_path / "apps", tmp_path / "plan")) == 3


# R49: the merge settings are declared in one file, compared by every plan and
# set by the apply. The comparison and the write need the platform; here,
# that the file can be compared and that both tasks use it.
MERGE_SETTINGS = {
    "allow_squash_merge",
    "allow_merge_commit",
    "allow_rebase_merge",
    "allow_auto_merge",
    "delete_branch_on_merge",
    "allow_update_branch",
    "squash_merge_commit_title",
    "squash_merge_commit_message",
    "merge_commit_title",
    "merge_commit_message",
    "web_commit_signoff_required",
}


# Declared only for a repository that sets it: the others keep what the platform has.
OPTIONAL_SETTINGS = {"has_issues"}


def merge_settings_violations(file, bootstrap_unit, plan_task, apply_task):
    found = []
    for name, settings in json.loads(file.read_text()).items():
        if set(settings) - OPTIONAL_SETTINGS != MERGE_SETTINGS:
            found.append(
                f"{name}: settings {sorted(set(settings) - OPTIONAL_SETTINGS ^ MERGE_SETTINGS)}"
            )
    unit = (bootstrap_unit / "terragrunt.hcl").read_text()
    if "repositories.json" not in unit:
        found.append("the bootstrap does not read the file")
    resources = (bootstrap_unit / "merge-settings.tf").read_text()
    for setting in MERGE_SETTINGS | OPTIONAL_SETTINGS:
        if f"each.value.{setting}" not in resources:
            found.append(f"the bootstrap does not set {setting}")
    for task in (plan_task, apply_task):
        if "merge-settings" in task.read_text():
            found.append("a task of the pipeline still runs the removed script")
    return found


def test_merge_settings_as_code():
    file = ROOT / "repositories.json"
    assert json.loads(file.read_text())
    assert not (TASKS / "merge-settings").exists()
    assert (
        merge_settings_violations(
            file, ROOT / "bootstrap", TASKS / "plan", TASKS / "apply"
        )
        == []
    )


def test_merge_settings_as_code_detects_violation(tmp_path):
    (tmp_path / "repositories.json").write_text(
        json.dumps({"x": {"allow_auto_merge": True}})
    )
    (tmp_path / "plan").write_text('"$(dirname "$0")/merge-settings"\n')
    (tmp_path / "apply").write_text("terragrunt run --all\n")
    unit = tmp_path / "bootstrap"
    unit.mkdir()
    (unit / "terragrunt.hcl").write_text("inputs = {}\n")
    (unit / "merge-settings.tf").write_text("resource {}\n")
    found = merge_settings_violations(
        tmp_path / "repositories.json", unit, tmp_path / "plan", tmp_path / "apply"
    )
    assert len(found) > 3


# The drift record: the script that opens the pull request, or updates the one that
# is open, run with the platform's command line replaced by a stand-in.

STAND_IN = """#!/usr/bin/env bash
echo "gh $*" >> "$CALLS"
case "$*" in
    "pr list"*) cat "$OPEN" ;;
    *"git/ref/heads/main"*) echo abc123 ;;
    *"--jq .content"*) printf 'LS0tCgojIFgKCiMjIExvZwoKLSBvbGQK' ;;
    *"-X PUT"* | *"-X POST"* | "pr create"* | "pr comment"*) ;;
    *"--jq .sha"*) exit 1 ;;
esac
"""


def run_drift_report(tmp_path, open_pr):
    """Run the script; `open_pr` is the output of the listing of open pull requests."""
    bin_directory = tmp_path / "bin"
    bin_directory.mkdir(parents=True)
    for name, text in (
        ("gh", STAND_IN),
        (
            "mise",
            '#!/usr/bin/env bash\necho "mise $*" >> "$CALLS"\n',
        ),
    ):
        path = bin_directory / name
        path.write_text(text)
        path.chmod(0o755)
    (tmp_path / "open").write_text(open_pr)
    (tmp_path / "summary.md").write_text("### Plan\n\n**dns**: no change\n")
    calls = tmp_path / "calls"
    calls.write_text("")
    tree = tmp_path / "tree"
    tree.mkdir()
    env = {
        "PATH": f"{bin_directory}:/usr/bin:/bin",
        "CALLS": str(calls),
        "OPEN": str(tmp_path / "open"),
        "GITHUB_REPOSITORY": "x/y",
        "GITHUB_OUTPUT": str(tmp_path / "output"),
    }
    done = subprocess.run(
        [str(TASKS / "drift-report"), str(tmp_path / "summary.md"), "https://run/1"],
        check=False,
        cwd=tree,
        env=env,
        capture_output=True,
        text=True,
    )
    return done, calls.read_text().splitlines(), tree


def drift_calls_faults(calls):
    """The calls the script made: it only reads. The pull request is opened or
    updated, signed, by the action that follows it in the workflow."""
    faults = []
    if any(
        c.startswith(("gh pr create", "gh pr comment", "gh pr edit")) for c in calls
    ):
        faults.append("a pull request is written by the task")
    if any("-X " in c or "--input" in c or "-f " in c for c in calls):
        faults.append("the platform is written through its API by the task")
    if any(" issue" in c or "/issues" in c for c in calls):
        faults.append("an issue is used")
    return faults


def drift_outputs(tmp_path):
    return dict(
        line.split("=", 1) for line in (tmp_path / "output").read_text().splitlines()
    )


def test_drift_reported_in_one_pull_request(tmp_path):
    done, calls, tree = run_drift_report(tmp_path / "none", "")
    assert done.returncode == 0, done.stderr
    assert not drift_calls_faults(calls)
    out = drift_outputs(tmp_path / "none")
    assert out["branch"].startswith("drift/") and out["number"] == ""
    record = next(tree.glob("work/*-drift-the-resources-differ-from-the-code.md"))
    assert out["record"] == f"work/{record.name}"
    text = record.read_text()
    assert "type: problem-report" in text
    assert "**dns**: no change" in text
    assert text.rstrip().splitlines()[-1].startswith("- ")
    assert not (tree / "work" / "INDEX.md").exists()

    # While a pull request of a drift is open, its branch and record are the ones
    # written: the action updates it, no second one is opened.
    opened = '{"number": 7, "headRefName": "drift/2026-12-01"}'
    done, calls, tree = run_drift_report(tmp_path / "open", opened)
    assert done.returncode == 0, done.stderr
    assert not drift_calls_faults(calls)
    out = drift_outputs(tmp_path / "open")
    assert out["branch"] == "drift/2026-12-01" and out["number"] == "7"
    assert (
        tree / "work" / "2026-12-01-drift-the-resources-differ-from-the-code.md"
    ).exists()


def test_drift_reported_in_one_pull_request_detects_violation():
    assert drift_calls_faults(["gh pr create --title t"])
    assert drift_calls_faults(["gh pr comment 7 --body x"])
    assert drift_calls_faults(["gh api -X PUT repos/x/y/contents/work/a.md"])
    assert drift_calls_faults(["gh issue create"])
    assert not drift_calls_faults(["gh pr list --state open"])


# What a failed run says: the summary, the address and the place of each error, and never its detail.


def load_diagnostics():
    from importlib.machinery import SourceFileLoader
    from importlib.util import module_from_spec, spec_from_loader

    loader = SourceFileLoader("diagnostics", str(TASKS / "show-diagnostics"))
    module = module_from_spec(spec_from_loader("diagnostics", loader))
    loader.exec_module(module)
    return module


FAILED_LOG = f"""[source-control] Initializing the backend...
[source-control] ╷
[source-control] │ Error: PUT https://api.example.invalid/environments: 403 Resource not accessible
[source-control] │
[source-control] │   with github_repository_environment.updates,
[source-control] │   on environments.tf line 38, in resource "github_repository_environment" "updates":
[source-control] │   38: resource "github_repository_environment" "updates" {{
[source-control] │
[source-control] │ the detail holds {MARKER} and ::add-mask::x
[source-control] ╵
"""


def test_a_failed_unit_says_why_without_the_detail():
    module = load_diagnostics()
    found = module.diagnostics(FAILED_LOG.splitlines())
    assert [(unit, kind) for unit, kind, _ in found] == [
        ("source-control", "error"),
        ("source-control", "at"),
        ("source-control", "in"),
    ]
    text = "\n".join(
        module.render(found, [], lambda _text, _values: [], ["source-control"])
    )
    assert "failed: source-control" in text
    assert "403 Resource not accessible" in text
    assert "github_repository_environment.updates" in text
    assert "environments.tf line 38" in text
    assert MARKER not in text
    assert "::" not in text


def test_a_failed_unit_says_why_without_the_detail_detects_violation():
    module = load_diagnostics()
    found = module.diagnostics(FAILED_LOG.splitlines())
    # A summary that holds a private value is not printed, and its place is said.
    text = "\n".join(
        module.render(
            found,
            [("x/inputs.enc.yaml: k", "403")],
            module.load_leak_check().findings,
            [],
        )
    )
    assert "403 Resource" not in text
    assert "x/inputs.enc.yaml: k" in text
    # A failure with no diagnostic at all is said, not hidden.
    assert "no error diagnostic" in "\n".join(
        module.render([], [], lambda _t, _v: [], ["dns"])
    )


SIBLING_CALL = re.compile(r'"\$\(dirname "\$0"\)/([A-Za-z0-9_.-]+)"')


def missing_siblings(folder):
    """The scripts a task of the folder calls beside itself that are not there."""
    return sorted(
        f"{task.name} calls {name}"
        for task in folder.iterdir()
        if task.is_file()
        for name in SIBLING_CALL.findall(task.read_text(errors="replace"))
        if not (folder / name).is_file()
    )


def test_every_script_a_pipeline_task_calls_beside_it_exists():
    assert SIBLING_CALL.search((TASKS / "plan").read_text()), (
        "the pattern finds no call"
    )
    assert missing_siblings(TASKS) == [], (
        "a task calls a script that is not beside it: call the mise task that replaced it"
    )


def test_every_script_a_pipeline_task_calls_beside_it_exists_detects_violation(
    tmp_path,
):
    (tmp_path / "plan").write_text(
        '#!/bin/bash\n"$(dirname "$0")/lib.sh"\n"$(dirname "$0")/classify" x\n'
    )
    (tmp_path / "lib.sh").write_text("")
    assert missing_siblings(tmp_path) == ["plan calls classify"]
