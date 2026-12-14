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

#: The address space (MiB) and the time (seconds) of a process, which takes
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
