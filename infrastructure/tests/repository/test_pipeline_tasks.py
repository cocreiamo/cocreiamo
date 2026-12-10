"""The tasks of the pipeline and of the maintainer, run as processes against stand-ins.

Each task runs from a copy of `mise-tasks/` in a temporary tree, with `MISE_PROJECT_ROOT` at a
temporary root that holds the units, the secrets files and the apps of the case. Every tool
that reaches a platform (`gh`, `curl`, `sops`, `gcloud`, `terragrunt`, `tofu`, `openssl`,
`cf-terraforming`) is a stand-in on the path that records its call, so a refusal that regresses
shows as "the tool was called" and nothing real ever starts. No network.
"""

import json
import shutil
import stat
import subprocess
import sys
from pathlib import Path

import pytest
from standins import StandIns

ROOT = Path(__file__).resolve().parents[2]
MARKER = "marker-91c2e4-never-public"
OPAQUE = "opaque-value-31b7"


SABOTAGED = False


@pytest.fixture
def sabotage(monkeypatch):
    """A tree whose every task does nothing: what a regression of a task would be."""
    monkeypatch.setattr(sys.modules[__name__], "SABOTAGED", True)


class Tree:
    """A temporary copy of the tasks, a temporary root, and the stand-ins."""

    def __init__(self, tmp_path):
        self.stand = StandIns(tmp_path / "stand")
        self.tasks = tmp_path / "mise-tasks"
        shutil.copytree(ROOT / "mise-tasks", self.tasks)
        if SABOTAGED:
            for task in self.tasks.rglob("*"):
                if task.is_file():
                    task.write_text(
                        ":\n" if task.suffix == ".sh" else "#!/bin/bash\nexit 0\n"
                    )
        self.root = tmp_path / "root"
        self.root.mkdir()
        subprocess.run(["git", "init", "-q", str(tmp_path)], check=True)
        for tool in ("gcloud", "sops", "tofu"):
            self.stand.add(tool)
        self.stand.add("gcloud", "echo access-token-from-gcloud")
        # `sops decrypt` gives an empty object of credentials; `encrypt` passes its input on.
        self.stand.add(
            "sops",
            'case "$1" in decrypt) echo "{}";; *) cat >/dev/null; echo "{}";; esac',
        )

    def replace(self, task, body="exit 0"):
        """A stand-in for a sibling task that the task under test calls."""
        path = self.tasks / "pipeline" / task
        path.write_text(
            f'#!/bin/bash\nprintf \'%s\\n\' "$*" >> "$FAKE_DIR/{task}.calls"\n{body}\n'
        )
        path.chmod(path.stat().st_mode | stat.S_IXUSR)

    def write(self, name, text=""):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)
        return path

    def run(self, task, *arguments, stdin=None, **env):
        return self.stand.run(
            [self.tasks / task, *arguments],
            input=stdin,
            cwd=self.root,
            MISE_PROJECT_ROOT=str(self.root),
            GOOGLE_OAUTH_ACCESS_TOKEN="already-signed-in",
            **env,
        )


@pytest.fixture
def tree(tmp_path):
    return Tree(tmp_path)


# ---- secrets:set -----------------------------------------------------------------------------------


@pytest.fixture
def secrets(tree):
    tree.write("secrets/plan.enc.yaml", "original")
    (tree.root / "secrets" / "apply").mkdir()
    # `sops encrypt` writes the "encrypted" file; the argument list is what the test reads.
    tree.stand.add(
        "sops",
        'case "$1" in decrypt) echo "{\\"A\\":\\"1\\"}";; *) cat; esac',
    )
    return tree


def set_secret(tree, name, value, *flags):
    return tree.run(
        "secrets/set",
        *flags,
        stdin=value,
        usage_name=name,
        **({"usage_apply": "true"} if flags else {}),
    )


def test_a_secret_is_written_only_into_its_own_file(secrets):
    result = set_secret(secrets, "NEW_TOKEN", OPAQUE)
    assert result.returncode == 0, result.stderr
    written = (secrets.root / "secrets" / "plan.enc.yaml").read_text()
    assert OPAQUE in written and '"A"' in written, "the value joins the existing ones"
    assert not (secrets.root / "secrets" / "plan.enc.yaml.new").exists()
    calls = "".join("".join(secrets.stand.calls(t)) for t in ("sops", "gcloud"))
    assert OPAQUE not in calls
    assert OPAQUE not in result.stdout + result.stderr


def test_a_secret_is_written_only_into_its_own_file_apply_credential(secrets):
    result = set_secret(secrets, "NEW_TOKEN", OPAQUE, "--apply")
    assert result.returncode == 0, result.stderr
    assert (
        OPAQUE
        in (secrets.root / "secrets" / "apply" / "NEW_TOKEN.enc.yaml").read_text()
    )
    assert (secrets.root / "secrets" / "plan.enc.yaml").read_text() == "original"


@pytest.mark.parametrize("name", ["lower", "1ABC", "A-B", "A B", "A;B"])
def test_a_secret_is_written_only_into_its_own_file_name(secrets, name):
    result = set_secret(secrets, name, OPAQUE)
    assert result.returncode == 2
    assert secrets.stand.calls("gcloud") == [] and secrets.stand.calls("sops") == []


