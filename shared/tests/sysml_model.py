"""Reading the model (requirements/, one file per requirement) through the JSON export of
the SysML v2 Pilot Implementation, never by parsing the text ourselves.

The reader is `mise-tasks/requirements/sysml_reader.py`, shared with the task
`requirements:trace`; this module gives the tests their root and the names of the tests.
"""

import ast
from pathlib import Path

from sysml_reader import (
    children,
    enumeration_values,
    fitness_functions,
    identifier,
    referenced,
    relationships,
    requirement_docs,
    sources,
    thresholds,
    verification_methods,
    verifications,
)
from sysml_reader import export_model as _export_model

ROOT = Path(__file__).resolve().parents[1]

# A check that verifies a requirement is named test_<requirement name in snake case>.
# Its companion, which shows that the check fails on a deliberately wrong input, has the
# same name with this suffix. A companion verifies nothing in the model.
NEGATIVE_SUFFIX = "_detects_violation"

__all__ = [
    "NEGATIVE_SUFFIX",
    "ROOT",
    "children",
    "defined_function_names",
    "enumeration_values",
    "export_model",
    "fitness_functions",
    "identifier",
    "names_of_all_tests",
    "referenced",
    "relationships",
    "requirement_docs",
    "sources",
    "thresholds",
    "verification_methods",
    "verifications",
]


def export_model(source="requirements", build=True, exported=None):
    """Elements of the model of this repository (or of a SysML file), by id. `build=False`
    reads the export a caller has just built; `exported` is the path of one already built."""
    return _export_model(source, root=ROOT, build=build, exported=exported)


def defined_function_names(directory):
    """Names of every function defined in the test_*.py files of a directory."""
    names = set()
    for path in directory.rglob("test_*.py"):
        tree = ast.parse(path.read_text())
        names |= {n.name for n in ast.walk(tree) if isinstance(n, ast.FunctionDef)}
    return names


def names_of_all_tests():
    """Names of every test of the repository, companions included."""
    return {n for n in defined_function_names(ROOT / "tests") if n.startswith("test_")}
