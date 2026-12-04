"""The FPP model of the F Prime Ref deployment, for the developer-tool smoke tests."""

import shutil
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent

# The directories of F Prime that hold the model of the Ref deployment.
MODEL_DIRS = [
    "CFDP", "Drv", "Fpp", "Fw", "Os", "Svc", "Utils", "cmake", "default",
    "TestDeploymentsProject/Ref",
]


class Failure(Exception):
    """A check of a smoke test failed."""


def check(condition, what, detail=""):
    """Report a passed check, or raise `Failure`."""
    if not condition:
        raise Failure(f"{what}: {detail}")
    print(f"ok   {what}")


def copy_model(fprime, workspace, bin_dir):
    """Copy the model below `workspace` and index it in `workspace/locs.fpp`.

    Unit-test models (`test` directories) are left out, as in a deployment
    build. Returns the `.fpp` files, relative to `workspace` and sorted. The
    F Prime checkout is not modified.
    """
    for directory in MODEL_DIRS:
        shutil.copytree(
            fprime / directory,
            workspace / directory,
            ignore=lambda _, names: [name for name in names if name == "test"],
        )
    files = sorted(str(path.relative_to(workspace)) for path in workspace.rglob("*.fpp"))
    if not files:
        sys.exit(f"error: no .fpp files in the model directories of {fprime}")
    locs = subprocess.run(
        [str(bin_dir / "fpp-locate-defs"), *files],
        cwd=workspace, capture_output=True, text=True, check=True,
    ).stdout
    (workspace / "locs.fpp").write_text(locs)
    return files
