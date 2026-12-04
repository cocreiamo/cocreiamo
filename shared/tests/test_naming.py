"""The names of the repository and the register of their classes. R28 to R30.

The logic is in mise-tasks/naming/naming_check.py, a function of its inputs; each
companion test feeds it a deliberately wrong input.
"""

import re
import subprocess
import sys

import naming_check as nc
from sysml_model import ROOT

REGISTER = ROOT / "standards" / "naming.toml"
ENTRY = ROOT / "mise-tasks" / "naming" / "naming_check.py"

GOOD = {
    "check": "static",
    "counter_example": "Bad_Name",
    "discover": "glob:things/*",
    "example": "good-name",
    "grammar": "<word>[-<word>...]",
    "max_length": 20,
    "owner": "platform",
    "pattern": "^[a-z]+(-[a-z]+)*$",
    "scope": "organization",
}


def own(**changes):
    return {**GOOD, "scope": "repository", "owner": "anima", **changes}


# ---- R28: the register is well formed -------------------------------------------------


def test_R28_naming_register_well_formed():
    classes, pending = nc.read_register(REGISTER)
    assert classes, "the register declares no class"
    assert not nc.register_faults(classes, pending, "organization")
    names = re.compile(classes["image-name"]["pattern"])
    for good in (
        "cocreiamo/anima",
        "cocreiamo/anima-build/engine",
        "cocreiamo/anima-mirror/alpine",
    ):
        assert names.match(good), good
    assert not names.match("cocreiamo/anima/engine")
    tags = re.compile(classes["image-tag"]["pattern"])
    assert tags.match("key-0123456789abcdef") and tags.match("0.0.1")
    assert not tags.match("0123456789ab") and not tags.match("key-0123")


def test_R28_naming_register_well_formed_detects_violation():
    ok = {"a-class": GOOD, "b-class": GOOD}
    assert nc.register_faults(ok, [], "organization") == []
    legacy = {"legacy_pattern": "^x$", "legacy_end": "until revoked"}
    assert nc.register_faults({"a-class": {**GOOD, **legacy}}, [], "organization")
    assert (
        nc.register_faults(
            {"a-class": {**GOOD, **legacy, "legacy_max": 2}}, [], "organization"
        )
        == []
    )
    assert nc.register_faults(
        {"a-class": {**GOOD, "accepted_names": ["NAME"]}}, [], "organization"
    )
    only_legacy = {"a-class": {"legacy_max": 3}}
    assert not nc.register_faults(
        only_legacy, [], "repository", organization=("a-class",)
    )
    assert nc.register_faults(
        {"a-class": {"pattern": "^.*$"}}, [], "repository", organization=("a-class",)
    )
    assert nc.register_faults({"b-class": GOOD, "a-class": GOOD}, [], "organization")
    assert nc.register_faults(
        {"a-class": {**GOOD, "pattern": "^x$"}}, [], "organization"
    )
    assert nc.register_faults(
        {"a-class": {**GOOD, "counter_example": "ab"}}, [], "organization"
    )
    assert nc.register_faults(
        {"a-class": {**GOOD, "pattern": "[a-z]+"}}, [], "organization"
    )
    assert nc.register_faults(
        {"a-class": {**GOOD, "pattern": "^("}}, [], "organization"
    )
    assert nc.register_faults(
        {"a-class": {**GOOD, "owner": "someone"}}, [], "organization"
    )
    assert nc.register_faults(
        {"a-class": {**GOOD, "max_length": 3}}, [], "organization"
    )
    assert nc.register_faults(
        {"a-class": {**GOOD, "discover": "nowhere"}}, [], "organization"
    )
    assert nc.register_faults(
        {"a-class": {**GOOD, "check": "live"}}, [], "organization"
    )
    assert nc.register_faults(
        {"a-class": {**GOOD, "legacy_end": "soon"}}, [], "organization"
    )
    assert nc.register_faults({"A_Class": GOOD}, [], "organization")
    assert nc.register_faults({"a-class": {**GOOD, "extra": 1}}, [], "organization")
    without = {k: v for k, v in GOOD.items() if k != "grammar"}
    assert nc.register_faults({"a-class": without}, [], "organization")
    assert nc.register_faults({"a-class": GOOD}, [{"class": "a-class"}], "organization")


# ---- R29: every name belongs to its class ----------------------------------------------


def test_R29_every_name_belongs_to_its_class():
    faults, _, counts, _ = nc.check_repository(ROOT, REGISTER)
    assert not faults, faults
    assert any(c["members"] for c in counts.values()), "no name was found"


