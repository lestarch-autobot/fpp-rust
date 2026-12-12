"""Remove directories with all they hold: the only place of the repository
where a Python script deletes recursively (scripts/check-recursive-deletes.py
fails CI on any other). The rules are those of scripts/remove-tree.sh.

A path is removed only when, with its symbolic links resolved, it lies
strictly below the directory of temporary files, below `target/` of this
repository, or below `below`: the directory that the caller works in by its
purpose (the supplemental tests for the script that regenerates their
`expected/`). Whatever `below` is, a path is refused (`Refused`, nothing
removed) when it is empty, has a `..`, is `/` or the home directory, is or
holds the current directory or this repository, or holds a `.git`.
"""

import os
import shutil
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


class Refused(Exception):
    """A path that may not be removed."""


def holds(directory, path):
    """Whether `directory` is `path` or holds it."""
    return directory == path or directory in path.parents


def checked(path, below=None):
    """`path` resolved, if it may be removed; else raise Refused."""
    text = os.fspath(path)
    if not text:
        raise Refused("refusing to remove '': the path is empty")

    def refuse(reason):
        raise Refused(f"refusing to remove '{text}': {reason}")

    if ".." in Path(text).parts:
        refuse("the path has a '..'")
    path = Path(text)
    # A link is removed, not followed
    full = path.parent.resolve() / path.name if path.is_symlink() else path.resolve()
    if full == Path(full.anchor):
        refuse("it is the root directory")
    if full == Path.home().resolve():
        refuse("it is the home directory")
    if holds(full, Path.cwd().resolve()):
        refuse("it is or holds the current directory")
    if holds(full, ROOT):
        refuse("it is or holds this repository")
    if (full / ".git").exists():
        refuse("it holds a .git")
    roots = [ROOT / "target"]
    temporary = Path(tempfile.gettempdir()).resolve()
    if not holds(temporary, ROOT):
        roots.append(temporary)
    if below is not None:
        roots.append(Path(below).resolve())
    if not any(root in full.parents for root in roots):
        refuse("it is not below a directory of temporary files or target/")
    return full


def remove_tree(path, below=None, ignore_errors=False):
    """Remove the directory `path` with all it holds, under the rules of
    this module. A path that does not exist is an error unless
    `ignore_errors`, as for shutil.rmtree."""
    full = checked(path, below)
    if full.is_symlink() or full.is_file():
        full.unlink()
    else:
        shutil.rmtree(full, ignore_errors=ignore_errors)  # the one recursive delete
