"""`python -m fprime_fpp <subcommand> [arguments]` runs `fpp <subcommand>
[arguments]`, the executable installed with this package."""
import subprocess
import sys
import sysconfig
from pathlib import Path


def main():
    """Run the `fpp` executable of this installation with the arguments of
    this process, and exit with its status."""
    fpp = Path(sysconfig.get_path("scripts")) / "fpp"
    if not fpp.exists():
        print(f"[ERROR] {fpp} does not exist: reinstall fprime-fpp", file=sys.stderr)
        sys.exit(1)
    sys.exit(subprocess.run([str(fpp), *sys.argv[1:]], check=False).returncode)


if __name__ == "__main__":
    main()
