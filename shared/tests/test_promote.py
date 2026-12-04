"""components:promote: the green ref of a component advances only on its own pass.

The task runs against stand-ins for `bazelisk`, `mise`, `git` and `gh`: a red test or a
red check must leave the ref untouched, which shows as no call to `gh api`.
"""

import pytest
from sysml_model import ROOT
from standins import StandIns

PROMOTE = ROOT / "mise-tasks" / "components" / "promote"
SHA = "0123456789abcdef0123456789abcdef01234567"
PACKAGES = "services/status\nshared"


@pytest.fixture
def tools(tmp_path):
    stand = StandIns(tmp_path)
    stand.add(
        "bazelisk",
        """case "$*" in
  query\\ attr*) cat "$FAKE_DIR/packages";;
  query\\ tests*) cat "$FAKE_DIR/tests" 2>/dev/null;;
  test*) [ ! -f "$FAKE_DIR/red_test" ];;
esac""",
    )
    stand.add(
        "mise", 'grep -qxF "$2" "$FAKE_DIR/red_checks" 2>/dev/null && exit 1; exit 0'
    )
    stand.add("git", f"echo {SHA}")
    stand.add(
        "gh",
        """case "$*" in
  *--method*) exit 0;;
  *) [ -f "$FAKE_DIR/ref_exists" ];;
esac""",
    )
    stand.file("packages", PACKAGES + "\n")
    stand.file("tests", "//shared:test_a\n//services/status:test_b\n")
    return stand


def promote(tools, folder="services/status"):
    return tools.run([PROMOTE], usage_folder=folder, GITHUB_REPOSITORY="o/r")


def writes(tools):
    return [c for c in tools.calls("gh") if "--method" in c]


def test_component_green_advances_only_on_its_own_pass(tools):
    result = promote(tools)
    assert result.returncode == 0, result.stderr
    # Every package the component depends on is tested and checked, the tests as one call.
    assert (
        tools.calls("bazelisk")[-1] == "test //shared:test_a //services/status:test_b"
    )
    assert [c for c in tools.calls("mise")] == [
        "run //services/status:check",
        "run //shared:check",
    ]
    assert f"green/services/status -> {SHA}" in result.stdout


def test_component_green_advances_only_on_its_own_pass_detects_violation(tools):
    # A red test of any package of the component leaves the ref where it was.
    tools.file("red_test")
    result = promote(tools)
    assert result.returncode != 0
    assert writes(tools) == []
    assert tools.calls("mise") == [], "no check runs after a red test"


def test_component_green_advances_only_on_its_own_pass_red_check(tools):
    tools.file("red_checks", "//shared:check\n")
    result = promote(tools)
    assert result.returncode != 0
    assert writes(tools) == []


def test_component_green_advances_only_on_its_own_pass_no_test(tools):
    tools.file("tests", "")
    result = promote(tools)
    assert result.returncode == 0, result.stderr
    assert not [c for c in tools.calls("bazelisk") if c.startswith("test")]
    assert len(tools.calls("mise")) == 2


def test_component_green_advances_only_on_its_own_pass_new_ref(tools):
    result = promote(tools)
    assert result.returncode == 0
    (call,) = writes(tools)
    assert "--method POST" in call and "git/refs " in call + " "
    assert f"sha={SHA}" in call and "ref=refs/heads/green/services/status" in call


def test_component_green_advances_only_on_its_own_pass_existing_ref_without_force(
    tools,
):
    tools.file("ref_exists")
    result = promote(tools)
    assert result.returncode == 0
    (call,) = writes(tools)
    assert "--method PATCH" in call
    assert "git/refs/heads/green/services/status" in call
    assert "force=false" in call, "a ref that is not a fast-forward must be refused"
