#!/usr/bin/env python3
"""Check that the conformance ratchet fails when it must, that the rule for
JVM stack traces accepts nothing but missing frames, and that
`scripts/supplemental.py` runs a test named on its command line.

Each mutation changes one supplemental test of the work tree (or lists a
supplemental or a reference test as a known failure), runs `scripts/conformance.py --tool TOOL --base HEAD` and
expects it to fail with the message of the rule that the mutation breaks. The
work tree is restored after every mutation. Run it on a clean work tree with
the release build of the tools: `HEAD` is what the mutations are compared
with.

Usage:
  scripts/test-ratchet.py
"""

import os
import shutil
import subprocess
import sys

from scratch import remove_tree
import ratchet
import supplemental
import vacuous

TOOL = "fpp-check"
TEST = "adv_semantic1_fpp"
TEST_ID = f"{ratchet.SUPPLEMENTAL}{TOOL}/{TEST}"
DIRECTORY = supplemental.TESTS / TOOL / TEST
# A reference test: the reference checkout itself cannot be changed (the run
# refuses a modified one), its tests can only be listed.
REFERENCE_TEST = "fpp-check/array/default_error"
# `fpp-check -u` writes to the input file
OVERWRITES_INPUT = "fpp-check/rev4e_ok_038"
SCRATCH = ratchet.ROOT / "target" / "conformance" / "ratchet-test"


def conformance(base="HEAD", ci=False):
    """Run the conformance check of TOOL against `base`, as on a developer's
    machine or as in CI; return (status, output)."""
    environment = {name: value for name, value in os.environ.items() if name != "GITHUB_ACTIONS"}
    if ci:
        environment["GITHUB_ACTIONS"] = "true"
    run = subprocess.run(
        [sys.executable, str(ratchet.ROOT / "scripts" / "conformance.py"), "--tool", TOOL,
         "--base", base, "--results", str(SCRATCH / "results.txt")],
        capture_output=True, text=True, check=False, env=environment)
    return run.returncode, run.stdout + run.stderr


def run_one_supplemental_test():
    """Run `scripts/supplemental.py` on TEST alone; return whether it reports
    that test, and only that test, as passed."""
    run = subprocess.run(
        [sys.executable, str(ratchet.ROOT / "scripts" / "supplemental.py"), f"{TOOL}/{TEST}"],
        capture_output=True, text=True, check=False)
    passed = (run.returncode == 0 and f"PASSED {TOOL}/{TEST}\n" in run.stdout
              and "1 of 1 supplemental tests passed" in run.stdout)
    if not passed:
        print(run.stdout + run.stderr)
    return passed


def list_as_known_failure():
    with ratchet.KNOWN_FAILURES.open("a") as known:
        known.write(TEST_ID + "\n")


def break_expected_output():
    with (DIRECTORY / "expected" / "stdout").open("a") as stdout:
        stdout.write("not the output of the tool\n")


def make_vacuous(directory=DIRECTORY):
    """A model without errors: the tool prints nothing and succeeds, as a tool
    that does nothing would."""
    for path in directory.glob("*.fpp"):
        path.write_text("constant a = 1\n")
    expected = directory / "expected"
    (expected / "stdout").write_text("")
    (expected / "stderr").write_text("")
    (expected / "status").write_text("0\n")


EMPTIED_LINE = "new lines of emptied-tests.txt are wrong"


def list_as_emptied():
    """The line for a test that the reference accepts in silence since the pin
    moved, where the pin did not move."""
    with ratchet.EMPTIED.open("a") as emptied:
        pin = ratchet.git("-C", "reference/fpp", "rev-parse", "HEAD").stdout.strip()
        emptied.write(f"{TEST_ID} {pin} {ratchet.SUPPLEMENTAL}{TOOL}/v4pin_division_zero\n")


def make_vacuous_and_list():
    make_vacuous()
    list_as_emptied()


# A family that the base does not have
FAMILY = [DIRECTORY.with_name(f"newfamily_{name}") for name in ("one", "two", "three")]
HOLLOW_FAMILY = "are mostly vacuous"


def add_hollow_family():
    """Three new tests of one family, two of them vacuous."""
    for directory in FAMILY:
        shutil.copytree(DIRECTORY, directory)
    for directory in FAMILY[1:]:
        make_vacuous(directory)


def break_and_list():
    break_expected_output()
    list_as_known_failure()


def rename_test():
    DIRECTORY.rename(DIRECTORY.with_name(TEST + "_renamed"))


def edit_expected_status():
    (DIRECTORY / "expected" / "status").write_text("0\n")


def list_reference_test():
    with ratchet.KNOWN_FAILURES.open("a") as known:
        known.write(REFERENCE_TEST + "\n")


