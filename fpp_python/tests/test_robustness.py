"""The bounds of `fpp.parse` and `fpp.analyze` on hostile input (fifth review
of unit F, findings 1, 2, 5 and 6): no path blocks, no input is read without
a limit, the diagnostics of a large file do not copy it, and a call that
takes long can be given up."""

import os
import signal
import sys
import threading
import time

import pytest

import fpp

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
    # 100,000 diagnostics on one line of 200 KB: a copy of the line in each
    # would be 20 GB
    resource = pytest.importorskip("resource")
    tree = fpp.parse(source=";;" * 100_000)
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
    timer = threading.Timer(0.05, lambda: signal.pthread_kill(main, signal.SIGINT))
    timer.start()
    try:
        with pytest.raises(KeyboardInterrupt):
            fpp.analyze(source=SLOW)
    finally:
        timer.cancel()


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
