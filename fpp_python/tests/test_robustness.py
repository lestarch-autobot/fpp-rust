"""The bounds of `fpp.parse` and `fpp.analyze` on hostile input (fifth review
of unit F, findings 1, 2, 5 and 6): no path blocks, no input is read without
a limit, the diagnostics of a large file do not copy it, and a call that
takes long can be given up."""

import os
import signal
import subprocess
import sys
import threading
import time
import weakref

import pytest

import fpp
import fpp.isolated

# Long enough to analyze (seconds) that a call can be given up meanwhile, and
# linear in time and memory, so that the abandoned compiler thread ends
SLOW = "".join(f"constant c{i} = {i}\n" for i in range(300_000))


def test_fifo_is_refused_at_once(tmp_path):
    fifo = tmp_path / "pipe.fpp"
    os.mkfifo(fifo)
    for call in (fpp.parse, fpp.analyze):
        with pytest.raises(OSError, match="not a regular file"):
            call(str(fifo))


@pytest.mark.skipif(not os.path.exists("/dev/zero"), reason="no /dev/zero")
def test_endless_file_is_refused():
    with pytest.raises(OSError, match="not a regular file"):
        fpp.parse("/dev/zero")


def test_included_fifo_is_a_diagnostic(tmp_path):
    os.mkfifo(tmp_path / "pipe.fppi")
    main = tmp_path / "main.fpp"
    main.write_text('include "pipe.fppi"\n')
    tree = fpp.parse(str(main))
    assert any("cannot open file" in d.message for d in tree.diagnostics)


def test_oversized_input_is_refused(tmp_path):
    big = tmp_path / "big.fpp"
    with open(big, "wb") as out:
        out.truncate(16 * 1024 * 1024 + 1)
    with pytest.raises(OSError, match="larger than"):
        fpp.parse(str(big))
    with pytest.raises(ValueError, match="larger than"):
        fpp.parse(source=" " * (16 * 1024 * 1024 + 1))


def test_many_diagnostics_share_the_source():
    # 200,000 diagnostics on one line of 200 KB: a copy of the line in each
    # would be 40 GB. Invalid tokens: the reference reports every one of a
    # file, and of the other errors the first only
    resource = pytest.importorskip("resource")
    tree = fpp.parse(source="$$" * 100_000)
    assert len(tree.diagnostics) > 100_000
    peak_kb = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss
    if os.uname().sysname == "Darwin":
        peak_kb //= 1024
    assert peak_kb < 2 * 1024 * 1024, f"peak resident memory {peak_kb} kB"


def test_timeout_gives_the_call_up():
    start = time.monotonic()
    with pytest.raises(TimeoutError):
        fpp.analyze(source=SLOW, timeout=0.05)
    assert time.monotonic() - start < 5
    # The next call is not affected
    assert fpp.parse(source="module M {}\n", timeout=30).diagnostics == []


@pytest.mark.parametrize("timeout", [-1, float("nan"), float("inf")])
def test_timeout_must_be_a_duration(timeout):
    with pytest.raises(ValueError, match="timeout"):
        fpp.parse(source="", timeout=timeout)


@pytest.mark.skipif(not hasattr(signal, "pthread_kill"), reason="no signals")
def test_a_call_can_be_interrupted():
    main = threading.main_thread().ident
    sent = []

    def interrupt():
        sent.append(time.monotonic())
        signal.pthread_kill(main, signal.SIGINT)

    # A process started in the background of a shell without job control
    # ignores SIGINT, and Python then raises no KeyboardInterrupt (this test
    # failed that way, and only there): the test is about the handler of
    # Python, so it has it
    before = signal.signal(signal.SIGINT, signal.default_int_handler)
    timer = threading.Timer(0.05, interrupt)
    start = time.monotonic()
    timer.start()
    try:
        with pytest.raises(KeyboardInterrupt):
            fpp.analyze(source=SLOW)
            # What a failure needs to be understood: it was seen twice in
            # the whole suite and never alone
            pytest.fail(
                "the call returned after %.2f s; signal sent at %s; handler %r"
                % (time.monotonic() - start, [round(at - start, 2) for at in sent], signal.getsignal(signal.SIGINT))
            )
    finally:
        timer.cancel()
        signal.signal(signal.SIGINT, before)


