"""The release copy: the only gate between a candidate image and a public package.

`copy` runs with a recording stand-in for `skopeo` first on the path, so a regressed
refusal shows as "the registry was written" and nothing real starts. The stand-in
models one registry tag: the manifest it holds, the error it answers with, and the
manifest a copy would leave there.
"""

import hashlib
import os
import subprocess
from pathlib import Path

import pytest

COPY = Path(__file__).resolve().parents[1] / "copy"
ROUTES = COPY.with_name("routes")

STAND_IN = """#!/bin/sh
printf '%s\\n' "$*" >> "$FAKE_DIR/calls"
case "$1" in
  inspect)
    if [ -f "$FAKE_DIR/inspect_error" ]; then cat "$FAKE_DIR/inspect_error" >&2; exit 1; fi
    cat "$FAKE_DIR/held"
    ;;
  copy)
    if [ -f "$FAKE_DIR/after_copy" ]; then cp "$FAKE_DIR/after_copy" "$FAKE_DIR/held"; fi
    ;;
esac
"""

MANIFEST = b'{"schemaVersion":2,"layers":[]}'
OTHER = b'{"schemaVersion":2,"layers":["x"]}'
DIGEST = "sha256:" + hashlib.sha256(MANIFEST).hexdigest()
SOURCE = f"ghcr.io/cocreiamo/anima-candidates/server@{DIGEST}"
TARGET = "ghcr.io/cocreiamo/anima:1.2.3"
UNKNOWN = b"Error: reading manifest 1.2.3: manifest unknown\n"


class Registry:
    def __init__(self, tmp_path):
        self.dir = tmp_path
        (tmp_path / "bin").mkdir()
        stand_in = tmp_path / "bin" / "skopeo"
        stand_in.write_text(STAND_IN)
        stand_in.chmod(0o755)
        self.env = {
            **os.environ,
            "FAKE_DIR": str(tmp_path),
            "PATH": f"{tmp_path / 'bin'}:{os.environ['PATH']}",
        }

    def tag_holds(self, manifest):
        (self.dir / "held").write_bytes(manifest)

    def tag_unreadable(self, message):
        (self.dir / "inspect_error").write_bytes(message)

    def copy_leaves(self, manifest):
        (self.dir / "after_copy").write_bytes(manifest)

    def calls(self):
        path = self.dir / "calls"
        return path.read_text().splitlines() if path.exists() else []

    def copies(self):
        return [call for call in self.calls() if call.startswith("copy")]

    def run(self, source=SOURCE, target=TARGET):
        return subprocess.run(
            [str(COPY), source, target],
            capture_output=True,
            text=True,
            check=False,
            env=self.env,
        )


@pytest.fixture
def registry(tmp_path):
    return Registry(tmp_path)


def test_a_copy_that_reads_back_the_asked_digest_is_published(registry, tmp_path):
    registry.tag_unreadable(UNKNOWN)
    registry.copy_leaves(MANIFEST)
    # The first read finds nothing; the read back finds the manifest: the error file goes
    # when the copy is made.
    stand_in = tmp_path / "bin" / "skopeo"
    stand_in.write_text(
        STAND_IN.replace(
            'if [ -f "$FAKE_DIR/after_copy" ]; then',
            'rm -f "$FAKE_DIR/inspect_error"; if [ -f "$FAKE_DIR/after_copy" ]; then',
        )
    )
    result = registry.run()
    assert result.returncode == 0, result.stderr
    assert f"published: the tag holds {DIGEST}" in result.stdout
    assert registry.copies() == [
        f"copy --all --preserve-digests docker://{SOURCE} docker://{TARGET}"
    ]


def test_a_copy_that_leaves_another_image_fails_the_read_back(registry, tmp_path):
    registry.tag_unreadable(UNKNOWN)
    registry.copy_leaves(OTHER)
    stand_in = tmp_path / "bin" / "skopeo"
    stand_in.write_text(
        STAND_IN.replace(
            'if [ -f "$FAKE_DIR/after_copy" ]; then',
            'rm -f "$FAKE_DIR/inspect_error"; if [ -f "$FAKE_DIR/after_copy" ]; then',
        )
    )
    result = registry.run()
    assert result.returncode == 1
    assert "the tag does not hold the image that was asked for" in result.stderr


