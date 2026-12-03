"""Tests that run the repository's own tasks, on throwaway trees and with
stand-ins for what needs a cloud. Nothing here signs in anywhere.
"""

import json
import os
import re
import stat
import subprocess
from pathlib import Path

import pytest
import yaml

ROOT = Path(__file__).resolve().parents[2]
TASKS = ROOT / "mise-tasks"
MARKER = "marker-4c1e77-never-public"

# The workflows of the infrastructure pipeline are moved to the root `.github/workflows/` and
# disabled in the import of the monorepo (no trigger, no job of the old shape); these checks read
# their triggers and jobs, so they return with the workflows, in the round named here.
SKIPPED_UNTIL_THE_PIPELINE_IS_REBOUND = (
    "the pipeline workflows are disabled in the import; see "
    "architecture/work/2026-12-03-monorepo-rebind-the-pipeline-and-the-deploys.md"
)


def script(path, text):
    path.write_text(text)
    path.chmod(path.stat().st_mode | stat.S_IEXEC)


def run(command, cwd, env):
    return subprocess.run(
        command, cwd=cwd, env=env, check=False, capture_output=True, text=True
    )


class Validator:
    """The model check, with the validator replaced by a stand-in that counts
    its runs and says what a file tells it to say."""

    def __init__(self, tmp_path):
        self.count = tmp_path / "count"
        self.count.write_text("")
        self.says = tmp_path / "says"
        bin_directory = tmp_path / "bin"
        bin_directory.mkdir()
        script(
            bin_directory / "java",
            f"""#!/usr/bin/env bash
echo run >> "{self.count}"
cat "{self.says}" 2>/dev/null
cat > /dev/null
""",
        )
        self.model = tmp_path / "model.sysml"
        self.model.write_text("package One;\n")
        version = f"0.0.0-test-{tmp_path.name}"
        self.home = ROOT / ".cache" / "sysml-pilot" / version
        (self.home / "sysml").mkdir(parents=True, exist_ok=True)
        (self.home / "sysml" / f"jupyter-sysml-kernel-{version}-all.jar").write_text("")
        self.env = dict(
            os.environ,
            PATH=f"{bin_directory}:{os.environ['PATH']}",
            SYSML_PILOT_VERSION=version,
            SYSML_PILOT_RELEASE="test",
            SYSML_PILOT_SHA256="test",
            MISE_PROJECT_ROOT=str(ROOT),
        )

    def check(self):
        command = [str(TASKS / "model" / "check"), str(self.model)]
        return run(command, ROOT, self.env).returncode

    def runs(self):
        return len(self.count.read_text().split())

    def remove(self):
        for leftover in sorted(self.home.rglob("*"), reverse=True):
            leftover.unlink() if leftover.is_file() else leftover.rmdir()
        self.home.rmdir()


def test_unchanged_model_not_validated_again(tmp_path):
    validator = Validator(tmp_path)
    try:
        assert validator.check() == 0
        assert validator.runs() == 1
        assert validator.check() == 0
        assert validator.runs() == 1, "an unchanged model was validated again"

        validator.model.write_text("package Two;\n")
        assert validator.check() == 0
        assert validator.runs() == 2, "a changed model was not validated again"
    finally:
        validator.remove()


def test_unchanged_model_not_validated_again_detects_violation(tmp_path):
    # A model with an error fails, and is never recorded as passed.
    validator = Validator(tmp_path)
    try:
        validator.says.write_text("ERROR:something\n")
        assert validator.check() != 0
        assert validator.check() != 0
        assert validator.runs() == 2, "a model that failed was recorded as passed"
    finally:
        validator.remove()


def throwaway_tree(tmp_path):
    """A repository with two units and one that excludes itself, as ours do."""
    tree = tmp_path / "tree"
    (tree / "secrets").mkdir(parents=True)
    (tree / "secrets" / "plan.enc.yaml").write_text("{}\n")
    (tree / "root.hcl").write_text(
        'terraform {\n  source = "${get_terragrunt_dir()}//."\n}\n'
        'generate "backend" {\n  path      = "backend.tf"\n  if_exists = "overwrite"\n'
        '  contents  = "terraform {\\n  backend \\"local\\" {\\n    path = \\"${get_repo_root()}/.state/${path_relative_to_include()}.tfstate\\"\\n  }\\n}\\n"\n}\n'
    )
    for unit in ("first", "second", "by-hand"):
        (tree / unit).mkdir()
        text = 'include "root" {\n  path = find_in_parent_folders("root.hcl")\n}\n'
        if unit == "by-hand":
            text += 'exclude {\n  if      = true\n  actions = ["all"]\n}\n'
        (tree / unit / "terragrunt.hcl").write_text(text)
        (tree / unit / "main.tf").write_text(
            f'resource "terraform_data" "thing" {{\n  input = "{MARKER}-{unit}"\n}}\n'
        )
    (tree / ".gitignore").write_text(".state/\n.cache/\n")
    git = [
        "git",
        "-c",
        "user.email=t@example.org",
        "-c",
        "user.name=t",
        "-c",
        "commit.gpgsign=false",
    ]
    subprocess.run(["git", "init", "-q", "-b", "main", str(tree)], check=True)
    subprocess.run([*git, "add", "-A"], cwd=tree, check=True)
    subprocess.run([*git, "commit", "-q", "-m", "init"], cwd=tree, check=True)

    # The key service is replaced by a stand-in: it "decrypts" a file as it
    # is and "encrypts" by wrapping, so that a log never stays in clear.
    bin_directory = tmp_path / "bin"
    bin_directory.mkdir()
    script(
        bin_directory / "sops",
        """#!/usr/bin/env bash
if [ "$1" = decrypt ]; then echo '{}'; exit 0; fi
if [ "$1" = encrypt ]; then echo '{"sealed": true}'; exit 0; fi
exit 1
""",
    )
    env = dict(
        os.environ,
        PATH=f"{bin_directory}:{os.environ['PATH']}",
        GOOGLE_OAUTH_ACCESS_TOKEN="none",
        # The folder of the pipeline is the root of the throwaway tree, not the real one.
        MISE_PROJECT_ROOT=str(tree),
        TG_DOWNLOAD_DIR=str(tree / ".cache" / "terragrunt"),
    )
    for name in ("GITHUB_OUTPUT", "GOOGLE_APPLICATION_CREDENTIALS"):
        env.pop(name, None)
    return tree, env