@pytest.mark.skipif(not hasattr(signal, "pthread_kill"), reason="no signals")
def test_an_ignored_interrupt_does_not_end_a_call():
    """Started with SIGINT ignored (`nohup`), Python has no handler for it
    and a call runs to its end: the disposition is the parent's choice"""
    code = (
        "import signal, threading, fpp\n"
        "assert signal.getsignal(signal.SIGINT) is signal.SIG_IGN\n"
        "main = threading.main_thread().ident\n"
        "threading.Timer(0.05, lambda: signal.pthread_kill(main, signal.SIGINT)).start()\n"
        "slow = ''.join(f'constant c{i} = {i}\\n' for i in range(300_000))\n"
        "print(fpp.analyze(source=slow).has_errors)\n"
    )
    ended = subprocess.run(
        [sys.executable, "-c", code],
        capture_output=True,
        text=True,
        timeout=120,
        preexec_fn=lambda: signal.signal(signal.SIGINT, signal.SIG_IGN),
    )
    assert (ended.returncode, ended.stdout.strip()) == (0, "False"), ended.stderr


def test_isolated_diagnostics_are_those_of_the_call():
    import fpp.isolated

    text = "constant a = b\n"
    assert fpp.isolated.diagnostics(source=text) == [str(d) for d in fpp.analyze(source=text).diagnostics]
    assert fpp.isolated.diagnostics(source="module M {}\n", analyze=False) == []
    with pytest.raises(ValueError):
        fpp.isolated.diagnostics()


def test_isolated_call_ends_at_the_time_limit():
    import fpp.isolated

    start = time.monotonic()
    with pytest.raises(TimeoutError):
        fpp.isolated.diagnostics(source=SLOW, timeout=1.0)
    assert time.monotonic() - start < 10


@pytest.mark.skipif(not sys.platform.startswith("linux"), reason="RLIMIT_AS is enforced on Linux")
def test_isolated_call_ends_at_the_memory_limit():
    import fpp.isolated

    assert fpp.isolated.diagnostics(source="module M {}\n", memory_limit=256 << 20) == []
    with pytest.raises(MemoryError):
        fpp.isolated.diagnostics(source=SLOW, timeout=60.0, memory_limit=256 << 20)
    # This process is not affected
    assert fpp.parse(source="module M {}\n").diagnostics == []


# Sixth review of unit F, findings 4, 5 and 10


def diamond(levels):
    """A struct of two members of one type, `levels` deep: 2**levels leaves"""
    lines = [f"struct S{i} {{ a: S{i + 1}, b: S{i + 1} }}" for i in range(levels)]
    return "\n".join(lines + [f"struct S{levels} {{ x: U32 }}", ""])


def test_a_short_text_is_whole_and_a_long_one_is_cut_at_the_bound():
    """The bound of `text.rs`, to the byte: the unit tests of the crate cannot
    be linked without Python (its library has `test = false`)"""
    short = fpp.analyze(source='constant s = { x = "é" }\n')
    assert [str(value) for value in short.analysis.value_map.values() if "x" in str(value)] == ['{ x = "é" }'] * 2
    for first in ("", "a"):
        # 40 members of 200 bytes: far fewer values than are written out,
        # and twice the bytes; `é` is two bytes, so a cut may fall inside it
        members = ", ".join(f'm{i} = "{first}{"é" * 100}"' for i in range(40))
        model = fpp.analyze(source=f"constant s = {{ {members} }}\n")
        assert model.diagnostics == []
        cut = [str(value) for value in model.analysis.value_map.values() if len(str(value)) > 300]
        assert cut
        for text in cut:
            assert text.endswith("é...") or text.endswith('"...') or text.endswith(" ..."), text[-8:]
            assert 4096 - 1 <= len(text.encode()) - 3 <= 4096, len(text.encode())


