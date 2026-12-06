"""`python -m fprime_fpp <subcommand> [arguments]` runs `fpp <subcommand>
[arguments]`, the executable installed with this package."""
import subprocess
import sys
import sysconfig
from pathlib import Path


def main():
    """Run the tool that `sys.argv[0]` names (`fpp-check`, ...; `fpp` for any
    other name) with the arguments of this process, and exit with its status.

    The nasa/fpp package has this function with this contract: its
    `console_scripts` call it. Here the executables are installed directly,
    so only code that imports it comes this way.
    """
    scripts = Path(sysconfig.get_path("scripts"))
    name = Path(sys.argv[0]).name
    tool = scripts / (name if name.startswith("fpp-") else "fpp")
    if not tool.exists():
        print(f"[ERROR] {tool} does not exist: reinstall fprime-fpp", file=sys.stderr)
        sys.exit(1)
    sys.exit(subprocess.run([str(tool), *sys.argv[1:]], check=False).returncode)


if __name__ == "__main__":
    main()
