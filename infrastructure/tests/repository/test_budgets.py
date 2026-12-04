"""The budgets of the moments and of the hosted jobs (R39, R40): thresholds of
the model, held by the limits the workflows declare.
"""

import importlib.util
import sys

import yaml
from sysml_model import ROOT, export_model

# GitHub reads the workflows only from the root of the monorepo, which this folder is a part of.
WORKFLOWS = ROOT.parent / ".github" / "workflows"

# The job that runs each moment, and the threshold that bounds it. The commit moment is the job
# of the folders, a matrix with one leg per changed folder, in the one CI of the monorepo; it calls the reusable check, whose limit it gives.
JOBS = {
    ("ci.yml", "folders"): "maxCommitMomentSeconds",
    ("plan.yml", "plan"): "maxReviewMomentSeconds",
    ("apply.yml", "plan"): "maxPromotionPlanSeconds",
    ("apply.yml", "apply"): "maxPromotionApplySeconds",
    ("drift.yml", "drift"): "maxRuntimeMomentSeconds",
}


def thresholds():
    # The reading of a threshold is the organization's, not a second one here;
    # it imports the reader of the model, which lives next to the task that traces.
    sys.path.insert(0, str(ROOT.parent / "shared" / "mise-tasks" / "requirements"))
    spec = importlib.util.spec_from_file_location(
        "shared_sysml_model", ROOT.parent / "shared" / "tests" / "sysml_model.py"
    )
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.thresholds(export_model())


def workflows():
    return {
        path.name: yaml.safe_load(path.read_text()) for path in WORKFLOWS.glob("*.yml")
    }


def limit(job):
    """The limit of a job in minutes: its own, or the one it gives the reusable workflow it calls."""
    return job.get("timeout-minutes", job.get("with", {}).get("timeout-minutes"))


def time_faults(found, budgets):
    """`found` is {(workflow, job): the job}; `budgets` {(workflow, job): seconds}."""
    faults = []
    for key, seconds in budgets.items():
        job = found.get(key)
        if job is None:
            faults.append(f"{key}: no such job")
        elif limit(job) is None:
            faults.append(f"{key}: no time limit")
        elif limit(job) * 60 > seconds:
            faults.append(f"{key}: its limit exceeds the budget of {seconds} s")
    return faults


# What a change of this folder starts, among the workflows of the monorepo: the workflows of the
# pipeline, and the one job of the CI that checks this folder. The jobs the CI starts for the other
# folders and for the whole tree are the monorepo's, not this folder's.
PIPELINE_WORKFLOWS = ("plan.yml", "apply.yml", "drift.yml", "updates.yml")
CHECK_JOB = ("ci.yml", "folders")


def started_by_this_folder(found):
    """{workflow name: workflow} of `found`, reduced to what a change of this folder starts."""
    kept = {name: found[name] for name in PIPELINE_WORKFLOWS if name in found}
    name, identifier = CHECK_JOB
    if name in found and identifier in found[name]["jobs"]:
        kept[name] = {
            **found[name],
            "jobs": {identifier: found[name]["jobs"][identifier]},
        }
    return kept


def jobs_per_event(found):
    """{event: the number of jobs it starts}, over {workflow name: workflow}."""
    count = {}
    for workflow in found.values():
        # YAML reads the key `on` as the boolean true.
        events = workflow.get("on", workflow.get(True))
        for event in [events] if isinstance(events, str) else events:
            count[event] = count.get(event, 0) + len(workflow["jobs"])
    return count


def test_moments_within_budget():
    declared = thresholds()["R39"]
    assert set(declared) == set(JOBS.values())
    budgets = {}
    for key, name in JOBS.items():
        value, unit = declared[name]
        assert unit == "s", f"{name} is a duration in seconds"
        budgets[key] = int(value)
    found = {
        (name, identifier): job
        for name, workflow in workflows().items()
        for identifier, job in workflow["jobs"].items()
    }
    assert not time_faults(found, budgets)


def test_moments_within_budget_detects_violation():
    budgets = {("a.yml", "job"): 300}
    assert time_faults({("a.yml", "job"): {"timeout-minutes": 5}}, budgets) == []
    assert time_faults({("a.yml", "job"): {"timeout-minutes": 6}}, budgets)
    assert time_faults({("a.yml", "job"): {}}, budgets)
    assert time_faults({}, budgets)
    # A job that calls a reusable workflow gives it its limit.
    called = {"uses": "./x.yml", "with": {"timeout-minutes": 5}}
    assert time_faults({("a.yml", "job"): called}, budgets) == []
    called["with"]["timeout-minutes"] = 6
    assert time_faults({("a.yml", "job"): called}, budgets)


def test_hosted_jobs_within_budget():
    declared = thresholds()["R40"]
    per_push, _ = declared["maxJobsPerPush"]
    at_once, _ = declared["maxConcurrentHostedJobs"]
    started = jobs_per_event(started_by_this_folder(workflows()))
    for event in ("pull_request", "push"):
        assert started[event] <= per_push, f"{event} starts {started[event]} jobs"
    # Three changes pushed at the same time do not queue.
    assert per_push * 3 <= at_once


def test_hosted_jobs_within_budget_detects_violation():
    one = {"on": {"push": None}, "jobs": {"a": {}, "b": {}}}
    two = {True: "push", "jobs": {"c": {}}}
    assert jobs_per_event({"one.yml": one, "two.yml": two}) == {"push": 3}
    # The jobs the CI starts for the other folders are not this folder's.
    ci = {"on": ["push"], "jobs": {"folders": {}, "www-site": {}, "required": {}}}
    deploy = {"on": ["push"], "jobs": {"deploy": {}}}
    kept = started_by_this_folder({"ci.yml": ci, "deploy-sites.yml": deploy})
    assert jobs_per_event(kept) == {"push": 1}