def unknown_base_reference_ends_the_run():
    """The vacuous tests of a base whose reference commit the checkout does
    not have cannot be measured: the run ends with an error that names it"""
    commit = "0" * 40
    try:
        vacuous.measure_reference_at(commit)
    except SystemExit as stop:
        return isinstance(stop.code, str) and commit in stop.code
    return False


OTHER = "adv_semantic1"
OTHER_ID = f"{ratchet.SUPPLEMENTAL}{TOOL}/{OTHER}"
NEW = DIRECTORY.with_name(TEST + "_renamed")
NEW_ID = TEST_ID + "_renamed"
UNCHANGED = "a rename must move a test unchanged"


def rename(*pairs):
    with ratchet.RENAMES.open("a") as renames:
        renames.writelines(f"{old} {new}\n" for old, new in pairs)


def rename_to_existing_test():
    """Delete the test and call it a rename to a test that passes already."""
    remove_tree(DIRECTORY, below=supplemental.TESTS)
    rename((TEST_ID, OTHER_ID))


def rename_two_tests_to_one():
    shutil.move(DIRECTORY, NEW)
    remove_tree(DIRECTORY.with_name(OTHER), below=supplemental.TESTS)
    rename((TEST_ID, NEW_ID), (OTHER_ID, NEW_ID))


def rename_and_change_input():
    """Rename the test and replace it with one that any tool passes."""
    shutil.move(DIRECTORY, NEW)
    make_vacuous(NEW)
    rename((TEST_ID, NEW_ID))


def rename_and_change_expected_output():
    shutil.move(DIRECTORY, NEW)
    with (NEW / "expected" / "stdout").open("a") as stdout:
        stdout.write("not the output of the tool\n")
    rename((TEST_ID, NEW_ID))


DEVIATION = "adv_unterminated_ml_fpp"
DEVIATION_ID = f"{ratchet.SUPPLEMENTAL}{TOOL}/{DEVIATION}"
DEVIATION_DELETED = "tests that are JVM stack-trace deviations at HEAD were deleted"


def unlist_deviation():
    kept = [line for line in ratchet.DEVIATIONS.read_text().splitlines() if line != DEVIATION_ID]
    ratchet.DEVIATIONS.write_text("\n".join(kept) + "\n")


def delete_deviation():
    """Delete a test that differs only in the frames of a JVM stack trace: it
    is no pass, but it checks everything else."""
    remove_tree(DIRECTORY.with_name(DEVIATION), below=supplemental.TESTS)
    unlist_deviation()


def list_deviation_as_known_failure():
    """Break such a test and move it to the known failures."""
    with (DIRECTORY.with_name(DEVIATION) / "expected" / "stdout").open("a") as stdout:
        stdout.write("not the output of the tool\n")
    unlist_deviation()
    with ratchet.KNOWN_FAILURES.open("a") as known:
        known.write(DEVIATION_ID + "\n")


TRIVIAL = "adv2_blank"
OTHER_INPUTS = "have other inputs or arguments now"


def overwrite(test):
    """Put the files of the passing test TRIVIAL in the place of those of `test`."""
    remove_tree(DIRECTORY.with_name(test), below=supplemental.TESTS)
    shutil.copytree(DIRECTORY.with_name(TRIVIAL), DIRECTORY.with_name(test), symlinks=True)


def overwrite_deviation():
    """Replace a deviation by a test that passes and take it off the list."""
    overwrite(DEVIATION)
    unlist_deviation()


def add_input():
    """Give a passing test another file, which git does not track yet."""
    (DIRECTORY / "locs.fpp").write_text("locate constant a at \"semantic1.fpp\"\n")


def env_file(text):
    """Give a passing test variables of the environment."""
    return lambda: (DIRECTORY / "env").write_text(text)


def java_options(text):
    """Give a passing test options of the JVM of the reference."""
    return lambda: (DIRECTORY / "java-options").write_text(text)


JAVA_OPTIONS = "hold something else than one `-Xss<n>` (1m at least) and one `-Xmx<n>` (256m at least) at most"
ENV_FILE = "set a variable other than LC_ALL and LOCPATH"
DEVIATION_WORSE = "now differ in more"


def edit_deviation(name, edit):
    """Edit the expected file `name` of a JVM stack-trace deviation."""
    path = DIRECTORY.with_name(DEVIATION) / "expected" / name
    path.write_bytes(edit(path.read_bytes()))


def list_passing_test_as_deviation():
    with ratchet.DEVIATIONS.open("a") as listed:
        listed.write(TEST_ID + "\n")