def test_repr_and_str_of_a_shared_value_are_bounded():
    model = fpp.analyze(source=diamond(30))
    assert model.diagnostics == []
    # Processor time, here and in the two tests of a huge value below: a
    # loaded machine does not lengthen it, and the work without the bound
    # (2^30 members, five million digits) is thousands of times the work
    # with it
    start = time.process_time()
    seen = 0
    for ty in model.analysis.type_map.values():
        for value in (ty, getattr(ty, "default", None), getattr(ty, "anon_struct", None)):
            for text in (repr(value), str(value)):
                assert len(text.encode()) <= 4096 + 64, len(text)
                seen += text.endswith("...>") or text.endswith("...")
    assert seen > 0, "no text was cut: the model is not the one meant"
    assert time.process_time() - start < 10


def test_short_repr_is_whole():
    model = fpp.analyze(source="struct S { x: U32 }\n")
    (ty,) = [t for t in model.analysis.type_map.values() if type(t).__name__ == "Struct"]
    assert repr(ty) == "<Type.Struct struct S>"
    assert str(ty.default) == "{ x = 0: U32 }: S"


# In a process of its own: in this one, the compiler thread of a call that
# an earlier test interrupted may still run, and starts and ends threads
NO_THREAD_BEHIND = """
import faulthandler, os, sys, fpp
source = "".join(f"constant c{i} = {i}\\n" for i in range(300_000))
tasks = lambda: sorted(os.listdir("/proc/self/task"))


def read(task, name):
    try:
        with open(f"/proc/self/task/{task}/{name}") as file:
            return file.read().strip()
    except OSError as error:
        return f"({error})"


def describe(task):
    # Name, state and the system call the thread waits in: a thread of the
    # compiler has no Python stack
    state = read(task, "stat").rpartition(")")[2].split()[:1]
    return f"thread {task}: name {read(task, 'comm')!r}, state {state}, syscall {read(task, 'syscall')}"


before = tasks()
for round in range(3):
    try:
        fpp.analyze(source=source, timeout=0.2)
    except TimeoutError:
        after = tasks()
        if after != before:
            print(f"after call {round}: threads {before} became {after}", file=sys.stderr)
            for task in after:
                new = "" if task in before else " (new)"
                print(describe(task) + new, file=sys.stderr)
            faulthandler.dump_traceback(all_threads=True)
            raise SystemExit(1)
        continue
    raise SystemExit("the call was not given up")
"""


@pytest.mark.skipif(not os.path.isdir("/proc/self/task"), reason="no /proc")
def test_timeout_leaves_no_thread_behind():
    done = subprocess.run([sys.executable, "-c", NO_THREAD_BEHIND], capture_output=True, text=True)
    assert done.returncode == 0, done.stderr


def test_timeout_reads_what_the_call_reads(tmp_path):
    main = tmp_path / "main.fpp"
    main.write_text("constant a = b\n")
    lib = tmp_path / "lib.fpp"
    lib.write_text("constant b = 1\n")
    model = fpp.analyze(str(main), imports=[str(lib)], timeout=60)
    assert model.diagnostics == []
    assert len(fpp.analyze(str(main), timeout=60).diagnostics) == 1
    assert len(fpp.parse([str(main), str(lib)], timeout=60)) == 2
    with pytest.raises(OSError):
        fpp.parse(str(tmp_path / "none.fpp"), timeout=60)
    with pytest.raises(ValueError):
        fpp.parse(timeout=60)


