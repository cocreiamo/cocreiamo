"""Export the model once per test session."""

import pytest
from sysml_model import export_model


@pytest.fixture(scope="session")
def model():
    """The elements of the requirements/ directory, exported once per session. The export
    itself is also cached on disk by the hash of the model (mise-tasks/model/
    export)."""
    return export_model()
