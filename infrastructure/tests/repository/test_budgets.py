"""The budgets of the moments and of the hosted jobs (R39, R40): thresholds of
the model, held by the limits the workflows declare.
"""

import importlib.util
import sys

import pytest
import yaml
from sysml_model import ROOT, export_model

WORKFLOWS = ROOT / ".github" / "workflows"

# The job that runs each moment, and the threshold that bounds it.
JOBS = {
    ("ci.yml", "check"): "maxCommitMomentSeconds",
    ("plan.yml", "plan"): "maxReviewMomentSeconds",
    ("apply.yml", "plan"): "maxPromotionPlanSeconds",
    ("apply.yml", "apply"): "maxPromotionApplySeconds",
    ("drift.yml", "drift"): "maxRuntimeMomentSeconds",
}

# The workflows of the infrastructure pipeline are moved to the root `.github/workflows/` and
# disabled in the import of the monorepo (no trigger, no job of the old shape); these checks read
# their triggers and jobs, so they return with the workflows, in the round named here.
SKIPPED_UNTIL_THE_PIPELINE_IS_REBOUND = (
    "the pipeline workflows are disabled in the import; see "
    "architecture/work/2026-12-03-monorepo-rebind-the-pipeline-and-the-deploys.md"
)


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


def time_faults(found, budgets):
    """`found` is {(workflow, job): the job}; `budgets` {(workflow, job): seconds}."""
    faults = []
    for key, seconds in budgets.items():
        job = found.get(key)
        if job is None:
            faults.append(f"{key}: no such job")
        elif "timeout-minutes" not in job:
            faults.append(f"{key}: no time limit")
        elif job["timeout-minutes"] * 60 > seconds:
            faults.append(f"{key}: its limit exceeds the budget of {seconds} s")
    return faults


def jobs_per_event(found):
    """{event: the number of jobs it starts}, over {workflow name: workflow}."""
    count = {}
    for workflow in found.values():
        # YAML reads the key `on` as the boolean true.
        events = workflow.get("on", workflow.get(True))
        for event in [events] if isinstance(events, str) else events:
            count[event] = count.get(event, 0) + len(workflow["jobs"])
    return count


@pytest.mark.skip(reason=SKIPPED_UNTIL_THE_PIPELINE_IS_REBOUND)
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


@pytest.mark.skip(reason=SKIPPED_UNTIL_THE_PIPELINE_IS_REBOUND)
def test_hosted_jobs_within_budget():
    declared = thresholds()["R40"]
    per_push, _ = declared["maxJobsPerPush"]
    at_once, _ = declared["maxConcurrentHostedJobs"]
    started = jobs_per_event(workflows())
    for event in ("pull_request", "push"):
        assert started[event] <= per_push, f"{event} starts {started[event]} jobs"
    # Three changes pushed at the same time do not queue.
    assert per_push * 3 <= at_once


def test_hosted_jobs_within_budget_detects_violation():
    one = {"on": {"push": None}, "jobs": {"a": {}, "b": {}}}
    two = {True: "push", "jobs": {"c": {}}}
    assert jobs_per_event({"one.yml": one, "two.yml": two}) == {"push": 3}
