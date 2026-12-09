"""The oracles of scripts/scala-oracle, which run inside the reference (Scala)
implementation: how the differential scripts build and run them.

An oracle ends with status 0, with status 3 (`REJECTED`) when the reference
reports an error in the input, or with status 4 (`DIED`) when the reference
throws an exception on it, of which its tools die
(scripts/scala-oracle/Reference.java). Any other end is the Java runtime
failing (it did not start, was killed, ran out of memory): that says nothing
about the input, so the oracle is run again, and after three failures the
script stops with what the runtime printed. A failed run is never taken for a
rejection or for a model to skip.

Environment: FPP_REFERENCE_BIN (default target/reference/bin) and FPP_REF_JAVA
/ JAVA_HOME for the JVM, as for scripts/differential.sh.
"""

import hashlib
import os
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
REFERENCE_BIN = pathlib.Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target/reference/bin"))
SOURCES = ROOT / "scripts/scala-oracle"
CLASSES = ROOT / "target/oracle"
EXAMPLES = ROOT / "target/release/examples"
KEPT = ROOT / "target/differential-corpus"
REJECTED = 3
DIED = 4
ATTEMPTS = 3


def java_tool(name):
    """The path of a JDK tool: FPP_REF_JAVA, then JAVA_HOME, then PATH"""
    java = os.environ.get("FPP_REF_JAVA")
    if java:
        return str(pathlib.Path(java).with_name(name))
    home = os.environ.get("JAVA_HOME")
    return str(pathlib.Path(home) / "bin" / name) if home else name


def check_reference_jdk():
    """Stop unless the Java runtime is the pinned release of the JDK"""
    if subprocess.run([str(ROOT / "scripts/check-reference-jdk.sh")], check=False).returncode:
        sys.exit(1)


def build(examples):
    """Compile the oracles and build the examples of the fpp crate"""
    check_reference_jdk()
    jar = REFERENCE_BIN / "fpp.jar"
    if not jar.exists():
        sys.exit(f"{jar} not found: run scripts/fetch-reference.sh")
    sources = sorted(str(p) for p in SOURCES.glob("*.java"))
    subprocess.run(
        [java_tool("javac"), "-nowarn", "-cp", str(jar), "-d", str(CLASSES), *sources],
        check=True,
    )
    flags = [arg for name in examples for arg in ("--example", name)]
    subprocess.run(["cargo", "build", "--release", "-p", "fpp", *flags], cwd=ROOT, check=True)


def run(command, cwd):
    """Run a command without the options that the environment gives the JVM"""
    env = {k: v for k, v in os.environ.items() if k != "JDK_JAVA_OPTIONS"}
    done = subprocess.run(command, cwd=cwd, env=env, capture_output=True)
    # Not text=True, which makes a line feed of each carriage return
    done.stdout, done.stderr = (out.decode(errors="replace") for out in (done.stdout, done.stderr))
    return done


def lines(output):
    """The lines of the output of a tool: a line ends at a line feed and may
    contain carriage returns"""
    parts = output.split("\n")
    # What follows the last line feed is a line only if there is anything
    return parts if parts[-1] else parts[:-1]


def keep(kind, command, cwd, runs):
    """Leave what each of `runs` (name -> finished command) printed in a
    directory of target/differential-corpus named by the kind of evidence and
    a digest of the command line and its directory; return the directory"""
    digest = hashlib.sha256(repr((command, str(cwd))).encode()).hexdigest()[:12]
    directory = KEPT / kind / f"{pathlib.Path(command[-1]).stem}-{digest}"
    directory.mkdir(parents=True, exist_ok=True)
    (directory / "command").write_text(f"cd {cwd} && {' '.join(command)}\n")
    for name, done in runs.items():
        (directory / f"{name}.stdout").write_text(done.stdout)
        (directory / f"{name}.stderr").write_text(done.stderr)
        (directory / f"{name}.status").write_text(f"{done.returncode}\n")
    return directory.relative_to(ROOT)


def run_oracle(oracle, arguments, cwd):
    """Run an oracle; its status is 0, `REJECTED` or `DIED`. See the module comment."""
    classpath = f"{REFERENCE_BIN / 'fpp.jar'}:{CLASSES}"
    # A supplemental test names the options of the JVM that its input needs
    # (a deeper stack), as for the reference tool (scripts/supplemental.py)
    options = pathlib.Path(cwd) / "java-options"
    options = options.read_text().split() if options.is_file() else []
    command = [java_tool("java"), "-XX:-UsePerfData", *options, "-cp", classpath, oracle, *arguments]
    failures = {}
    for attempt in range(1, ATTEMPTS + 1):
        done = run(command, cwd)
        if done.returncode in (0, REJECTED, DIED):
            return done
        failures[f"attempt-{attempt}"] = done
        kept = keep("oracle-failures", command, cwd, failures)
        print(
            f"oracle {oracle} failed with status {done.returncode} (attempt {attempt} of "
            f"{ATTEMPTS}, kept in {kept}): {' '.join(arguments)}\n{done.stdout[-2000:]}{done.stderr[-2000:]}",
            file=sys.stderr,
        )
    # Not sys.exit: a worker thread must stop the whole script
    sys.stdout.flush()
    sys.stderr.flush()
    os._exit(3)
