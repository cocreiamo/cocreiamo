"""What the repository's own files must satisfy. R7 to R13.

Each check runs a tool on the repository; its companion test runs the same
tool on a small input that is deliberately wrong and expects it to fail.
"""

import subprocess

from sysml_model import ROOT


def run(command, cwd=ROOT):
    return subprocess.run(command, cwd=cwd, check=False, capture_output=True, text=True)


def passes(result):
    assert result.returncode == 0, result.stdout + result.stderr


# ---- R7: every file licensed ----------------------------------------------------


def test_R7_every_file_licensed():
    passes(run(["reuse", "lint"]))


def test_R7_every_file_licensed_detects_violation(tmp_path):
    """The smallest honest negative: a directory with one file that carries no
    copyright and licence information."""
    (tmp_path / "unlicensed.txt").write_text("no copyright, no licence\n")
    assert run(["reuse", "--root", str(tmp_path), "lint"]).returncode != 0


# ---- R8, R9: the workflows ------------------------------------------------------

UNPINNED = """name: Bad
on: push
jobs:
  bad:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - run: echo ${{ github.event.pull_request.title }}
"""

MISTYPED = """name: Bad
on: push
jobs:
  bad:
    runs-on: ubuntu-24.04
    steps:
      - run: echo ${{ nothing.here }}
"""


def test_R8_workflows_well_formed():
    passes(run(["actionlint"]))


def test_R8_workflows_well_formed_detects_violation(tmp_path):
    workflows = tmp_path / ".github" / "workflows"
    workflows.mkdir(parents=True)
    (workflows / "bad.yml").write_text(MISTYPED)
    assert run(["actionlint"], cwd=tmp_path).returncode != 0


def test_R9_workflows_secure():
    passes(run(["zizmor", "--offline", ".github/workflows"], cwd=ROOT.parent))


def test_R9_workflows_secure_detects_violation(tmp_path):
    (tmp_path / "bad.yml").write_text(UNPINNED)
    assert run(["zizmor", "--offline", str(tmp_path)]).returncode != 0


# ---- R10, R11, R12: formatting and spelling -------------------------------------


def test_R10_text_files_formatted():
    # One configuration for the whole monorepo: the check runs at its root.
    passes(run(["prettier", "--check", "."], cwd=ROOT.parent))


def test_R10_text_files_formatted_detects_violation(tmp_path):
    (tmp_path / "bad.yml").write_text("a:     1\nb:   [1,2 ,3]\n")
    assert run(["prettier", "--check", "bad.yml"], cwd=tmp_path).returncode != 0


def test_R11_toml_files_formatted():
    passes(run(["taplo", "fmt", "--check"], cwd=ROOT.parent))


def test_R11_toml_files_formatted_detects_violation(tmp_path):
    bad = tmp_path / "bad.toml"
    bad.write_text("a    =   1\n[  b ]\nc=2\n")
    # From its own directory, so that the configuration of this repository,
    # which lists the files it formats, does not exclude it.
    assert run(["taplo", "fmt", "--check", bad.name], cwd=tmp_path).returncode != 0


def test_R12_spelling_checked():
    passes(run(["typos"], cwd=ROOT.parent))


def test_R12_spelling_checked_detects_violation(tmp_path):
    # Built from parts, so that this file itself passes the check it tests.
    misspelt = "rec" + "ieve"
    (tmp_path / "bad.md").write_text(f"We {misspelt} the list.\n")
    assert run(["typos", str(tmp_path / "bad.md")]).returncode != 0
    # A quotation between guillemets is let through in a decision (a file named from a date);
    # the same misspelling outside it, or in another file, is not.
    config = ["--config", str(ROOT.parent / "_typos.toml")]
    quoted = "«Irrevers" + "ibile»"
    (tmp_path / "2026-12-04-good.md").write_text(f"Said: {quoted}.\n")
    assert run(["typos", *config, str(tmp_path / "2026-12-04-good.md")]).returncode == 0
    (tmp_path / "skill.md").write_text(f"Said: {quoted}.\n")
    assert run(["typos", *config, str(tmp_path / "skill.md")]).returncode != 0
    (tmp_path / "bad.md").write_text(f"We {misspelt} it, said {quoted}.\n")
    assert run(["typos", *config, str(tmp_path / "bad.md")]).returncode != 0


# ---- R13: Python and shell code ----------------------------------------------------

SCRIPTS = [
    "mise-tasks/secrets/check",
    "mise-tasks/workflows/check",
]


def test_R13_code_linted():
    passes(run(["ruff", "check", "."]))
    passes(run(["ruff", "format", "--check", "."]))
    passes(run(["shellcheck", *SCRIPTS]))


def test_R13_code_linted_detects_violation(tmp_path):
    unused = tmp_path / "unused.py"
    unused.write_text("import os\n")
    assert run(["ruff", "check", "--no-cache", str(unused)]).returncode != 0
    ugly = tmp_path / "ugly.py"
    ugly.write_text("x   =   [1,2 ,3]\n")
    assert run(["ruff", "format", "--check", "--no-cache", str(ugly)]).returncode != 0
    script = tmp_path / "bad.sh"
    script.write_text('#!/usr/bin/env bash\nif [ $1 = "a" ]; then echo $1; fi\n')
    assert run(["shellcheck", str(script)]).returncode != 0