@pytest.mark.parametrize("name, value, error", [
    ("memory_limit", "x", TypeError),
    ("memory_limit", None, TypeError),
    ("memory_limit", 1.5, TypeError),
    ("memory_limit", True, TypeError),
    ("memory_limit", 2**70, ValueError),
    ("memory_limit", 1, ValueError),
    ("memory_limit", -1, ValueError),
    ("timeout", float("nan"), ValueError),
    ("timeout", float("inf"), ValueError),
    ("timeout", -1, ValueError),
    ("timeout", "1", TypeError),
    ("timeout", None, TypeError),
    ("uri", "\ud800", ValueError),
    ("uri", 5, TypeError),
    ("source", "\ud800", ValueError),
    ("source", b"x", TypeError),
    ("imports", ["\ud800"], ValueError),
    ("imports", 5, ValueError),
])
def test_isolated_arguments_are_checked_in_this_process(name, value, error, monkeypatch):
    import subprocess

    import fpp.isolated

    def no_child(*args, **kwargs):
        raise AssertionError("a child process was started")

    monkeypatch.setattr(subprocess, "run", no_child)
    arguments = {"source": "module M {}\n", name: value}
    with pytest.raises(error, match=name if error is ValueError and name != "imports" else None):
        fpp.isolated.diagnostics(**arguments)
    with pytest.raises((TypeError, ValueError)):
        fpp.isolated.diagnostics(5)
    with pytest.raises((TypeError, ValueError)):
        fpp.isolated.diagnostics(["\ud800"])


def test_repr_of_a_huge_integer_does_not_format_it():
    # 2**(2**24): five million digits, seconds to format
    squares = "".join(f"constant p{i + 1} = p{i} * p{i}\n" for i in range(24))
    model = fpp.analyze(source="constant p0 = 2\n" + squares + "constant s = { a = p24 }\n")
    assert model.diagnostics == []
    start = time.process_time()
    texts = [repr(value) for value in model.analysis.value_map.values()]
    assert time.process_time() - start < 2
    assert "<Value.Integer ...>" in texts and "<Value.AnonStruct ...>" in texts
    assert "<Value.Integer 65536>" in texts


def test_a_method_on_a_shared_value_too_large_to_visit_is_refused():
    """Thirty constants that each name the last twice are a value of 2^30
    members: its methods are refused, not run until the memory is used up."""
    lines = ["constant c0 = { x = 1, y = 2 }"]
    lines += [f"constant c{i} = {{ x = c{i - 1}, y = c{i - 1} }}" for i in range(1, 31)]
    lines += ["constant small = { x = 1 }"]
    model = fpp.analyze(source="\n".join(lines) + "\n")
    start = time.process_time()
    values = list(model.analysis.value_map.values())
    refused = 0
    for value in values:
        assert len(repr(value)) < 5000
        try:
            value.type, value.truncate, value.is_zero
        except ValueError as error:
            assert "more than 65536 parts" in str(error)
            refused += 1
    # c0 to c14 have fewer than 2^16 members, c15 to c30 more
    assert 16 <= refused <= len(values) - 15
    assert time.process_time() - start < 10


def test_the_elements_of_a_huge_array_default_are_not_listed():
    model = fpp.analyze(source="array A = [2147483647] U8\n")
    array = next(t for t in model.analysis.type_map.values() if "array A" in repr(t))
    default = array.default_value.anon_array
    assert default.len == 2147483647
    assert default.get(2147483646) is not None and default.repeated_element is not None
    with pytest.raises(ValueError, match="more than 65536 elements"):
        default.elements


def test_a_type_or_value_too_large_to_visit_is_not_passed_to_a_method():
    lines = ["constant c0 = { x = 1, y = 2 }"]
    lines += [f"constant c{i} = {{ x = c{i - 1}, y = c{i - 1} }}" for i in range(1, 31)]
    model = fpp.analyze(source="\n".join(lines) + "\n")
    values = list(model.analysis.value_map.values())
    small = next(value for value in values if isinstance(value, fpp.Value.Integer))
    refused = 0
    for value in values:
        try:
            value.type
        except ValueError:
            refused += 1
            with pytest.raises(ValueError, match="an argument of more than 65536 parts"):
                small.add(value)
    assert refused >= 16
    assert small.add(small) is not None


def test_the_text_of_a_refused_conversion_is_bounded():
    lines = [f"array A{i} = [1] A{i + 1}" for i in range(24)] + ["array A24 = [1] U32"]
    types = list(fpp.analyze(source="\n".join(lines) + "\n").analysis.type_map.values())
    array = next(ty for ty in types if isinstance(ty, fpp.Type.Array))
    integer = next(ty for ty in types if isinstance(ty, fpp.Type.Integer))
    with pytest.raises(ValueError) as refused:
        array.convert(integer)
    assert len(str(refused.value)) <= 4096 + 3


