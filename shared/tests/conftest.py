"""Build and read the model once per test session."""

import subprocess

import pytest
from sysml_model import ROOT, export_model


@pytest.fixture(scope="session")
def model_build():
    """The one Bazel call that validates the model and exports it: the test `model_check` and
    the export `model_export` together, both cached by the content of the model's files. Each
    separate call waits behind every other command on the Bazel server of the checkout."""
    return subprocess.run(
        [
            "bazelisk",
            "test",
            "--noshow_progress",
            "--keep_going",
            "//shared:model_check",
            "//shared:model_export",
        ],
        cwd=ROOT,
        check=False,
        capture_output=True,
        text=True,
    )


@pytest.fixture(scope="session")
def model(model_build):
    """The elements of the requirements/ directory, exported once per session by `model_build`
    (Bazel caches the export by the hash of the model)."""
    return export_model(build=False)
