"""The task that names the components a change touches, run with stand-ins for the build tool
and the tool that compares two revisions, in a real git repository."""

import subprocess

from standins import StandIns
from sysml_model import ROOT

TASK = ROOT / "mise-tasks" / "components" / "show"
COMPONENTS = "www\nservices/status\nservices/sites\n"


def git(cwd, *args):
    subprocess.run(["git", *args], cwd=cwd, check=True, capture_output=True)


def repository(tmp_path, history=True):
    repo = tmp_path / "repo"
    repo.mkdir()
    git(repo, "init", "-q", "-b", "main")
    git(repo, "config", "user.email", "test@example.invalid")
    git(repo, "config", "user.name", "test")
    git(repo, "config", "commit.gpgsign", "false")
    (repo / "a").write_text("1")
    git(repo, "add", "a")
    git(repo, "commit", "-q", "-m", "first")
    if history:
        git(repo, "branch", "base")
    else:
        git(repo, "checkout", "-q", "--orphan", "base")
        git(repo, "commit", "-q", "--allow-empty", "-m", "unrelated")
        git(repo, "checkout", "-q", "main")
    (repo / "a").write_text("2")
    git(repo, "commit", "-q", "-am", "second")
    return repo


def show(tmp_path, affected, history=True, components=COMPONENTS):
    stand = StandIns(tmp_path / "fake")
    stand.add("bazelisk", f"printf '{components}'")
    stand.add("target-determinator", f"printf '{affected}'")
    result = stand.run([TASK], cwd=repository(tmp_path, history), usage_base="base")
    return result, stand


def components_line(result):
    return result.stdout.strip().splitlines()[0]


def checks_line(result):
    return next(
        line for line in result.stdout.splitlines() if line.startswith("checks=")
    )


def test_a_change_touches_only_the_folders_it_lies_in(tmp_path):
    result, _ = show(
        tmp_path, "//services/status:test\n//services/status:lint\n//shared/bazel:x\n"
    )
    assert result.returncode == 0, result.stderr
    assert components_line(result) == 'components=["services/status"]'
    assert checks_line(result) == 'checks=[{"folder":"services/status","task":"check"}]'


def test_a_change_touches_only_the_folders_it_lies_in_detects_violation(tmp_path):
    result, _ = show(tmp_path, "//www:site\n//services/sites:test\n")
    assert components_line(result) == 'components=["services/sites","www"]'
    assert "services/status" not in result.stdout
    # A folder that declares `static:check` is two jobs, its checks and its tests.
    stand = StandIns(tmp_path / "split")
    stand.add("bazelisk", "printf 'www\\n'")
    stand.add("target-determinator", "printf '//www:site\\n'")
    (tmp_path / "split-repo").mkdir()
    root = repository(tmp_path / "split-repo")
    (root / "www").mkdir()
    (root / "www" / "mise.toml").write_text('[tasks."static:check"]\nrun = "true"\n')
    split = stand.run([TASK], cwd=root, usage_base="base")
    assert checks_line(split) == (
        'checks=[{"folder":"www","task":"static:check"},{"folder":"www","task":"test"}]'
    )


def test_a_change_that_cannot_be_compared_touches_every_component(tmp_path):
    result, stand = show(tmp_path, "//www:site\n", history=False)
    assert result.returncode == 0, result.stderr
    assert (
        components_line(result)
        == 'components=["services/sites","services/status","www"]'
    )
    assert stand.calls("target-determinator") == []


def test_a_change_that_cannot_be_compared_touches_every_component_detects_violation(
    tmp_path,
):
    compared, _ = show(tmp_path, "//www:site\n", history=True)
    assert components_line(compared) == 'components=["www"]'


def third_party_faults(ignored, folders):
    """Why a change under third_party could name a component: the build tool reads the
    folder, or a fork has no METADATA.toml that says what it is."""
    faults = (
        [] if "third_party" in ignored.split() else ["the build tool reads third_party"]
    )
    return faults + [
        f"{f.name} has no METADATA.toml"
        for f in folders
        if not (f / "METADATA.toml").exists()
    ]


def show_tests(
    tmp_path, affected, history=True, tests="//www:t\\n//services/status:t\\n"
):
    stand = StandIns(tmp_path / "fake")
    stand.add(
        "bazelisk",
        f"""case "$*" in *query_file*) cp "${{2#--query_file=}}" "{tmp_path}/query"; printf '{tests}';; *) printf '{COMPONENTS}';; esac""",
    )
    stand.add("target-determinator", f"printf '{affected}'")
    result = stand.run(
        [TASK], cwd=repository(tmp_path, history), usage_base="base", usage_tests="true"
    )
    return result, stand


def test_the_comparison_is_made_once_for_components_and_tests(tmp_path):
    label = "//:.aspect_rules_js/node_modules/@babel+parser@7.29.17/dir"
    result, stand = show_tests(
        tmp_path, f"//www:site\n//services/status:test\n{label}\n"
    )
    assert result.returncode == 0, result.stderr
    # A name with a plus is no word of the query language: each label is quoted.
    assert f'"{label}"' in (tmp_path / "query").read_text()
    lines = result.stdout.strip().splitlines()
    assert lines[0] == 'components=["services/status","www"]'
    assert lines[-1] == "tests=//www:t //services/status:t"
    assert len(stand.calls("target-determinator")) == 1


def test_the_comparison_is_made_once_for_components_and_tests_detects_violation(
    tmp_path,
):
    # No test affected: the word the next job reads as "nothing to test"; no comparison: every test.
    result, _ = show_tests(tmp_path, "//www:site\n", tests="")
    assert result.stdout.strip().splitlines()[-1] == "tests=none"
    (tmp_path / "b").mkdir()
    result, stand = show_tests(tmp_path / "b", "//www:site\n", history=False)
    assert result.stdout.strip().splitlines()[-1] == "tests=//..."
    assert stand.calls("target-determinator") == []


def test_third_party_changes_touch_no_folder():
    folders = [f for f in (ROOT.parent / "third_party").iterdir() if f.is_dir()]
    assert folders
    assert third_party_faults((ROOT.parent / ".bazelignore").read_text(), folders) == []


def test_third_party_changes_touch_no_folder_detects_violation(tmp_path):
    ignored = (ROOT.parent / ".bazelignore").read_text()
    assert third_party_faults(ignored.replace("third_party", ""), [])
    (tmp_path / "fork").mkdir()
    assert third_party_faults(ignored, [tmp_path / "fork"])


def tree_wide_faults(query, build_text):
    """Why a test that reads the whole tree could be left out of a change's tests."""
    faults = (
        [] if "tree-wide" in query else ["the query leaves out the tree-wide tests"]
    )
    return faults + (
        [] if "tree_wide = [" in build_text else ["shared/ tags no tree-wide test"]
    )


def test_the_tests_that_read_the_whole_tree_run_for_every_change(tmp_path):
    result, _ = show_tests(tmp_path, "//www:site\n")
    assert result.returncode == 0, result.stderr
    query = (tmp_path / "query").read_text()
    assert tree_wide_faults(query, (ROOT / "BUILD.bazel").read_text()) == []


def test_the_tests_that_read_the_whole_tree_run_for_every_change_detects_violation():
    assert tree_wide_faults("tests(//...) intersect set()", "") == [
        "the query leaves out the tree-wide tests",
        "shared/ tags no tree-wide test",
    ]
