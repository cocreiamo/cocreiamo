"""Build and read the model once per test session."""

import os
import subprocess
from pathlib import Path

import pytest
from sysml_model import ROOT, export_model


def prebuilt_export():
    """The export Bazel hands a test as data, or None outside Bazel. Under `bazel test` the variable
    TEST_TMPDIR makes a nested `bazelisk` start a second server on a second output base, which
    analyses the whole workspace and runs the model check again from nothing: on a loaded hosted
    runner that alone took longer than the timeout of the test."""
    runfiles = os.environ.get("TEST_SRCDIR")
    if not runfiles:
        return None
    workspace = os.environ.get("TEST_WORKSPACE", "_main")
    path = Path(runfiles) / workspace / "shared" / "model_export.json"
    assert path.is_file(), (
        f"the test must list //shared:model_export in its data: {path}"
    )
    return path


@pytest.fixture(scope="session")
def model_build():
    """The one Bazel call that validates the model and exports it: the test `model_check` and
    the export `model_export` together, both cached by the content of the model's files. Each
    separate call waits behind every other command on the Bazel server of the checkout. Under
    Bazel there is no call: the export comes as data of the test."""
    if prebuilt_export():
        return None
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
    return export_model(build=False, exported=prebuilt_export())