def test_arithmetic_on_an_integer_too_long_is_refused():
    lines = ["constant a = 2"] + [f"constant p{i} = p{i - 1} * p{i - 1}".replace("p-1", "a") for i in range(24)]
    values = list(fpp.analyze(source="\n".join(lines) + "\n").analysis.value_map.values())
    small = values[0]
    refused = 0
    for value in values:
        try:
            small.add(value)
            value.add(small)
        except ValueError as error:
            assert "more than 65536 parts" in str(error)
            refused += 1
    # 2^(2^i) is of 2^i bits: those from 2^20 bits on are refused
    assert 0 < refused < len(values)


LONG_STRINGS = """
import fpp, resource, sys
peak = lambda: resource.getrusage(resource.RUSAGE_SELF).ru_maxrss * (1 if sys.platform == "darwin" else 1024)
before = peak()
lines = ['constant c0 = "aaaaaaaa"'] + [f"constant c{i} = c{i - 1} + c{i - 1}" for i in range(1, 28)]
lines += [f'constant d{i} = c27 + "{i}"' for i in range(20)]
lines += ['constant s = { x = d0 }']
values = list(fpp.analyze(source="\\n".join(lines) + "\\n").analysis.value_map.values())
refused, longest = 0, 0
for value in values:
    assert len(repr(value)) <= 4096 + 64 and len(str(value)) <= 4096 + 3
    hash(value)
    try:
        value.type, value.is_zero, value.truncate, values[0].add(value), value.add(values[0])
        longest = max(longest, len(value.value))
    except (AttributeError, TypeError):
        pass
    except ValueError as error:
        assert "more than 65536" in str(error), error
        refused += 1
# c0 to c12 are of fewer than 2^16 bytes, c13 to c27, d0 to d19 and s are not
assert 15 + 20 + 1 <= refused < len(values), refused
assert peak() - before < 512 << 20, peak() - before
assert longest == 32768, longest
"""


def test_the_text_of_a_string_too_long_is_not_written_out():
    """The analysis keeps `c = b + b` as its operands. Twenty strings of a
    gigabyte each are not written out, which would end the interpreter."""
    ran = subprocess.run([sys.executable, "-c", LONG_STRINGS], capture_output=True, text=True, timeout=120)
    assert ran.returncode == 0, ran.stderr[-2000:]


DEEP_STRUCTS = """
import fpp
n = 20_000
source = "".join(f"struct S{i} {{ x: S{i + 1} }}\\n" for i in range(n)) + f"struct S{n} {{ x: U32 }}\\n"
types = list(fpp.analyze(source=source).analysis.type_map.values())
some = types[:4] + types[-4:]
for this in some:
    for other in some:
        try:
            this.common_type(other), this.is_convertible_to(other)
            this.default_value, this.serialized_size
        except ValueError:
            pass
"""


def test_a_method_on_deeply_nested_structs_has_the_stack_it_needs():
    """`common_type` recurses once per level: on the stack of the interpreter,
    structs nested 4,000 deep ended it with a segmentation fault."""
    done = subprocess.run([sys.executable, "-c", DEEP_STRUCTS], capture_output=True, text=True)
    assert done.returncode == 0, done.stderr


@pytest.mark.parametrize("shape", ["struct-value", "array-value"])
def test_a_value_nested_deeper_than_the_bound_is_refused(shape):
    """On a thread with a stack of 64 KiB, as the walk"""
    child = subprocess.run(
        [sys.executable, DEEP_WALK, shape, "200000", str(64 << 10)],
        capture_output=True, text=True, timeout=120,
    )
    assert child.returncode == 0, child.stderr
    assert "RecursionError: the input is nested or chained deeper than 100000 levels" in child.stderr
    assert "diagnostics" not in child.stdout


DEEP_WALK = os.path.join(os.path.dirname(__file__), "deep_walk.py")
DEEP_SHAPES = ["struct-value", "array-value", "alias-chain", "struct-chain", "array-chain", "every-kind"]


