"""Every method of the bindings on models in which a number that the user
writes is very large (ninth review of unit B, findings 1 and 2: a call
that hashed an array of 2^31-1 elements ended the interpreter).

The models are those of `scripts/model-sizes.py` (`tests/model-sizes`):
every size, identifier and index of a base model at 0, 1, 2^16, 2^31-1 and
at the bounds of the integer types. Each is swept as the corpus is
(`test_binding_sweep.py`), in a process with a limit of address space and
of time: a call whose memory or time follows the number fails here by the
name of its model, whether it raises `MemoryError`, is ended by a signal or
does not end.
"""

import os

import pytest

from .test_binding_sweep import Panics, bounded_sweep, corpus

#: The address space (MiB) and the processor time (seconds) of a process, which takes
#: `MODELS` models: the sweep of the base model takes 75 MiB and 4 s, and
#: 16 s with an array of 2^31-1 arrays (a hash of it is 2^31-1 steps)
MEMORY, SECONDS, MODELS = 1024, 300, 6

#: The values of every number that are swept, with the largest one that
#: `fpp-check` accepts (`accepted.txt`): the other values of the models are
#: bounds of integer types at which the model is refused
VALUES = {0, 1, 2**16, 2**31 - 1}


def models():
    groups = corpus(tops=("tests/model-sizes",), every=1)
    if not groups:
        return []
    with open(os.path.join(os.path.dirname(groups[0][1][0]), "accepted.txt")) as listed:
        largest = dict(line.split() for line in listed)
    assert len(largest) > 40, largest
    out = []
    for name, paths in groups:
        number, _, value = os.path.basename(name)[:-4].rpartition("_")
        if number not in largest or int(value) in VALUES or value == largest[number]:
            out.append([name, paths])
    return out


def test_no_number_of_a_model_decides_the_memory_or_the_time_of_a_method():
    groups = models()
    if not groups:
        pytest.skip("the tests run without the models of the repository")
    assert len(groups) > 180, len(groups)
    results, failures = bounded_sweep(groups, memory=MEMORY, seconds=SECONDS, per_process=MODELS)
    assert not failures, "\n".join(failures)
    assert len(results) == len(groups)
    refused = [r for r in results.values() if "refused" in r]
    assert not refused, refused[:5]
    panics = Panics(p for r in results.values() for p in r["panics"])
    assert not panics, panics.report()
    # The models are swept, not refused at the first number: most are valid
    assert sum(not r["errors"] for r in results.values()) > len(groups) // 2


HASHED = (
    "module Fw {\n  port Cmd\n  port CmdReg\n  port CmdResponse\n  port PrmGet\n  port PrmSet\n}\n"
    "array A = [2147483647] U8\nport P\npassive component C {\n  param p: A\n"
    "  command recv port cmdIn\n  command reg port cmdRegOut\n  command resp port cmdResponseOut\n"
    "  param get port prmGet\n  param set port prmSet\n  output port o: [8] P\n"
    "  sync input port i: [8] P\n  match o with i\n}\n"
    + "".join(f"instance c{k}: C base id {0x1000 * (k + 1)}\n" for k in range(6))
    + "topology T {\n"
    + "".join(f"  instance c{k}\n" for k in range(6))
    + "  connections X {\n"
    + "".join(f"    c0.o -> c{k}.i\n    c{k}.o -> c0.i\n" for k in range(1, 6))
    + "  }\n}\n"
)


def test_the_analysis_does_not_wait_for_the_hash_of_a_filled_array():
    # The order of the six instances of the matched port is by their
    # hashes, which hold the default value of `A`: 2^31 - 1 equal elements,
    # one step each. It matters only when two connections are unmatched, so
    # a valid model does not wait for it (docs/MODEL-SIZES.md)
    import time

    import fpp

    # Against the same model with an array of two elements, the least
    # processor time of three runs each: milliseconds both, where the hash
    # of 2^31 - 1 elements takes seconds. No bound in seconds: a loaded or
    # slow machine lengthens both alike
    def least(source):
        times = []
        for _ in range(3):
            start = time.process_time()
            model = fpp.analyze(source=source)
            times.append(time.process_time() - start)
            assert not model.has_errors, [d.message for d in model.diagnostics]
        return min(times)

    assert "2147483647" in HASHED
    small = least(HASHED.replace("2147483647", "2"))
    taken = least(HASHED)
    assert taken < 40 * small + 0.05, f"the analysis took {taken:.3f} s, with two elements {small:.3f} s"


def test_the_first_of_several_missing_connections_is_exact():
    # Three unmatched connections: the bindings hash every element, as
    # fpp-check does, and name the connection that it names (c0.o -> c1.i,
    # the same at every size: fpp_lsp_server/tests/error_budget.rs)
    import fpp

    for size in (65_535, 65_536, 65_537, 1 << 20):
        text = HASHED.replace("2147483647", str(size))
        for k in (1, 3, 4):
            text = text.replace(f"    c{k}.o -> c0.i\n", "")
        model = fpp.analyze(source=text)
        found = [d.message for d in model.diagnostics]
        assert found == ["no match for this connection"], found