NO_LIVE_COMPARISON = "names the live comparison with the reference there"
NO_LINUX = "Linux is left out"


def leave_out(platform, listed=False):
    """Say that the expected output of a passing test is not for `platform`,
    with or without a line that names a live comparison there."""
    kept = [name for name in supplemental.PLATFORMS if name != platform]
    (DIRECTORY / supplemental.PLATFORMS_FILE).write_text("".join(name + "\n" for name in kept))
    if listed:
        with ratchet.PLATFORM_DIFFERENTIALS.open("a") as lines:
            lines.write(f"{TEST_ID} {platform} scripts/differential-locales.py\n")


def platform_rule_cases():
    """The cases of `ratchet.check_platforms`: (name, lines of the file
    `platforms` of the one test or None, lines of the list, text of the
    workflow, the message of the problem or None if there is none)."""
    test = f"{ratchet.SUPPLEMENTAL}{TOOL}/case"
    script = "scripts/differential-locales.py"
    line = (test, "macos", script)
    job = ("jobs:\n  locales:\n    runs-on: macos-latest\n    steps:\n      - uses: actions/checkout@v4\n"
           "      - name: Compare\n        run: python3 %s --system\n"
           "  differential:\n    runs-on: ubuntu-latest\n    needs: [part, locales]\n    if: always()\n"
           "    steps:\n      - run: test \"${{ needs.part.result }}\" = success\n"
           "      - name: macOS\n        run: test \"${{ needs.locales.result }}\" = success\n")
    workflow = job % script
    compare = f"        run: python3 {script} --system\n"
    gate = '        run: test "${{ needs.locales.result }}" = success\n'

    def changed(old, new):
        assert old in workflow
        return workflow.replace(old, new)

    # the workflows that the seventh review got accepted, and their kin: the
    # job that compares is there, and does not compare or does not gate
    no_comparison = [
        ("the job has a condition", changed("    runs-on: macos-latest\n", "    runs-on: macos-latest\n    if: false\n")),
        ("the job may fail", changed("    runs-on: macos-latest\n",
                                     "    runs-on: macos-latest\n    continue-on-error: true\n")),
        ("the step may fail", changed(compare, compare + "        continue-on-error: true\n")),
        ("the step has a condition", changed(compare, "        if: false\n" + compare)),
        ("the step prints the name of the script", changed(compare, f"        run: echo {script}\n")),
        ("the step runs the self-test only", changed(compare, f"        run: python3 {script} --self-test\n")),
        ("the step ignores the failure", changed(compare, f"        run: python3 {script} --system || true\n")),
        ("the step runs more than the comparison", changed(compare, f"        run: true; python3 {script} --system\n")),
        ("the command is in a block with others",
         changed(compare, f"        run: |\n          python3 {script} --system || true\n")),
        ("the step is a comment", changed(compare, "        run: true\n        # " + compare.strip() + "\n")),
        ("the required job does not need the job", changed("needs: [part, locales]", "needs: [part]")),
        ("the required job needs the job and does not test its result", changed(gate, "        run: true\n")),
        ("the required job tests the result and may fail",
         changed(gate, gate + "        continue-on-error: true\n")),
        ("the required job does not run when the job failed", changed("    if: always()\n", "    if: success()\n")),
        ("another job than the required one needs the job", changed("  differential:", "  other:")),
    ]
    # the macOS jobs of CI are off without a repository variable
    # (docs/macos-ci.md): the job has that condition and no other, and the
    # required job tests for the result that the variable makes
    condition = f"    runs-on: macos-latest\n    if: {ratchet.MACOS_CONDITION}\n"
    variable_gate = gate.replace("success", ratchet.MACOS_RESULT)
    by_variable = changed("    runs-on: macos-latest\n", condition).replace(gate, variable_gate)
    assert by_variable.count("vars.MACOS_CI") == 2
    no_comparison += [
        ("the job has the condition of the variable and the required job tests for a pass only",
         changed("    runs-on: macos-latest\n", condition)),
        ("the required job tests for the result of the variable and the job has no condition",
         changed(gate, variable_gate)),
        ("the job has the condition of another variable",
         by_variable.replace(condition, condition.replace("MACOS_CI", "OTHER"))),
        ("the job has the condition of the variable with a value that is never set",
         by_variable.replace(condition, condition.replace("'true'", "'never'"))),
        ("the job has the condition of the variable and another",
         by_variable.replace(condition, condition.rstrip("\n") + " && false\n")),
        ("the job has the condition of the variable and may fail",
         by_variable.replace(condition, condition + "    continue-on-error: true\n")),
        ("the required job accepts a job that did not run, whatever the variable",
         by_variable.replace(variable_gate, gate.replace("success", "skipped"))),
        ("a job on Linux has the condition of the variable",
         by_variable.replace("macos-latest", "ubuntu-latest")),
    ]
    return [
        ("macOS left out, the live comparison named and run by CI on macOS when the variable is set",
         "linux\n", [line], by_variable, None),
        ("a test without the file", None, [], workflow, None),
        ("every platform", "linux\nmacos\n", [], workflow, None),
        ("macOS left out to hide a failure there: no live comparison is named",
         "linux\n", [], workflow, NO_LIVE_COMPARISON),
        ("macOS left out, the live comparison named and run by CI on macOS",
         "linux\n", [line], workflow, None),
        ("Linux left out", "macos\n", [], workflow, NO_LINUX),
        ("Linux left out with a line for it", "macos\n", [(test, "linux", script)],
         workflow.replace("macos", "ubuntu"), NO_LINUX),
        ("no platform", "", [line], workflow, NO_LINUX),
        ("an unknown platform", "linux\nmacos\nwindows\n", [], workflow, "unknown platform"),
        ("a script that does not run the listed tests", "linux\n",
         [(test, "macos", "scripts/differential-cli.sh")], job % "scripts/differential-cli.sh",
         "is not a script that runs the listed tests"),
        ("a script that no job runs", "linux\n", [line], job % "scripts/other.py", "no job of"),
        ("a script that CI runs on Linux only", "linux\n", [line],
         workflow.replace("macos", "ubuntu"), "no job of"),
        ("a script that another job runs than the one on macOS", "linux\n", [line],
         job % "scripts/other.py" + "  more:\n    runs-on: ubuntu-latest\n    steps:\n"
         f"      - run: python3 {script} --system\n", "no job of"),
        ("a line for a test that leaves nothing out", "linux\nmacos\n", [line], workflow,
         "does not leave out that platform"),
        ("a line for a test that does not exist", None,
         [(test + "_gone", "macos", script)], workflow, "does not leave out that platform"),
        ("the required job without a condition", "linux\n", [line], changed("    if: always()\n", ""), None),
    ] + [(f"no comparison: {name}", "linux\n", [line], text, "no job of") for name, text in no_comparison]