@pytest.mark.parametrize("value", ["", "\n"])
def test_a_secret_is_written_only_into_its_own_file_empty_value(secrets, value):
    result = set_secret(secrets, "NEW_TOKEN", value)
    assert result.returncode == 1 and "nothing is written" in result.stderr
    assert (secrets.root / "secrets" / "plan.enc.yaml").read_text() == "original"
    assert not list((secrets.root / "secrets").glob("*.new"))


def test_a_secret_is_written_only_into_its_own_file_failed_encryption(secrets):
    secrets.stand.add(
        "sops", 'case "$1" in decrypt) echo "{}";; *) cat >/dev/null; exit 1;; esac'
    )
    result = set_secret(secrets, "NEW_TOKEN", OPAQUE)
    assert result.returncode != 0
    assert (secrets.root / "secrets" / "plan.enc.yaml").read_text() == "original"


# ---- bootstrap --------------------------------------------------------------------------------------


@pytest.fixture
def bootstrap(tree):
    tree.stand.add("terragrunt")
    tree.stand.add("gh", "echo gh-token")
    tree.write("bootstrap/terragrunt.hcl")
    return tree


def test_the_bootstrap_runs_only_what_it_is_asked_for(bootstrap):
    result = bootstrap.run("bootstrap")
    assert result.returncode == 2 and "usage:" in result.stderr
    assert bootstrap.stand.calls("terragrunt") == []


def test_the_bootstrap_runs_only_what_it_is_asked_for_plan_file(bootstrap):
    plan = f"{bootstrap.root}/.cache/plans/bootstrap.tfplan"
    assert bootstrap.run("bootstrap", "plan").returncode == 0
    assert bootstrap.run("bootstrap", "apply").returncode == 0
    planned, applied = bootstrap.stand.calls("terragrunt")
    assert planned == f"run -- plan -input=false -out={plan}"
    assert applied == f"run -- apply -input=false {plan}"


def test_the_bootstrap_runs_only_what_it_is_asked_for_local_state(bootstrap):
    bootstrap.run("bootstrap", "plan")
    bootstrap.run("bootstrap", "plan", BOOTSTRAP_LOCAL_STATE="1")
    bootstrap.run("bootstrap", "plan", BOOTSTRAP_LOCAL_STATE="0")
    plain, local, other = bootstrap.stand.calls("terragrunt")
    assert "--feature" not in plain and "--feature local_state=true" in local
    assert "--feature" not in other


def test_the_bootstrap_runs_only_what_it_is_asked_for_argument(bootstrap):
    result = bootstrap.run("bootstrap", "state", "list")
    assert result.returncode == 0
    assert bootstrap.stand.calls("terragrunt") == ["run -- state list"]
    assert "gh-token" not in result.stdout + result.stderr


# ---- adopt:draft -------------------------------------------------------------------------------------


@pytest.mark.parametrize(
    "kind",
    ["google_project", "cloudflare", "cloudflare_", "cloudflare_X", "cloudflare_a;b"],
)
def test_a_draft_and_a_downloaded_run_stay_in_the_cache_kind(tree, kind):
    result = tree.run("adopt/draft", usage_kind=kind)
    assert result.returncode == 2
    assert tree.stand.calls("tofu") == [] and tree.stand.calls("sops") == []
    assert not (tree.root / ".cache" / "draft").exists()


def test_a_draft_and_a_downloaded_run_stay_in_the_cache(tree):
    tree.stand.add("cf-terraforming", 'echo \'resource "cloudflare_zone" "a" {}\'')
    result = tree.run("adopt/draft", usage_kind="cloudflare_zone", usage_zone="z1")
    assert result.returncode == 0, result.stderr
    assert "1 resources" in result.stdout
    written = {
        p.relative_to(tree.root).parts[0] for p in tree.root.rglob("*") if p.is_file()
    }
    assert written == {".cache"}
    assert (tree.root / ".cache" / "draft" / "cloudflare_zone.z1.tf").is_file()
    assert "--zone z1" in tree.stand.calls("cf-terraforming")[0]


# ---- plan:show ---------------------------------------------------------------------------------------


@pytest.mark.parametrize("run", ["abc", "12a", "../x", "1 2", ""])
def test_a_draft_and_a_downloaded_run_stay_in_the_cache_run_id(tree, run):
    tree.stand.add("gh")
    result = tree.run("plan/show", usage_run=run) if run else tree.run("plan/show")
    assert result.returncode != 0
    assert tree.stand.calls("gh") == []


def test_a_draft_and_a_downloaded_run_stay_in_the_cache_run(tree):
    tree.stand.add("gh", 'mkdir -p "$5"')
    result = tree.run("plan/show", usage_run="42")
    assert result.returncode == 0, result.stderr
    assert tree.stand.calls("gh") == [
        f"run download 42 --dir {tree.root}/.cache/shown/42"
    ]


# ---- code:test -----------------------------------------------------------------------------------------


