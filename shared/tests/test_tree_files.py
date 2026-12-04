"""The files a check reads: tracked or not ignored, never `shared/`, `third_party/`, a
submodule or a tracked file deleted from the working tree."""

import subprocess
from pathlib import PurePosixPath

import pytest
import tree_files


def git(directory, *args):
    subprocess.run(
        ["git", "-C", str(directory), "-c", "user.name=t", "-c", "user.email=t@e.test",
         "-c", "commit.gpgsign=false", "-c", "protocol.file.allow=always", *args],
        check=True, capture_output=True,
    )


@pytest.fixture
def repo(tmp_path):
    path = tmp_path / "repo"
    path.mkdir()
    git(path, "init", "-q", "-b", "main")
    return path


def write(repo, name, text="x"):
    (repo / name).parent.mkdir(parents=True, exist_ok=True)
    (repo / name).write_text(text)


def names(repo):
    return [str(p) for p in tree_files.repository_files(repo)]


def test_tracked_and_untracked_files_are_listed_and_ignored_ones_are_not(repo):
    write(repo, ".gitignore", "ignored.txt\n.cache/\n")
    write(repo, "tracked.txt")
    write(repo, "new.txt")
    write(repo, "ignored.txt")
    write(repo, ".cache/x")
    git(repo, "add", ".gitignore", "tracked.txt")
    assert names(repo) == [".gitignore", "new.txt", "tracked.txt"]


def test_the_pointer_and_the_vendored_tree_are_left_out_at_any_depth(repo):
    for name in ("a.txt", "shared/s.txt", "third_party/t.txt", "x/shared/s.txt", "x/third_party/t.txt"):
        write(repo, name)
    assert names(repo) == ["a.txt"]


def test_a_tracked_file_deleted_from_the_working_tree_is_left_out(repo):
    write(repo, "gone.txt")
    write(repo, "kept.txt")
    git(repo, "add", ".")
    git(repo, "commit", "-qm", "first")
    (repo / "gone.txt").unlink()
    assert names(repo) == ["kept.txt"]


def test_a_submodule_is_not_entered(tmp_path, repo):
    other = tmp_path / "other"
    other.mkdir()
    git(other, "init", "-q", "-b", "main")
    write(other, "inner.txt")
    git(other, "add", ".")
    git(other, "commit", "-qm", "first")
    git(repo, "submodule", "add", "-q", str(other), "sub")
    write(repo, "own.txt")
    found = names(repo)
    assert "own.txt" in found
    assert not [n for n in found if n.startswith("sub/")]
    assert "sub" not in found, "a submodule is a directory, not a file"


def test_the_paths_are_relative_and_sorted(repo):
    for name in ("b.txt", "a/z.txt", "a/b.txt"):
        write(repo, name)
    found = tree_files.repository_files(repo)
    assert found == sorted(found)
    assert all(isinstance(p, PurePosixPath) and not p.is_absolute() for p in found)


def test_a_folder_that_is_not_a_repository_is_an_error(tmp_path):
    with pytest.raises(RuntimeError, match="git cannot list the files"):
        tree_files.repository_files(tmp_path / "nowhere")