def check_platform_rule():
    """Run the cases of `platform_rule_cases`, then show that a test that is
    not for this platform has no result; return the number of failures."""
    failures = 0
    scratch = SCRATCH / "platform-rule"
    directory = scratch / TOOL / "case"
    for name, platforms, listed, workflow, message in platform_rule_cases():
        remove_tree(scratch, ignore_errors=True)
        directory.mkdir(parents=True)
        (directory / "args").write_text("a.fpp\n")
        if platforms is not None:
            (directory / supplemental.PLATFORMS_FILE).write_text(platforms)
        problems = "\n".join(ratchet.check_platforms(scratch, listed, workflow))
        right = message in problems if message else not problems
        print(f"{'PASSED' if right else 'FAILED'} platform rule: {name}")
        if not right:
            failures += 1
            print(problems)
    here = supplemental.this_platform()
    other = next(name for name in supplemental.PLATFORMS if name != here)
    (directory / supplemental.PLATFORMS_FILE).write_text(other + "\n")
    skipped = set()
    results = supplemental.run_all(ratchet.ROOT / "target" / "release", tests_dir=scratch,
                                   scratch="platform-rule", skipped=skipped)
    right = results == {} and skipped == {f"{TOOL}/case"}
    print(f"{'PASSED' if right else 'FAILED'} platform rule: a test that is not for this "
          "platform is not run and is not a pass")
    return failures + (0 if right else 1)


def check_input_modes():
    """Show that a test whose tool overwrites an input passes whatever the
    permissions of the checkout are; return the number of failures."""
    scratch = SCRATCH / "input-modes"
    failures = 0
    for mode in (0o644, 0o664, 0o600):
        remove_tree(scratch, ignore_errors=True)
        shutil.copytree(supplemental.TESTS / OVERWRITES_INPUT, scratch / OVERWRITES_INPUT)
        for path in (scratch / OVERWRITES_INPUT).glob("*.fpp"):
            path.chmod(mode)
        results = supplemental.run_all(ratchet.ROOT / "target" / "release", tests_dir=scratch,
                                       scratch="input-modes")
        right = results == {OVERWRITES_INPUT: True}
        print(f"{'PASSED' if right else 'FAILED'} a tool overwrites an input with permissions {mode:03o}")
        failures += 0 if right else 1
    return failures


