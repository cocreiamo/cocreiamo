"""The comments of the repository (skills/writing-comments/SKILL.md).

The logic is in mise-tasks/comments/comments_check.py, a function of its inputs;
the companion test feeds it deliberately wrong comments.
"""

import subprocess
import sys

import comments_check as cc
from sysml_model import ROOT

ENTRY = ROOT / "mise-tasks" / "comments" / "comments_check.py"
HASH = ("hash",)
SLASH = ("slash",)


def whats(name, text, syntaxes):
    return [what for _, what, _ in cc.comment_faults(name, text, syntaxes)]


def test_comments_hold_no_dead_code_or_unowned_todo():
    result = subprocess.run(
        ["mise", "run", "comments:check"],
        cwd=ROOT,
        check=False,
        capture_output=True,
        text=True,
    )
    assert result.returncode == 0, result.stdout + result.stderr


def test_comments_hold_no_dead_code_or_unowned_todo_detects_violation(tmp_path):
    # The comments below are built from parts, so that this file itself passes
    # the check it tests.
    marker = "TO" + "DO"
    good = {
        "a.py": "# Why: the order matters, the token expires first.\nx = 1\n",
        "b.py": f"x = 1  # {marker}(#12) drop it when the gap is closed\n",
        "c.py": 's = "# not a comment"\n',
        "d.sh": '#!/usr/bin/env bash\n#MISE description="x"\n# shellcheck disable=SC2086\n',
        "e.sysml": "/* The model. */\n// A pointer to requirements/requirements-model.md.\n",
        "f.yml": "# Note: this is read by the runner.\na: 1\n",
    }
    for name, text in good.items():
        assert whats(name, text, cc.SYNTAX["." + name.split(".")[1]]) == [], name

    bad = {
        "a.py": (f"# {marker}: tidy this\n", "no task or issue id"),
        "b.py": (f"x = 1  # FIX{'ME'} later\n", "no task or issue id"),
        "c.py": ("# result = compute(value)\n", "commented-out code"),
        "d.py": ("# import os\n", "commented-out code"),
        "e.py": ("# def run(a):\n", "commented-out code"),
        "f.sh": ("# rm -rf out && mkdir out\n", "commented-out code"),
        "g.sh": ("# for f in *; do\n", "commented-out code"),
        "h.sysml": ("// attribute maxX = 5;\n", "commented-out code"),
        "i.yml": (f"# {marker} the key\n", "no task or issue id"),
        "j.toml": (f"# HA{'CK'} to be removed\n", "no task or issue id"),
    }
    for name, (text, expected) in bad.items():
        found = whats(name, text, cc.SYNTAX["." + name.split(".")[1]])
        assert found and expected in found[0], (name, found)

    # Through the entry point, on a tree: the fault names the file and line and
    # says what to do.
    subprocess.run(["git", "init", "-q", str(tmp_path)], check=True)
    (tmp_path / "x.py").write_text("ok = 1\n# value = other(1)\n")
    (tmp_path / "skipped").mkdir()
    (tmp_path / "skipped" / "notes.md").write_text(f"# {marker} markdown is not read\n")
    # What git ignores, and the pointer and vendored directories, are not read.
    (tmp_path / ".gitignore").write_text("dist/\n")
    for directory in ("dist", "shared", "third_party/lib"):
        (tmp_path / directory).mkdir(parents=True)
        (tmp_path / directory / "built.py").write_text("# value = other(2)\n")
    result = subprocess.run(
        [sys.executable, "-I", str(ENTRY), "--root", str(tmp_path)],
        check=False,
        capture_output=True,
        text=True,
    )
    assert result.returncode == 1
    assert "x.py:2: commented-out code" in result.stdout
    assert "delete it" in result.stdout
    assert "notes.md" not in result.stdout
    assert "built.py" not in result.stdout
    assert "1 faults" in result.stderr
