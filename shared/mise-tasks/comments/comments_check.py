"""Check the comments of a repository for what is never a comment: code that was
commented out, and a to-do that names no task or issue (skills/writing-comments/SKILL.md).

Reads the comments of the files whose type is in SYNTAX and nothing else. A
comment that starts a line is read in every type; in Python the comments are those
the tokenizer finds, so a string that holds a hash is not one. Standard library
only.

Usage: comments_check.py [--root DIR]
"""

import argparse
import ast
import io
import os
import re
import sys
import tokenize
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import tree_files

# The comment syntaxes of each file type the repository holds. A file of a type
# that is not here is not read.
SYNTAX = {
    ".bash": ("hash",),
    ".cs": ("slash",),
    ".container": ("hash",),
    ".image": ("hash",),
    ".java": ("slash",),
    ".js": ("slash",),
    ".mjs": ("slash",),
    ".pod": ("hash",),
    ".py": ("hash",),
    ".sh": ("hash",),
    ".sysml": ("slash",),
    ".tf": ("hash", "slash"),
    ".toml": ("hash",),
    ".ts": ("slash",),
    ".yaml": ("hash",),
    ".yml": ("hash",),
}
BY_NAME = {"Containerfile": ("hash",)}
MARKER = re.compile(r"\b(TODO|FIXME|XXX|HACK)\b")
AN_ID = re.compile(r"#\d+|\b[A-Z][A-Z0-9]+-\d+\b")
# What a tool reads from a comment: it is not prose and not code.
DIRECTIVE = re.compile(
    r"^(noqa|type:|pragma|fmt:|shellcheck|nosec|pylint:|mypy:|pyright:|MISE\b|USAGE\b"
    r"|SPDX-|prettier-ignore|taplo|typos|zizmor|-\*-)"
)
STATEMENTS = (
    ast.Assign,
    ast.AugAssign,
    ast.Import,
    ast.ImportFrom,
    ast.FunctionDef,
    ast.ClassDef,
    ast.Return,
    ast.If,
    ast.For,
    ast.While,
    ast.Try,
    ast.With,
    ast.Raise,
    ast.Assert,
    ast.Delete,
)
SHELL_CODE = re.compile(
    r"(\s(&&|\|\|)\s\S)|(^(if|for|while)\b.*;\s*(then|do)$)|(^(fi|done|esac)$)"
    r"|(^export \w+=)|(^\w+=\S+$)|(^\$ \S)|(^exit \d+$)"
)
SLASH_CODE = re.compile(
    r"(^[A-Za-z_][\w.]*\s*(\(|=|\.\w)[^;]*;$)|(^\}$)"
    r"|(^(if|for|while|return|import|class|package|public|private)\b.*[;{]$)"
    r"|(^(attribute|part|requirement|enum|item|satisfy)\s+[\w:<>'.]+.*[;{]$)"
)


def is_python_code(text):
    """Whether a comment is a Python statement: one that parses, and is an
    assignment, an import, a definition, a flow statement or a call. A word, a
    phrase or a label ('Note: x') is not."""
    for source in (text, text + " pass") if text.endswith(":") else (text,):
        try:
            body = ast.parse(source).body
        except (SyntaxError, ValueError):
            continue
        if len(body) == 1 and (
            isinstance(body[0], STATEMENTS)
            or (isinstance(body[0], ast.Expr) and isinstance(body[0].value, ast.Call))
        ):
            return True
    return False


def comments(name, text, syntaxes):
    """[(line number, text of the comment)] of a file; the text without the marker."""
    found = []
    if name.endswith(".py"):
        try:
            for token in tokenize.generate_tokens(io.StringIO(text).readline):
                if token.type == tokenize.COMMENT:
                    found.append((token.start[0], token.string.lstrip("#").strip()))
            return found
        except (tokenize.TokenError, IndentationError, SyntaxError):
            found = []
    inside = False
    for number, line in enumerate(text.splitlines(), 1):
        stripped = line.strip()
        if "hash" in syntaxes and stripped.startswith("#"):
            if not (number == 1 and stripped.startswith("#!")):
                found.append((number, stripped.lstrip("#").strip()))
        elif "slash" in syntaxes:
            if inside or stripped.startswith("/*"):
                body = stripped.removeprefix("/*").removesuffix("*/")
                found.append((number, body.lstrip("*").strip()))
                inside = "*/" not in stripped
            elif stripped.startswith("//"):
                found.append((number, stripped.lstrip("/").strip()))
    return found


def comment_faults(name, text, syntaxes):
    """[(line number, what is wrong, what to do)] of one file."""
    path = Path(name)
    shell = path.suffix in (".sh", ".bash") or (
        not path.suffix and path.name not in BY_NAME
    )
    faults = []
    for number, comment in comments(name, text, syntaxes):
        if not comment or DIRECTIVE.match(comment):
            continue
        if MARKER.search(comment) and not AN_ID.search(comment):
            faults.append(
                (
                    number,
                    f"a to-do with no task or issue id: {comment[:60]!r}",
                    "give it the id of the task or issue that holds it, or delete it",
                )
            )
            continue
        code = (
            (name.endswith(".py") and is_python_code(comment))
            or (shell and SHELL_CODE.search(comment))
            or ("slash" in syntaxes and SLASH_CODE.search(comment))
        )
        if code:
            faults.append(
                (
                    number,
                    f"commented-out code: {comment[:60]!r}",
                    "delete it: the history of the repository holds it",
                )
            )
    return faults


def syntaxes_of(path, text):
    """The comment syntaxes of a file, from its name, or from its first line when it
    is a script with no extension; None when it is not read."""
    if path.name in BY_NAME:
        return BY_NAME[path.name]
    if path.suffix in SYNTAX:
        return SYNTAX[path.suffix]
    if not path.suffix and text.startswith("#!"):
        return ("hash",)
    return None


def check_repository(root):
    """(faults as sentences, number of files read) of a repository."""
    root = Path(root)
    faults, read = [], 0
    for relative_path in tree_files.repository_files(root):
        path = root / relative_path
        try:
            text = path.read_text()
        except (UnicodeDecodeError, OSError):
            continue
        syntaxes = syntaxes_of(path, text)
        if syntaxes is None:
            continue
        read += 1
        relative = path.relative_to(root).as_posix()
        faults += [
            f"{relative}:{number}: {what}; {todo}"
            for number, what, todo in comment_faults(
                relative,
                text,
                syntaxes,
            )
        ]
    return faults, read


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--root", default=os.environ.get("MISE_PROJECT_ROOT", "."))
    args = parser.parse_args(argv)
    faults, read = check_repository(args.root)
    for fault in faults:
        print(f"comments: {fault}")
    if faults:
        print(f"comments: {len(faults)} faults in {read} files", file=sys.stderr)
        return 1
    print(f"comments: ok, {read} files read", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