MUTATIONS = [
    ("a passing test fails", break_expected_output,
     "REGRESSIONS: tests fail that are not known failures"),
    ("a passing test is listed as a known failure", list_as_known_failure,
     "known failures pass or do not exist"),
    ("a passing test is deleted", lambda: remove_tree(DIRECTORY, below=supplemental.TESTS),
     "were deleted or made known failures"),
    ("a passing test is broken and listed", break_and_list,
     "were deleted or made known failures"),
    ("a real pass is made vacuous", make_vacuous,
     "are vacuous now"),
    ("a real pass is made vacuous and listed as emptied by the reference", make_vacuous_and_list,
     "are vacuous now"),
    ("a test is listed as emptied by the reference with the same pin", list_as_emptied, EMPTIED_LINE),
    ("a family of new tests is mostly vacuous", add_hollow_family, HOLLOW_FAMILY),
    ("a passing test is renamed", rename_test,
     "were deleted or made known failures"),
    ("the expected status of a passing test is edited", edit_expected_status,
     "REGRESSIONS: tests fail that are not known failures"),
    ("a passing reference test is listed as a known failure", list_reference_test,
     "known failures pass or do not exist"),
    ("a passing test is deleted as a rename to an existing test", rename_to_existing_test,
     UNCHANGED),
    ("two passing tests are renamed to one", rename_two_tests_to_one, UNCHANGED),
    ("a passing test is renamed and its input changed", rename_and_change_input, UNCHANGED),
    ("a passing test is renamed and its expected output changed",
     rename_and_change_expected_output, UNCHANGED),
    ("a JVM stack-trace deviation is deleted", delete_deviation, DEVIATION_DELETED),
    ("a JVM stack-trace deviation is broken and listed as a known failure",
     list_deviation_as_known_failure, DEVIATION_DELETED),
    ("a passing test is overwritten in place by another passing test",
     lambda: overwrite(TEST), OTHER_INPUTS),
    ("a JVM stack-trace deviation is overwritten by a passing test and unlisted",
     overwrite_deviation, OTHER_INPUTS),
    ("a passing test gets another input file", add_input, OTHER_INPUTS),
    ("the expected standard output of a JVM stack-trace deviation is edited",
     lambda: edit_deviation("stdout", lambda old: old + b"more\n"), DEVIATION_WORSE),
    ("the expected status of a JVM stack-trace deviation is edited",
     lambda: edit_deviation("status", lambda old: b"0\n"), DEVIATION_WORSE),
    ("the exception line of a JVM stack-trace deviation is edited",
     lambda: edit_deviation("stderr", lambda old: old.replace(b"Exception: ", b"Exception: 1", 1)),
     DEVIATION_WORSE),
    ("a JVM stack-trace deviation is taken off the list", unlist_deviation,
     "trace and are not listed"),
    ("a passing test leaves out macOS and no live comparison is named",
     lambda: leave_out("macos"), NO_LIVE_COMPARISON),
    ("a passing test leaves out Linux", lambda: leave_out("linux", listed=True), NO_LINUX),
    ("a passing test gets a JVM agent", java_options("-javaagent:agent.jar\n"), JAVA_OPTIONS),
    ("a passing test gets a JVM property beside the stack",
     java_options("-Xss1g -Dfile.encoding=ISO-8859-1\n"), JAVA_OPTIONS),
    ("a passing test gets a JVM class path", java_options("-Xss1g\n-cp\n.\n"), JAVA_OPTIONS),
    ("a passing test gets the JVM stack twice", java_options("-Xss1g -Xss1k\n"), JAVA_OPTIONS),
    ("a passing test gets an empty file of JVM options", java_options("\n"), JAVA_OPTIONS),
    ("a passing test gets a JVM option with a suffix", java_options("-Xss1g,x\n"), JAVA_OPTIONS),
    ("a passing test gets a JVM stack of one byte", java_options("-Xss1\n"), JAVA_OPTIONS),
    ("a passing test gets a JVM stack under the default", java_options("-Xss512k\n"), JAVA_OPTIONS),
    ("a passing test gets a JVM heap of one byte", java_options("-Xmx1\n"), JAVA_OPTIONS),
    ("a passing test gets a JVM heap of 64 MiB", java_options("-Xss1g -Xmx64m\n"), JAVA_OPTIONS),
    ("a passing test sets the JVM options of the launcher in its `env`",
     env_file("FPP_REF_JAVA_OPTIONS=-Dfile.encoding=ISO-8859-1 -ea\n"), ENV_FILE),
    ("a passing test sets another java for the launcher in its `env`", env_file("FPP_REF_JAVA=/bin/true\n"), ENV_FILE),
    ("a passing test sets JAVA_TOOL_OPTIONS in its `env`",
     env_file("LC_ALL=C\nJAVA_TOOL_OPTIONS=-Dreviewer=1\n"), ENV_FILE),
    ("a passing test sets _JAVA_OPTIONS in its `env`", env_file("_JAVA_OPTIONS=-Dreviewer=1\n"), ENV_FILE),
    ("a passing test sets JDK_JAVA_OPTIONS in its `env`", env_file("JDK_JAVA_OPTIONS=-Dreviewer=1\n"), ENV_FILE),
    ("a passing test sets JAVA_HOME in its `env`", env_file("JAVA_HOME=/nowhere\n"), ENV_FILE),
    ("a passing test sets PATH in its `env`", env_file("PATH=/nowhere:/usr/bin:/bin\n"), ENV_FILE),
    ("a passing test sets LD_PRELOAD in its `env`", env_file("LD_PRELOAD=/nowhere/lib.so\n"), ENV_FILE),
    ("a passing test sets LD_LIBRARY_PATH in its `env`", env_file("LD_LIBRARY_PATH=/nowhere\n"), ENV_FILE),
    ("a passing test sets DYLD_INSERT_LIBRARIES in its `env`", env_file("DYLD_INSERT_LIBRARIES=/nowhere/lib.dylib\n"), ENV_FILE),
    # Review of area 6, finding D1: a name that no list of refused names had
    ("a passing test makes the launcher of the JVM print its dump in its `env`",
     env_file("_JAVA_LAUNCHER_DEBUG=1\n"), ENV_FILE),
    ("a passing test sets a variable that nothing reads in its `env`", env_file("LC_ALL=C\nREVIEWER=1\n"), ENV_FILE),
    ("a passing test has a line without a name in its `env`", env_file("LC_ALL=C\n\n"), ENV_FILE),
    ("a passing test is listed as a JVM stack-trace deviation", list_passing_test_as_deviation,
     "tests listed as JVM stack-trace deviations pass or do not exist"),
]