def test_R29_every_name_belongs_to_its_class_detects_violation(tmp_path):
    classes = {"thing": GOOD, "other": {**GOOD, "discover": "glob:others/*"}}
    found = {
        "thing": [("good-name", "things/good-name"), ("Bad_Name", "things/Bad_Name")]
    }
    counts, faults = nc.check_names(classes, found)
    assert counts["thing"]["members"] == 2
    assert len(faults) == 1 and "Bad_Name" in faults[0] and "rename it" in faults[0]
    long = {"thing": [("a" * 21, "things/long")]}
    assert nc.check_names(classes, long)[1]
    # Two classes that share their members: a name that fits neither is in no class.
    shared = {
        "one": GOOD,
        "two": {**GOOD, "pattern": "^[0-9]+$", "example": "12", "counter_example": "x"},
    }
    members = {"one": [("12", "w"), ("Zed", "w")]}
    assert len(nc.check_names(shared, members)[1]) == 1
    assert "declare its class" in nc.check_names(shared, members)[1][0]
    # A legacy form is counted, not refused.
    legacy = {
        "thing": {
            **GOOD,
            "legacy_pattern": "^OLD[0-9]+$",
            "legacy_end": "until revoked",
        }
    }
    counts, faults = nc.check_names(legacy, {"thing": [("OLD12", "w")]})
    assert faults == [] and counts["thing"]["legacy"] == 1
    # The legacy count is a ratchet: over the maximum, or under it in files, fails.
    limited = {"thing": {**legacy["thing"], "legacy_max": 1}}
    assert nc.ratchet_faults(limited, counts, False) == []
    assert nc.ratchet_faults(
        {"thing": {**limited["thing"], "legacy_max": 0}}, counts, False
    )
    assert nc.ratchet_faults(
        {"thing": {**limited["thing"], "legacy_max": 2}}, counts, False
    )
    # A name that a tool fixes, listed with its consumer, is accepted.
    fixed = {"thing": {**GOOD, "accepted_names": ["TOKEN_X: a provider"]}}
    assert nc.check_names(fixed, {"thing": [("TOKEN_X", "w")]})[1] == []
    assert nc.check_names(fixed, {"thing": [("TOKEN_Y", "w")]})[1]
    # Through the entry, on a repository with a wrongly named file.
    subprocess.run(["git", "init", "-q", str(tmp_path)], check=True)
    (tmp_path / "skills" / "Wrong_Name").mkdir(parents=True)
    (tmp_path / "skills" / "Wrong_Name" / "SKILL.md").write_text("x\n")
    # What git ignores is not the repository's own: its names are not checked.
    (tmp_path / ".gitignore").write_text("dist/\n")
    (tmp_path / "dist" / "skills" / "Ignored_Name").mkdir(parents=True)
    (tmp_path / "dist" / "skills" / "Ignored_Name" / "SKILL.md").write_text("x\n")
    result = subprocess.run(
        [sys.executable, "-I", str(ENTRY), "--root", str(tmp_path)],
        check=False,
        capture_output=True,
        text=True,
    )
    assert result.returncode != 0
    assert "skills/Wrong_Name" in result.stdout
    assert "rename it" in result.stdout
    assert "Ignored_Name" not in result.stdout


# ---- R30: a repository's register merges with the organization's ------------------------


def test_R30_repository_registers_merge_with_the_organizations():
    classes, _ = nc.read_register(REGISTER)
    merged, faults = nc.merge_registers(classes, {"mine": own()})
    assert faults == [] and "mine" in merged and list(merged) == sorted(merged)
    legacy = {"skill": {"legacy_pattern": "^OLD$", "legacy_end": "until revoked"}}
    merged, faults = nc.merge_registers(classes, legacy)
    assert faults == [] and merged["skill"]["legacy_pattern"] == "^OLD$"
    assert merged["skill"]["pattern"] == classes["skill"]["pattern"]
    counts = {"test": {"legacy_max": 310}}
    merged, faults = nc.merge_registers(classes, counts)
    assert faults == [] and merged["test"]["legacy_max"] == 310
    assert merged["test"]["legacy_pattern"] == classes["test"]["legacy_pattern"]


def test_R30_repository_registers_merge_with_the_organizations_detects_violation(
    tmp_path,
):
    classes = {"thing": GOOD}
    loosened = {"thing": {"pattern": "^.*$"}}
    assert nc.merge_registers(classes, loosened)[1]
    assert nc.merge_registers(classes, {"thing": {"legacy_pattern": "^x$"}})[1] == []
    # A repository's own class with no member is not a class.
    register = tmp_path / "organization.toml"
    register.write_text(
        '[thing]\ndiscover = "glob:things/*"\ngrammar = "g"\npattern = "^[a-z]+$"\n'
        'example = "ab"\ncounter_example = "A"\nmax_length = 9\nowner = "platform"\n'
        'scope = "organization"\ncheck = "static"\n'
    )
    repository = tmp_path / "repository"
    repository.mkdir()
    subprocess.run(["git", "init", "-q", str(repository)], check=True)
    (repository / "naming.toml").write_text(
        '[mine]\ndiscover = "glob:mine/*"\ngrammar = "g"\npattern = "^[a-z]+$"\n'
        'example = "ab"\ncounter_example = "A"\nmax_length = 9\nowner = "anima"\n'
        'scope = "repository"\ncheck = "static"\n'
    )
    faults, _, _, _ = nc.check_repository(repository, register)
    assert faults and "no member" in faults[0]
    (repository / "mine").mkdir()
    (repository / "mine" / "ab").write_text("x\n")
    faults, _, _, _ = nc.check_repository(repository, register)
    assert faults == []
