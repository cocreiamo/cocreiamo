"""The folders a change touches, for the `changes` job of the root workflow ci.yml.

Each check is a function of its inputs; its companion (`_detects_violation`) feeds it a
deliberately wrong input.
"""

import changed_folders as cf


def test_a_change_touches_only_the_folders_it_lies_in():
    result = cf.touched(["architecture/decisions/x.md"])
    assert result["architecture"] and result["root"]
    assert not any(v for k, v in result.items() if k not in ("architecture", "root"))
    site = cf.touched([".github/workflows/site.yml"])
    assert site["www"] and site["services/sites"] and not site["architecture"]
    assert cf.output_name("services/status") == "services-status"


def test_a_change_touches_only_the_folders_it_lies_in_detects_violation():
    result = cf.touched(["services/status/src/index.ts"])
    assert not result["architecture"]
    assert result["services/status"]
    assert not result["services/sites"]


def test_shared_and_root_configuration_touch_every_folder():
    for path in ("shared/skills/x/SKILL.md", "mise.toml", ".github/workflows/ci.yml"):
        assert all(cf.touched([path]).values()), path


def test_shared_and_root_configuration_touch_every_folder_detects_violation():
    assert all(cf.touched([], everything=True).values())
    assert cf.changed_paths("", "HEAD") is None
    assert cf.changed_paths("0" * 40, "HEAD") is None
    assert not all(cf.touched(["README.md"]).values())
    assert cf.touched(["README.md"])["root"]
    assert not cf.touched(["README.md"])["www"]


def test_third_party_changes_touch_no_folder():
    result = cf.touched(
        ["third_party/postgres/src/backend/main.c", "third_party/loki/README.md"]
    )
    assert result["root"]
    assert not any(v for k, v in result.items() if k != "root")


def test_third_party_changes_touch_no_folder_detects_violation():
    assert cf.touched(["third_party/postgres/METADATA.toml", "www/index.html"])["www"]


def test_components_lists_the_touched_folders(capsys):
    import io
    import sys

    sys.stdin = io.StringIO("services/status/src/index.ts\n")
    assert cf.main(["--paths-from-stdin", "--components"]) == 0
    assert capsys.readouterr().out.strip() == 'components=["services/status"]'