def test_code_test_tests_every_directory_that_holds_a_tftest_file(tree):
    tree.stand.add(
        "tofu", '[ "$1 $2" != "-chdir=./bad test" ] || { echo failing; exit 1; }'
    )
    for unit in ("good", "bad", "nested/inner"):
        tree.write(f"{unit}/tests/x.tftest.hcl")
    tree.write("untested/main.tf")
    tree.write(".cache/tofu/old/tests/y.tftest.hcl")
    result = tree.run("code/test")
    assert result.returncode != 0
    tested = sorted(
        c.split()[0].removeprefix("-chdir=")
        for c in tree.stand.calls("tofu")
        if c.endswith(" test")
    )
    assert tested == ["./bad", "./good", "./nested/inner"]
    assert "failing" in result.stdout


def test_code_test_tests_every_directory_that_holds_a_tftest_file_passes(tree):
    tree.write("good/tests/x.tftest.hcl")
    assert tree.run("code/test").returncode == 0


def test_a_secret_is_written_only_into_its_own_file_detects_violation(
    sabotage, secrets
):
    with pytest.raises((AssertionError, ValueError, OSError)):
        test_a_secret_is_written_only_into_its_own_file(secrets)


def test_a_secret_is_written_only_into_its_own_file_apply_credential_detects_violation(
    sabotage, secrets
):
    with pytest.raises((AssertionError, ValueError, OSError)):
        test_a_secret_is_written_only_into_its_own_file_apply_credential(secrets)


def test_a_secret_is_written_only_into_its_own_file_name_detects_violation(
    sabotage, secrets
):
    with pytest.raises((AssertionError, ValueError, OSError)):
        test_a_secret_is_written_only_into_its_own_file_name(secrets, "lower")


def test_a_secret_is_written_only_into_its_own_file_empty_value_detects_violation(
    sabotage, secrets
):
    with pytest.raises((AssertionError, ValueError, OSError)):
        test_a_secret_is_written_only_into_its_own_file_empty_value(secrets, "")


def test_a_secret_is_written_only_into_its_own_file_failed_encryption_detects_violation(
    sabotage, secrets
):
    with pytest.raises((AssertionError, ValueError, OSError)):
        test_a_secret_is_written_only_into_its_own_file_failed_encryption(secrets)


def test_the_bootstrap_runs_only_what_it_is_asked_for_detects_violation(
    sabotage, bootstrap
):
    with pytest.raises((AssertionError, ValueError, OSError)):
        test_the_bootstrap_runs_only_what_it_is_asked_for(bootstrap)


def test_the_bootstrap_runs_only_what_it_is_asked_for_plan_file_detects_violation(
    sabotage, bootstrap
):
    with pytest.raises((AssertionError, ValueError, OSError)):
        test_the_bootstrap_runs_only_what_it_is_asked_for_plan_file(bootstrap)


def test_the_bootstrap_runs_only_what_it_is_asked_for_local_state_detects_violation(
    sabotage, bootstrap
):
    with pytest.raises((AssertionError, ValueError, OSError)):
        test_the_bootstrap_runs_only_what_it_is_asked_for_local_state(bootstrap)


def test_the_bootstrap_runs_only_what_it_is_asked_for_argument_detects_violation(
    sabotage, bootstrap
):
    with pytest.raises((AssertionError, ValueError, OSError)):
        test_the_bootstrap_runs_only_what_it_is_asked_for_argument(bootstrap)


def test_a_draft_and_a_downloaded_run_stay_in_the_cache_kind_detects_violation(
    sabotage, tree
):
    with pytest.raises((AssertionError, ValueError, OSError)):
        test_a_draft_and_a_downloaded_run_stay_in_the_cache_kind(tree, "google_project")


def test_a_draft_and_a_downloaded_run_stay_in_the_cache_detects_violation(
    sabotage, tree
):
    with pytest.raises((AssertionError, ValueError, OSError)):
        test_a_draft_and_a_downloaded_run_stay_in_the_cache(tree)


def test_a_draft_and_a_downloaded_run_stay_in_the_cache_run_id_detects_violation(
    sabotage, tree
):
    with pytest.raises((AssertionError, ValueError, OSError)):
        test_a_draft_and_a_downloaded_run_stay_in_the_cache_run_id(tree, "abc")


def test_a_draft_and_a_downloaded_run_stay_in_the_cache_run_detects_violation(
    sabotage, tree
):
    with pytest.raises((AssertionError, ValueError, OSError)):
        test_a_draft_and_a_downloaded_run_stay_in_the_cache_run(tree)


def test_code_test_tests_every_directory_that_holds_a_tftest_file_detects_violation(
    sabotage, tree
):
    with pytest.raises((AssertionError, ValueError, OSError)):
        test_code_test_tests_every_directory_that_holds_a_tftest_file(tree)


def test_code_test_tests_every_directory_that_holds_a_tftest_file_passes_detects_violation(
    tree,
):
    tree.stand.add("tofu", "exit 1")
    with pytest.raises(AssertionError):
        test_code_test_tests_every_directory_that_holds_a_tftest_file_passes(tree)


