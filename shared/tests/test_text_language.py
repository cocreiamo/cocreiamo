"""No tracked text reads as Italian outside quotations of the founder's words
(noTrackedTextReadsAsItalianOutsideQuotations). The quotations and the pages of another
language are the ones the spell check declares in _typos.toml, read from there."""

import fnmatch
import re
import subprocess
import tomllib

from sysml_model import ROOT

REPOSITORY = ROOT.parent
# Italian words that are no English word, frequent in running text.
ITALIAN = {
    "della",
    "delle",
    "degli",
    "dello",
    "nella",
    "nelle",
    "nello",
    "questo",
    "questa",
    "questi",
    "anche",
    "sono",
    "perché",
    "però",
    "più",
    "cioè",
    "allora",
    "quindi",
    "essere",
    "tutto",
    "tutti",
    "ancora",
    "molto",
    "già",
    "quando",
    "senza",
    "sempre",
    "ogni",
    "dobbiamo",
    "abbiamo",
    "fare",
    "voglio",
    "puoi",
    "deve",
    "devono",
    "loro",
    "nostro",
    "nostra",
}
THRESHOLD = 5
# This file holds the word list and an Italian page for its companion.
SELF = "shared/tests/test_text_language.py"


def declared():
    """The exclusions, and every quotation pattern the spell check declares, its own
    or a file type's: the spell check narrows a pattern to the files whose misspellings
    it may hide, while a quotation of the founder is one in any file."""
    typos = tomllib.loads((REPOSITORY / "_typos.toml").read_text())
    quotations = list(typos["default"]["extend-ignore-re"])
    for kind in typos.get("type", {}).values():
        quotations += kind.get("extend-ignore-re", [])
    return typos["files"]["extend-exclude"], quotations


def exempt(name, excluded):
    return any(
        name.startswith(pattern)
        if pattern.endswith("/")
        else fnmatch.fnmatch(name, pattern)
        for pattern in excluded
    )


def italian_words(text, quotations):
    for pattern in quotations:
        text = re.sub(pattern, "", text)
    return sum(
        1 for word in re.findall(r"[a-zàèéìòù]+", text.lower()) if word in ITALIAN
    )


def text_faults(files, excluded, quotations):
    return [
        f"{name}: {count} Italian words outside quotations; write it in English or quote the founder"
        for name, text in files
        if name != SELF
        and not exempt(name, excluded)
        and (count := italian_words(text, quotations)) >= THRESHOLD
    ]


def tracked_text(excluded):
    """The tracked text files that no declared exclusion covers, each read once."""
    names = (
        subprocess.run(
            ["git", "ls-files", "-z"], cwd=REPOSITORY, capture_output=True, check=True
        )
        .stdout.decode()
        .split("\0")
    )
    for name in filter(None, names):
        if name == SELF or exempt(name, excluded):
            continue
        path = REPOSITORY / name
        if path.is_file() and not path.is_symlink():
            try:
                yield name, path.read_text()
            except UnicodeDecodeError:
                continue


def test_no_tracked_text_reads_as_italian_outside_quotations():
    excluded, quotations = declared()
    assert text_faults(tracked_text(excluded), excluded, quotations) == []


def test_no_tracked_text_reads_as_italian_outside_quotations_detects_violation():
    excluded, quotations = declared()
    page = "Questo è tutto quello che abbiamo, perché sono anche già pronti."
    assert text_faults([("docs/a.md", page)], excluded, quotations)
    assert (
        text_faults([("docs/a.md", f"The founder said «{page}»")], excluded, quotations)
        == []
    )
    assert text_faults([("www/src/it/a.md", page)], excluded, quotations) == []
    assert text_faults([("docs/a.md", f"words: {page}")], excluded, quotations) == []