# The mutations of a passing test whose name mentions a deviation
ON_TEST = [list_passing_test_as_deviation]


def copy(source, target):
    """Copy a file or a directory."""
    if source.is_dir():
        shutil.copytree(source, target, symlinks=True)
    else:
        shutil.copy(source, target)


def frame_rule_cases():
    """The cases of the rule for a reference that dies with a JVM stack trace
    (`supplemental.matches_jvm_trace`): (name, tool, standard error of the
    reference, of our tool, whether the rule accepts it)."""
    trace = b'Exception in thread "main" java.lang.Error: no\n\tat a.b(C.java:1)\n\tat d.e(F.java:2)\n'
    line = b'Exception in thread "main" java.lang.Error: no\n'
    report = b"fpp-from-xml\nfile: %s/a.xml\nerror: java.lang.Error: no\n" % supplemental.PATH_PREFIX.encode()
    xml, check = "fpp-from-xml", "fpp-check"
    # A message of several lines (an internal error that quotes a location)
    long_line = b'Exception in thread "main" internal error: no: a.fpp:1.1\nmodule T {}\n^)\n'
    long_trace = long_line + b"\tat a.b(C.java:1)\n"
    return [
        ("a message of several lines without the frames", check, long_trace, long_line, True),
        ("a message of several lines, the first only", check, long_trace,
         long_line.split(b"\n")[0] + b"\n", False),
        ("a message of several lines, a line changed", check, long_trace,
         long_line.replace(b"module T", b"module U"), False),
        ("a reference with a line after the frames of a long message", check,
         long_trace + b"^)\n", long_line, False),
        ("the exception without the frames, of fpp-from-xml", xml, trace, line, True),
        ("the exception without the frames, of another tool", check, trace, line, True),
        ("the frames themselves", check, trace, trace, False),
        ("another message", check, trace, line.replace(b"no", b"yes"), False),
        ("another class of exception", check, trace, line.replace(b"Error", b"Exception"), False),
        ("a line before the exception", check, trace, b"warning\n" + line, False),
        ("a line after the exception", check, trace, line + b"panicked\n", False),
        ("a line before the exception, of fpp-from-xml", xml, trace, b"warning\n" + line, False),
        ("an error report at a file from fpp-from-xml", xml, trace, report, False),
        ("an error report at a file from another tool", check, trace, report, False),
        ("diagnostics of a compiler tool that end with `error: <message>`", check, trace,
         b"fpp-check\n%s/a.fpp:1.1\nmodule M {}\n^\nerror: java.lang.Error: no\n"
         % supplemental.PATH_PREFIX.encode(), False),
        ("diagnostics of a compiler tool before the exception", check, trace,
         b"fpp-check\n%s/a.fpp:1.1\nerror: undefined symbol\n" % supplemental.PATH_PREFIX.encode() + line,
         False),
        ("no standard error", check, trace, b"", False),
        ("a reference that reports more than a trace", check, b"warning\n" + trace, line, False),
        ("a reference with a line between the frames", check,
         trace + b"Caused by: x\n", line, False),
    ]