def test_pipeline_tasks_plan_and_apply(tmp_path):
    tree, env = throwaway_tree(tmp_path)
    out = tree / ".cache" / "pipeline"

    planned = run([str(TASKS / "pipeline" / "plan")], tree, env)
    assert planned.returncode == 0, planned.stderr
    public = planned.stdout + planned.stderr
    assert "first: succeeded" in public and "second: succeeded" in public
    assert "by-hand: excluded" in public
    # Nothing OpenTofu printed is public, and no log stays in clear.
    assert MARKER not in public
    summary = (out / "summary.md").read_text()
    assert MARKER not in summary
    assert "**first**: 1 to create" in summary
    assert "- `terraform_data.thing`: create" in summary
    assert (out / "artifact" / "units").read_text().split() == ["first", "second"]
    assert not list((out / "log").glob("*.log")), "a log was left in clear"
    assert json.loads((out / "artifact" / "plan.log.enc.json").read_text()) == {
        "sealed": True
    }

    applied = run([str(TASKS / "pipeline" / "apply")], tree, env)
    assert applied.returncode == 0, applied.stderr
    assert MARKER not in applied.stdout + applied.stderr
    assert {path.name for path in (tree / ".state").iterdir()} == {
        "first.tfstate",
        "second.tfstate",
    }

    # What was applied is no longer a difference, and the unit that excludes
    # itself was never touched.
    again = run([str(TASKS / "pipeline" / "plan")], tree, env)
    assert again.returncode == 0, again.stderr
    assert (out / "artifact" / "units").read_text() == ""
    assert "**first**: no change" in (out / "summary.md").read_text()


def test_pipeline_tasks_plan_and_apply_detects_violation(tmp_path):
    # A unit that fails fails the task, and still shows no value.
    tree, env = throwaway_tree(tmp_path)
    (tree / "first" / "main.tf").write_text(f'resource "x" {{\n  # {MARKER}\n')

    planned = run([str(TASKS / "pipeline" / "plan")], tree, env)
    assert planned.returncode != 0
    assert "first: failed" in planned.stdout + planned.stderr
    assert MARKER not in planned.stdout + planned.stderr
    assert (
        "**first**: the plan failed"
        in (tree / ".cache" / "pipeline" / "summary.md").read_text()
    )

    # The apply task refuses what is not a unit.
    artifact = tree / ".cache" / "pipeline" / "artifact"
    artifact.mkdir(parents=True, exist_ok=True)
    (artifact / "units").write_text("../outside\n")
    applied = run([str(TASKS / "pipeline" / "apply")], tree, env)
    assert applied.returncode != 0
    assert "refused" in applied.stderr


def required_checks():
    rules = (ROOT / "source-control" / "rules.tf").read_text()
    listed = re.search(
        r"infrastructure-main = \{.*?checks\s+=\s+\[(.*?)\]", rules, re.DOTALL
    ).group(1)
    return set(re.findall(r'"([^"]+)"', listed))


def skippable_faults(required, found):
    """`found` is {file name: workflow}. A job that a condition can skip counts
    as passed on the platform; a check that is required therefore has none."""
    faults = []
    seen = set()
    for file, loaded in found.items():
        for identifier, job in loaded["jobs"].items():
            name = job.get("name", identifier)
            if name in required:
                seen.add(name)
                if "if" in job:
                    faults.append(f"{file}: the required check {name} can be skipped")
    return faults + [
        f"{name}: required, and no job reports it" for name in required - seen
    ]


def workflows():
    return {
        path.name: yaml.safe_load(path.read_text())
        for path in (ROOT.parent / ".github" / "workflows").glob("*.yml")
    }


def test_required_check_never_skipped():
    required = required_checks()
    assert required, "no required check found"
    assert not skippable_faults(required, workflows())


@pytest.mark.skip(reason=SKIPPED_UNTIL_THE_PIPELINE_IS_REBOUND)
def test_required_check_never_skipped_detects_violation():
    required = required_checks()
    found = workflows()
    found["ci.yml"]["jobs"]["check"]["if"] = "github.event_name == 'push'"
    assert skippable_faults(required, found)
    assert skippable_faults(required | {"A check nobody runs"}, workflows())