def test_a_tag_that_holds_the_same_image_is_left_alone(registry):
    registry.tag_holds(MANIFEST)
    result = registry.run()
    assert result.returncode == 0
    assert "nothing to do" in result.stdout
    assert registry.copies() == []


def test_a_tag_is_never_moved_to_another_image(registry):
    registry.tag_holds(OTHER)
    result = registry.run()
    assert result.returncode == 1
    assert "the tag exists and holds another image" in result.stderr
    assert registry.copies() == []


@pytest.mark.parametrize(
    "message",
    [
        b"Error: denied: requested access to the resource is denied\n",
        b"Error: unauthorized: authentication required\n",
        b"Error: dial tcp: i/o timeout\n",
    ],
)
def test_a_tag_that_cannot_be_read_is_not_taken_for_a_missing_one(registry, message):
    registry.tag_unreadable(message)
    result = registry.run()
    assert result.returncode == 1
    assert "cannot tell what the tag holds" in result.stderr
    assert registry.copies() == []


@pytest.mark.parametrize(
    "source",
    [
        "ghcr.io/cocreiamo/anima-candidates/server:latest",
        f"ghcr.io/other/anima-candidates/server@{DIGEST}",
        f"docker.io/cocreiamo/anima-candidates/server@{DIGEST}",
        "ghcr.io/cocreiamo/anima-candidates/server@sha256:abc",
        f"ghcr.io/cocreiamo/anima-candidates/server@{DIGEST.upper()}",
    ],
)
def test_a_source_that_is_not_an_organization_image_by_digest_is_refused(
    registry, source
):
    result = registry.run(source=source)
    assert result.returncode == 2
    assert (
        "the source is not an image of the organization named by digest"
        in result.stderr
    )
    assert registry.calls() == []


@pytest.mark.parametrize(
    "target",
    [
        f"ghcr.io/cocreiamo/anima@{DIGEST}",
        "ghcr.io/cocreiamo/anima",
        "ghcr.io/other/anima:1.2.3",
        "ghcr.io/cocreiamo/anima:-bad",
        "ghcr.io/cocreiamo/anima:" + "a" * 129,
    ],
)
def test_a_target_that_is_not_an_organization_image_with_a_tag_is_refused(
    registry, target
):
    result = registry.run(target=target)
    assert result.returncode == 2
    assert "the target is not an image of the organization with a tag" in result.stderr
    assert registry.calls() == []


def declared_routes():
    lines = [line.split() for line in ROUTES.read_text().splitlines()]
    return [line for line in lines if line and not line[0].startswith("#")]


def test_every_declared_route_is_allowed(registry):
    registry.tag_holds(MANIFEST)
    assert declared_routes()
    for source_namespace, package in declared_routes():
        source = f"ghcr.io/cocreiamo/{source_namespace}/server@{DIGEST}"
        result = registry.run(
            source=source, target=f"ghcr.io/cocreiamo/{package}:1.0.0"
        )
        assert result.returncode == 0, (source_namespace, package, result.stderr)


@pytest.mark.parametrize(
    "source, target",
    [
        # A pair that is not declared, in either direction.
        (
            f"ghcr.io/cocreiamo/anima/server@{DIGEST}",
            "ghcr.io/cocreiamo/anima-candidates:1",
        ),
        (SOURCE, "ghcr.io/cocreiamo/other:1.2.3"),
        # The source must be inside the namespace, not merely start with its name.
        (f"ghcr.io/cocreiamo/anima-candidates-x/server@{DIGEST}", TARGET),
        (f"ghcr.io/cocreiamo/anima-candidates@{DIGEST}", TARGET),
        # The package must match exactly, not by prefix.
        (SOURCE, "ghcr.io/cocreiamo/anima/extra:1.2.3"),
    ],
)
def test_a_pair_that_is_not_declared_is_refused(registry, source, target):
    result = registry.run(source=source, target=target)
    assert result.returncode == 2
    assert "may not be released under this package" in result.stderr
    assert registry.calls() == []