def check_frame_rule():
    """Run the cases of `frame_rule_cases`, then one where only the standard
    output differs; return the number that the rule decides wrongly."""
    failures = 0
    cases = [(*case, b"") for case in frame_rule_cases()]
    cases.append(("another standard output", "fpp-check", cases[1][2], cases[1][3], False, b"more\n"))
    for name, tool, reference, ours, accepted, stdout in cases:
        scratch = SCRATCH / "frame-rule"
        remove_tree(scratch, ignore_errors=True)
        source, actual = scratch / tool / "case", scratch / "actual"
        expected = source / "expected"
        for directory, stderr, out in ((expected, reference, b""), (actual, ours, stdout)):
            directory.mkdir(parents=True)
            (directory / "stderr").write_bytes(stderr)
            (directory / "stdout").write_bytes(out)
            (directory / "status").write_text("1\n")
        (source / "args").write_text("a.xml\n")
        right = supplemental.matches_jvm_trace(source, expected, actual) == accepted
        print(f"{'PASSED' if right else 'FAILED'} frame rule: {name}")
        failures += not right
    return failures


def check_emptied_rule():
    """One line of `emptied-tests.txt` that excuses a test, then each of its
    conditions broken alone (`ratchet.excused_as_emptied`); return the number
    that the rule decides wrongly."""
    test, new, other = (f"supplemental/fpp-check/{name}" for name in ("old", "new", "other"))
    reference, xml = "fpp-check/array/old", "supplemental/fpp-from-xml/new"
    good = {"became_vacuous": {test}, "listed": {test: ("b", new)}, "pins": ("a", "b", "b"),
            "real_passes": {new}, "base_tests": {test}, "silent": lambda _: True}
    cases = [
        ("the reference prints nothing since the pin moved", {}, True),
        ("the pin did not move", {"pins": ("b", "b", "b")}, False),
        ("the line names another commit", {"listed": {test: ("a", new)}}, False),
        ("the expected output is that of another commit", {"pins": ("a", "b", "a")}, False),
        ("the expected output is not empty", {"silent": lambda _: False}, False),
        ("the test did not become vacuous", {"became_vacuous": {other}}, False),
        ("a reference test", {"became_vacuous": {reference}, "listed": {reference: ("b", new)}}, False),
        ("the new test is vacuous or fails", {"real_passes": set()}, False),
        ("the new test is one of the base", {"base_tests": {test, new}}, False),
        ("the new test is of another tool",
         {"listed": {test: ("b", xml)}, "real_passes": {xml}}, False),
    ]
    failures = 0
    for name, changes, accepted in cases:
        excused, problems = ratchet.excused_as_emptied(**(good | changes))
        right = (bool(excused), bool(problems)) == (accepted, not accepted)
        print(f"{'PASSED' if right else 'FAILED'} emptied rule: {name}")
        failures += not right
    return failures


# The empty tree, which every git repository has: a base with no tests and
# no list of known failures
EMPTY_TREE = "4b825dc642cb6eb9a060e54bf8d69288fbee4904"


def check_unusable_base():
    """A base without a list of known failures switches the rules about the
    base off: a notice on a developer's machine, a failure in CI. Returns the
    number of failures (0 or 1)."""
    message = "No base commit with a list of known failures"
    local_status, local_output = conformance(EMPTY_TREE)
    ci_status, ci_output = conformance(EMPTY_TREE, ci=True)
    said = (local_status == 0 and message in local_output
            and ci_status != 0 and message in ci_output)
    print(f"{'PASSED' if said else 'FAILED'} a base without a list of known failures fails in CI")
    if not said:
        print(local_output, ci_output)
    return 0 if said else 1


def base_ratchet(base="HEAD"):
    """Run the ratchet of the commit `base` on the work tree
    (`scripts/base-ratchet.sh`); return (status, output)."""
    environment = {name: value for name, value in os.environ.items() if name != "GITHUB_ACTIONS"}
    run = subprocess.run(
        [str(ratchet.ROOT / "scripts" / "base-ratchet.sh"), base, "--tool", TOOL,
         "--results", str(SCRATCH / "base-results.txt")],
        capture_output=True, text=True, check=False, env=environment)
    return run.returncode, run.stdout + run.stderr


