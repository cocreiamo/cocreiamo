"""Third-party snapshots are refreshed from upstream (mise-tasks/third_party/third_party_refresh.py).

The comparison runs over a repository made in a temporary directory, with stand-ins for Copybara
(through mise), git and the platform CLI; each companion test feeds it a deliberately wrong input.
"""

import pytest
import third_party_refresh as tp
from standins import StandIns
from sysml_model import ROOT

SKY = """core.workflow()
third_party("pgvector", "https://github.com/cocreiamo/anima-pgvector", "master")
third_party("loki", "https://github.com/cocreiamo/loki", "main")
"""
META = """# What this snapshot is.

upstream = "https://github.com/pgvector/pgvector"
upstream_ref = "master"
upstream_commit = "0000000000000000000000000000000000000001"  # based on
fork = "https://github.com/cocreiamo/anima-pgvector"
fork_ref = "master"
fork_commit = "0000000000000000000000000000000000000001"
license = "PostgreSQL"  # SPDX
ahead_by = 0  # ours
behind_by = 12  # theirs
imported = "2026-12-04"
"""


def repository(tmp_path, sky=SKY, names=("pgvector", "loki")):
    tmp_path.mkdir(parents=True, exist_ok=True)
    (tmp_path / "copy.bara.sky").write_text(sky)
    for name in names:
        folder = tmp_path / "third_party" / name
        folder.mkdir(parents=True)
        (folder / "METADATA.toml").write_text(
            META.replace("pgvector/pgvector", f"{name}/{name}")
            .replace("anima-pgvector", name if name == "loki" else "anima-pgvector")
            .replace("master", "main" if name == "loki" else "master")
        )
        (folder / "old.c").write_text("old")
    return tmp_path


def test_third_party_snapshots_are_refreshed_from_upstream(tmp_path, monkeypatch):
    # The workflows are read from copy.bara.sky and agree with the metadata of each snapshot.
    assert tp.workflows(SKY) == {
        "pgvector": ("https://github.com/cocreiamo/anima-pgvector", "master"),
        "loki": ("https://github.com/cocreiamo/loki", "main"),
    }
    root = repository(tmp_path / "repo")
    assert tp.drift(root) == []
    real = ROOT.parent
    if (real / "third_party").is_dir():
        assert tp.drift(real) == []
    # A refresh replaces the snapshot with the fork and rewrites the metadata.
    stand = StandIns(tmp_path / "fake")
    stand.add(
        "mise",
        'out="${@: -1}"; mkdir -p "$out/src"; echo new > "$out/src/new.c"; echo x > "$out/METADATA.toml"',
    )
    stand.add("git", f"echo {'c' * 40}\trefs/heads/x")
    stand.add("gh", "echo '[3, 5]'")
    monkeypatch.setenv("PATH", stand.env["PATH"])
    monkeypatch.setenv("FAKE_DIR", stand.env["FAKE_DIR"])
    assert tp.main(["--root", str(root), "--today", "2026-12-10", "pgvector"]) == 0
    folder = root / "third_party" / "pgvector"
    assert (folder / "src" / "new.c").read_text() == "new\n"
    assert not (folder / "old.c").exists()
    meta = (folder / "METADATA.toml").read_text()
    assert "ahead_by = 3" in meta and "behind_by = 5" in meta
    assert f'fork_commit = "{"c" * 40}"' in meta
    assert 'license = "PostgreSQL"  # SPDX' in meta
    assert (root / "third_party" / "loki" / "old.c").exists()
    assert "third-party-pgvector" in (stand.dir / "mise.calls").read_text()


def test_third_party_snapshots_are_refreshed_from_upstream_detects_violation(
    tmp_path, capsys
):
    # A fork renamed in one place only.
    (fault,) = tp.drift(
        repository(tmp_path / "a", SKY.replace("anima-pgvector", "pgvector"))
    )
    assert "pgvector" in fault and "anima-pgvector" in fault
    # A folder with no workflow.
    root = repository(tmp_path / "b", names=("pgvector", "loki", "extra"))
    assert tp.drift(root) == ["third_party/extra has no workflow in copy.bara.sky"]
    # A metadata without a field.
    with pytest.raises(ValueError, match="behind_by"):
        tp.rewrite_metadata(META.replace("behind_by", "other"), "a", "b", 0, 0, "d")
    # A fix writes the fork of copy.bara.sky into the metadata, and the drift is gone.
    renamed = repository(tmp_path / "c", SKY.replace("anima-pgvector", "pgvector"))
    assert tp.fix(renamed) == ["pgvector"] and tp.drift(renamed) == []
    # A name with no workflow.
    assert tp.main(["--root", str(root), "nothing"]) == 1
    assert "no workflow for nothing" in capsys.readouterr().err
    # The rewrite keeps comments and other fields.
    text = tp.rewrite_metadata(META, "a" * 40, "b" * 40, 2, 0, "2026-12-10")
    assert f'upstream_commit = "{"a" * 40}"  # based on' in text
    assert "ahead_by = 2  # ours" in text and 'imported = "2026-12-10"' in text
