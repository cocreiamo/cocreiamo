"""An adopted text keeps its authors and their licence (anAdoptedTextKeepsItsAuthorsLicence):
an annotation of a REUSE.toml of the monorepo is declared adopted by the word "adapted" or
"adopted" in the comment above it, and then names, among its copyright holders, someone other
than the organization; the licence text of every annotation is in the LICENSES folder beside
that REUSE.toml or at the root. Whether a text is adopted, and whether the holders named are
its true authors, is for the review."""

import re
import subprocess
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MONOREPO = ROOT.parent
ORGANIZATION = "Cocreiamo"


def reuse_files():
    names = subprocess.run(
        [
            "git",
            "ls-files",
            "--",
            "REUSE.toml",
            "**/REUSE.toml",
            ":(exclude)third_party/**",
        ],
        cwd=MONOREPO,
        capture_output=True,
        text=True,
        check=True,
    ).stdout.split()
    return {name: (MONOREPO / name).read_text() for name in names}


def licences(folder):
    return {
        p.stem
        for d in (folder / "LICENSES", MONOREPO / "LICENSES")
        if d.is_dir()
        for p in d.glob("*.txt")
    }


def declared_adopted(text):
    """For each annotation in order, whether the comment just above it declares it adopted."""
    blocks = text.split("[[annotations]]")[:-1]
    return [
        bool(re.search(r"(?im)^#.*\b(adapted|adopted)\b[^\n]*\n\s*\Z", b))
        for b in blocks
    ]


def adopted_faults(name, text, known):
    faults = []
    annotations = tomllib.loads(text).get("annotations", [])
    for annotation, adopted in zip(annotations, declared_adopted(text), strict=True):
        holders = annotation.get("SPDX-FileCopyrightText", [])
        holders = [holders] if isinstance(holders, str) else holders
        where = f"{name}: {annotation.get('path')}"
        if adopted and not any(ORGANIZATION not in h for h in holders):
            faults.append(
                f"{where} overrides the licence but names no author outside the organization"
            )
        licence = annotation.get("SPDX-License-Identifier", "")
        for identifier in licence.replace("(", " ").replace(")", " ").split():
            if identifier not in ("AND", "OR", "WITH") and identifier not in known:
                faults.append(f"{where}: no LICENSES/{identifier}.txt")
    return faults


def test_an_adopted_text_keeps_its_authors_licence():
    files = reuse_files()
    assert "REUSE.toml" in files
    faults = [
        f
        for name, text in files.items()
        for f in adopted_faults(name, text, licences((MONOREPO / name).parent))
    ]
    assert faults == []


def test_an_adopted_text_keeps_its_authors_licence_detects_violation():
    known = licences(MONOREPO)
    good = '# Adapted from upstream.\n[[annotations]]\npath = "a"\nprecedence = "override"\nSPDX-FileCopyrightText = ["Upstream Authors", "2026 Cocreiamo"]\nSPDX-License-Identifier = "Apache-2.0"\n'
    assert adopted_faults("REUSE.toml", good, known) == []
    assert adopted_faults("REUSE.toml", good.replace('"Upstream Authors", ', ""), known)
    assert adopted_faults("REUSE.toml", good.replace("Apache-2.0", "EUPL-1.2"), known)
    own = good.replace("# Adapted from upstream.", "# Our pages.").replace(
        '"Upstream Authors", ', ""
    )
    assert adopted_faults("REUSE.toml", own, known) == []