def check_base_ratchet():
    """A change that switches the ratchet off and deletes a passing test
    passes the ratchet of the work tree; the ratchet of the base commit must
    report the test. The same for a ratchet whose base selection is replaced
    by a commit without tests. Returns the number of failures."""
    script = ratchet.ROOT / "scripts" / "conformance.py"
    original = script.read_text()
    weakened = {
        "the rules switched off": (
            "    failing = {test for test, passed in results.items() if not passed} - deviations\n",
            "    return []\n"),
        "the base replaced by a commit without tests": (
            "    base = args.base or ratchet.default_base()\n",
            f"    base = '{EMPTY_TREE}'\n"),
    }
    failures = 0
    status, output = base_ratchet()
    clean = status == 0
    print(f"{'PASSED' if clean else 'FAILED'} the ratchet of the base passes the unchanged tree")
    if not clean:
        failures += 1
        print(output)
    status, output = base_ratchet(EMPTY_TREE)
    refused = status != 0 and "cannot read the scripts of the base commit" in output
    print(f"{'PASSED' if refused else 'FAILED'} a base without a ratchet is an error")
    if not refused:
        failures += 1
        print(output)
    saved = SCRATCH / "saved-base"
    for name, (line, replacement) in weakened.items():
        if line not in original:
            sys.exit(f"error: scripts/conformance.py has no line to weaken for: {name}")
        remove_tree(saved, ignore_errors=True)
        shutil.copytree(DIRECTORY, saved)
        try:
            script.write_text(original.replace(line, replacement))
            remove_tree(DIRECTORY, below=supplemental.TESTS)
            own_status, own_output = conformance()
            status, output = base_ratchet()
        finally:
            script.write_text(original)
            remove_tree(DIRECTORY, below=supplemental.TESTS, ignore_errors=True)
            shutil.copytree(saved, DIRECTORY)
        # The weakened ratchet must pass, or this case shows nothing
        caught = (own_status == 0 and status != 0 and TEST_ID in output
                  and "were deleted or made known failures" in output)
        print(f"{'PASSED' if caught else 'FAILED'} the ratchet of the base reports a test "
              f"deleted with {name}")
        if not caught:
            failures += 1
            print(own_output, output)
    return failures


def main():
    SCRATCH.mkdir(parents=True, exist_ok=True)
    frame_rule_failures = (check_frame_rule() + check_platform_rule() + check_input_modes()
                           + check_emptied_rule() + check_unusable_base() + check_base_ratchet())
    status, output = conformance()
    if status != 0:
        sys.exit(f"error: the run without a mutation fails:\n{output}")
    # What the mutations change: three tests and five lists
    changed = [DIRECTORY, DIRECTORY.with_name(OTHER), DIRECTORY.with_name(DEVIATION),
               ratchet.KNOWN_FAILURES, ratchet.RENAMES, ratchet.DEVIATIONS, ratchet.EMPTIED,
               ratchet.PLATFORM_DIFFERENTIALS]
    saved = SCRATCH / "saved"
    selected = run_one_supplemental_test()
    print(f"{'PASSED' if selected else 'FAILED'} supplemental.py runs one selected test")
    failures = frame_rule_failures + (0 if selected else 1)
    unknown = unknown_base_reference_ends_the_run()
    print(f"{'PASSED' if unknown else 'FAILED'} a base that pins an unknown reference commit ends the run")
    failures += 0 if unknown else 1
    for name, mutate, message in MUTATIONS:
        remove_tree(saved, ignore_errors=True)
        saved.mkdir()
        for path in changed:
            copy(path, saved / path.name)
        try:
            mutate()
            status, output = conformance()
        finally:
            for path in [*changed, NEW, *FAMILY]:
                remove_tree(path, below=supplemental.TESTS) if path.is_dir() else path.unlink(missing_ok=True)
            for path in changed:
                copy(saved / path.name, path)
        test = (REFERENCE_TEST if mutate is list_reference_test
                else f"{TOOL}/newfamily" if mutate is add_hollow_family
                else TEST_ID if mutate in ON_TEST else DEVIATION_ID if "deviation" in name
                else TEST_ID)
        caught = status != 0 and message in output and test in output
        print(f"{'PASSED' if caught else 'FAILED'} {name}")
        if not caught:
            failures += 1
            print(output)
    # Not a mutation: the options of the JVM of the reference are no input
    # of the test (a reference run that they change changes `expected/`)
    try:
        (DIRECTORY / "java-options").write_text("-Xss1g -Xmx4g\n")
        status, output = conformance()
    finally:
        (DIRECTORY / "java-options").unlink(missing_ok=True)
    print(f"{'PASSED' if status == 0 else 'FAILED'} a passing test gets JVM options for the reference")
    if status != 0:
        failures += 1
        print(output)
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