def deep_walk(shape, levels):
    """Runs deep_walk.py on a thread with a stack of 64 KiB, in a process of
    its own that is ended with all it started when it takes too long"""
    child = subprocess.Popen(
        [sys.executable, DEEP_WALK, shape, str(levels), str(64 << 10)],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, start_new_session=True,
    )
    try:
        out, err = child.communicate(timeout=600)
    except subprocess.TimeoutExpired:
        os.killpg(child.pid, signal.SIGKILL)
        out, err = child.communicate()
        pytest.fail(f"deep_walk.py {shape} {levels} did not end:\n{out}\n{err}")
    assert child.returncode == 0, f"status {child.returncode}:\n{out}\n{err}"
    lines = out.splitlines()
    assert lines[-1] == "done", out
    return lines[-3].split()[1:]


#: Values nest as deep as the bound of the bindings allows
#: (docs/depth-bound.md); chains of definitions are not nesting
DEEP_LEVELS = [(shape, 3_000) for shape in DEEP_SHAPES] + [
    (shape, 99_000 if shape.endswith("-value") else 200_000) for shape in DEEP_SHAPES
]


@pytest.mark.parametrize("shape,levels", DEEP_LEVELS, ids=[f"{s}-{n}" for s, n in DEEP_LEVELS])
def test_every_method_of_every_class_on_a_deep_model(shape, levels):
    if (shape, levels) == ("array-value", 99_000):
        # The analysis converts a nested array value in quadratic time
        # (fpp-check takes 160 s for 40,000 levels; the reference takes 62 s
        # for 2,500: HISTORY.md, unit F), so this does not end
        pytest.skip("analysis of nested array values is quadratic")
    classes = deep_walk(shape, levels)
    if shape == "every-kind":
        # The walk is over what the model gives, so it is checked against
        # what the bindings declare: every kind of type and of value
        for base in (fpp.Type, fpp.Value):
            kinds = {
                kind.__qualname__ for kind in vars(base).values()
                if isinstance(kind, type) and issubclass(kind, base)
            }
            assert len(kinds) >= 10
            assert kinds <= set(classes), kinds - set(classes)


def own_process(script, within=120, errors=False):
    """Runs `script` in an interpreter of its own and returns what it printed
    (with `errors`, also what it wrote to the standard error)."""
    done = subprocess.run([sys.executable, "-W", "ignore", "-c", script], capture_output=True, text=True, timeout=within)
    assert done.returncode == 0, done.stdout + done.stderr
    return done.stdout + (done.stderr if errors else "")


FORKS = """
import faulthandler, os, signal, sys, threading, time
# A child that analyses in a process that has not analysed before
if len(sys.argv) > 1:
    pid = os.fork()
    if pid == 0:
        faulthandler.enable()
        faulthandler.register(signal.SIGTRAP, chain=True)
        import fpp
        fpp.analyze(source="constant a = 1\\n")
        os._exit(0)
    print("first", os.waitpid(pid, 0)[1])
    sys.exit(0)
import fpp
model = fpp.analyze(source="constant a = 1\\n")

def child(work):
    pid = os.fork()
    if pid == 0:
        try:
            faulthandler.enable()
            faulthandler.register(signal.SIGTRAP, chain=True)
            work()
            os._exit(0)
        except BaseException as error:
            print("child:", type(error).__name__, error, flush=True)
            os._exit(1)
    for _ in range(600):
        done, status = os.waitpid(pid, os.WNOHANG)
        if done:
            return status
        time.sleep(0.05)
    os.kill(pid, signal.SIGKILL)
    os.waitpid(pid, 0)
    return "hangs"

def use():
    repr(model)
    assert fpp.analyze(source="constant b = 2\\n").diagnostics == []

# A child that does nothing, one that reads the model of its parent, one
# that analyses
print("nothing", {child(lambda: None) for _ in range(3)})
print("reads", {child(lambda: repr(model)) for _ in range(3)})
def thread():
    thread = threading.Thread(target=lambda: None)
    thread.start()
    thread.join()
print("starts a thread", {child(thread) for _ in range(3)})
print("analyses", {child(lambda: fpp.analyze(source="constant b = 2\\n")) for _ in range(3)})
# A child uses the model of its parent and analyses anew
print({child(use) for _ in range(10)})
# ... also when another thread of the parent is compiling at the fork
stop = False
def spin():
    while not stop:
        fpp.analyze(source="constant c = 3\\n")
thread = threading.Thread(target=spin)
thread.start()
try:
    print({child(use) for _ in range(30)})
finally:
    stop = True
    thread.join()
# ... and a call with a time limit, which starts a process of its own
print({child(lambda: fpp.analyze(source="constant d = 4\\n", timeout=30))})
# The parent is not affected
use()
print("parent serves")
"""


