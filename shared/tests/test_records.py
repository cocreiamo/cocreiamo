"""The decision-record template. R14.

The record tool takes a custom template from a path (`[templates].custom` of its
configuration, joined to the directory of the configuration file) and has no
way to inherit a configuration; so the template is shared and each repository's
own configuration names it.
"""

import json
import os
import subprocess

from sysml_model import ROOT

TEMPLATE = ROOT / "references" / "templates" / "adr-madr.md"


def numbered_records(template, directory):
    """The records the tool lists after creating one from `template`, in a
    repository of its own under `directory`."""
    (directory / "docs" / "adr").mkdir(parents=True)
    config = directory / "adrs.toml"
    config.write_text(
        'adr_dir = "docs/adr"\n'
        'mode = "nextgen"\n'
        "no_edit = true\n"
        "[templates]\n"
        'format = "madr"\n'
        'variant = "full"\n'
        f'custom = "{template}"\n'
    )
    # The configuration is named explicitly: a user-level one never counts.
    env = {**os.environ, "ADRS_CONFIG": str(config)}
    for command in (["new", "A title"], ["export", "json"]):
        result = subprocess.run(
            ["adrs", *command],
            cwd=directory,
            env=env,
            check=True,
            capture_output=True,
            text=True,
        )
    return json.loads(result.stdout)["adrs"]


def test_R14_record_template_gives_listed_records(tmp_path):
    records = numbered_records(TEMPLATE, tmp_path)
    assert [(r["number"], r["title"]) for r in records] == [(1, "A title")]


def test_R14_record_template_gives_listed_records_detects_violation(tmp_path):
    """Plain MADR front matter has no `number`: the tool lists no record and
    shows no error."""
    plain = tmp_path / "plain.md"
    plain.write_text(
        "---\nstatus: {{ status | lower }}\ndate: {{ date }}\n---\n\n# {{ title }}\n"
    )
    assert numbered_records(plain, tmp_path / "repository") == []