@pytest.mark.skipif(not hasattr(os, "fork"), reason="no fork")
def test_a_forked_child_can_use_the_package():
    lines = own_process(FORKS).splitlines()
    assert lines[-1] == "parent serves" and "hangs" not in " ".join(lines), lines
    first = subprocess.run([sys.executable, "-c", FORKS, "first"], capture_output=True, text=True, timeout=120)
    assert first.stdout == "first 0\n", first.stdout + first.stderr
    if lines[:7] != ["nothing {0}", "reads {0}", "starts a thread {0}", "analyses {0}", "{0}", "{0}", "{0}"]:
        # With what the children wrote to the standard error
        pytest.fail(own_process(FORKS, errors=True))


SUBINTERPRETERS = """
import sys, fpp
try:
    import _interpreters as interpreters
except ImportError:
    import _xxsubinterpreters as interpreters
interpreter = interpreters.create()
try:
    failed = interpreters.run_string(interpreter, "import fpp\\nfpp.analyze(source='constant a = 1\\\\n')")
    print("refused" if failed else "ran")
except Exception as error:
    print("refused" if "subinterpreter" in str(error) else f"failed: {error}")
interpreters.destroy(interpreter)
# The interpreter that loaded the package first is not affected
print(fpp.analyze(source="constant a = 1\\n").diagnostics)
"""


@pytest.mark.skipif(sys.version_info < (3, 12), reason="no module for subinterpreters")
def test_a_subinterpreter_is_refused_or_served():
    """PyO3 refuses a second interpreter with an ImportError; nothing crashes."""
    first, second = own_process(SUBINTERPRETERS).splitlines()
    assert first in ("refused", "ran"), first
    assert second == "[]"


def test_a_long_source_line_is_cut_in_the_text_of_a_diagnostic(tmp_path):
    """Ninth review of unit F, finding 5: the text of a diagnostic on a line
    of 3,000 brackets is a few hundred characters and names the column of
    the file."""
    path = tmp_path / "long.fpp"
    path.write_text("constant a = " + "[" * 3000 + "\n")
    (diagnostic,) = fpp.analyze(str(path)).diagnostics
    text = str(diagnostic)
    assert ":1:3013" in text
    assert "| ...[[[" in text
    assert len(text) < 600 + len(str(path))


def test_an_import_chain_beyond_its_bound_is_refused_in_either_order_of_the_definitions(tmp_path):
    # The length of the chain is counted, not the recursion that follows it:
    # with the last topology first, every import is already resolved
    links = 6001
    lines = ["topology T%d { import T%d }\n" % (i, i + 1) for i in range(links)]
    lines.append("topology T%d {}\n" % links)
    for name, order in (("forward", lines), ("backward", lines[::-1])):
        path = tmp_path / (name + ".fpp")
        path.write_text("".join(order))
        with pytest.raises(RecursionError, match="imports longer than 6000 links"):
            fpp.analyze(str(path))


READ_A_MODEL = {
    "ast": lambda model: list(model.ast),
    "members": lambda model: [unit.members[0].children for unit in model.ast],
    "visitor": lambda model: fpp.AstVisitor().visit(model),
    "analysis": lambda model: (model.analysis.component_map, model.lookup("M.C"), model.diagnostics),
}
SMALL = "module M {\n  constant a = 1\n  passive component C {}\n  instance c: C base id 0x100\n}\n"


@pytest.mark.parametrize("read", READ_A_MODEL)
def test_a_model_is_freed_with_its_last_reference(read):
    """A model and the wrappers of its nodes kept each other alive for good
    (flush-out review of the editor unit, finding 4.F2)"""
    model = fpp.analyze(source=SMALL)
    # Held, so that the wrappers are alive when the model loses its name
    held = READ_A_MODEL[read](model)
    alive = weakref.ref(model)
    del model
    del held
    assert alive() is None


@pytest.mark.parametrize("read", ["units", "members", "visitor"])
def test_a_syntax_tree_is_freed_with_its_last_reference(read):
    tree = fpp.parse(source=SMALL)
    unit = tree.units[0]
    held = {
        "units": lambda tree, unit: None,
        "members": lambda tree, unit: unit.members[0].children,
        "visitor": lambda tree, unit: fpp.AstVisitor().visit(tree),
    }[read](tree, unit)
    alive = [weakref.ref(tree), weakref.ref(unit), weakref.ref(unit.members[0])]
    del tree, unit, held
    assert [reference() for reference in alive] == [None] * 3


def test_a_node_keeps_its_model_alive():
    node = fpp.analyze(source=SMALL).ast[0].members[0]
    assert node.name == "M" and node.definition is None
    assert [type(member).__name__ for member in node.members][:2] == ["DefConstant", "DefComponent"]
    # The one wrapper of each node while it is alive
    first = node.members[0]
    assert node.members[0] is first and node.children[0] is first


MODELS_IN_A_LOOP = """
import fpp, sys
source = "module M {\\n" + "".join(f"  constant c{i} = {i}\\n" for i in range(300)) + "}\\n"
resident = lambda: int(open("/proc/self/statm").read().split()[1]) * 4096
def read(times):
    for _ in range(times):
        fpp.AstVisitor().visit(fpp.analyze(source=source))
read(50)
before = resident()
read(200)
print(resident() - before)
"""


@pytest.mark.skipif(not os.path.exists("/proc/self/statm"), reason="no /proc")
def test_models_read_in_a_loop_do_not_add_up():
    """Each of the 200 models that stayed was 846 kB: 165 MB together"""
    ran = subprocess.run([sys.executable, "-c", MODELS_IN_A_LOOP], capture_output=True, text=True)
    assert ran.returncode == 0, ran.stderr
    assert int(ran.stdout) < 32 << 20


class _PathOf:
    def __init__(self, path):
        self.path = path

    def __fspath__(self):
        return self.path


def test_a_path_is_a_str_or_a_path_like(tmp_path):
    """Finding 4.F8"""
    model, used = tmp_path / "m.fpp", tmp_path / "used.fpp"
    model.write_text("constant a = b\n")
    used.write_text("constant b = 1\n")
    for paths in [str(model), model, [model], (str(model),), [_PathOf(str(model))]]:
        for imports in [str(used), used, [used]]:
            result = fpp.analyze(paths, imports=imports)
            assert not result.has_errors
            assert [unit.uri for unit in result.ast] == [str(model), str(used)]
    assert fpp.parse(model).units[0].uri == str(model)
    assert fpp.parse(iter([model])).units[0].uri == str(model)
    assert fpp.analyze(model, imports=[used], timeout=60).ast[0].uri == str(model)
    assert fpp.isolated.diagnostics(model, imports=[used]) == []


@pytest.mark.parametrize("call", [fpp.parse, fpp.analyze, fpp.isolated.diagnostics])
@pytest.mark.parametrize("path", [b"m.fpp", [b"m.fpp"], _PathOf(b"m.fpp"), [_PathOf(b"m.fpp")]])
def test_a_path_of_bytes_is_refused_by_name(call, path):
    with pytest.raises(TypeError, match="must be a str.* not bytes"):
        call(path)


def test_a_path_of_another_type_is_refused_by_name():
    with pytest.raises(TypeError, match="not int"):
        fpp.parse([7])
    with pytest.raises(ValueError, match="os.PathLike"):
        fpp.parse(7)
