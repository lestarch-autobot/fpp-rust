"""Calls every method of every class of the bindings on deeply nested models.

Run by `test_robustness.py` in a process of its own, since what it looks for
ends the interpreter: `deep_walk.py SHAPE LEVELS STACK_BYTES`. The methods are
not listed here: they are those that `dir()` gives for each object that is
reached from the model, so a new class or method is covered when it is added.
Prints the classes it reached and `walked CLASSES METHODS CALLS` when every call has returned or raised.
"""

import faulthandler
import gc
import sys
import threading

import fpp

SHAPES = {
    # An anonymous struct value, and its anonymous struct type
    "struct-value": lambda n: "constant a = " + "{ x = " * n + "1" + " }" * n + "\n",
    # An anonymous array value, and its anonymous array type
    "array-value": lambda n: "constant a = " + "[ " * n + "1" + " ]" * n + "\n",
    # Chains of definitions, each of the one before
    "alias-chain": lambda n: "type A0 = U32\n"
    + "".join(f"type A{i} = A{i - 1}\n" for i in range(1, n)),
    "struct-chain": lambda n: "struct S0 { x: U32 }\n"
    + "".join(f"struct S{i} {{ x: S{i - 1} }}\n" for i in range(1, n)),
    "array-chain": lambda n: "array A0 = [1] U32\n"
    + "".join(f"array A{i} = [1] A{i - 1}\n" for i in range(1, n)),
    # A chain of struct types with a member of every kind of type, so their
    # default values hold every kind of value
    "every-kind": lambda n: "type FwSizeStoreType = U16\ntype T\nenum E { A, B }\ntype L = S0\narray R = [2] S0\n"
    "vector V = <2> S0 default < { } >\ntype G = U8 in [1, 2]\n"
    "struct S0 { u: U32, f: F64, b: bool, s: string size 8, t: T, e: E }\n"
    + "".join(
        f"struct S{i} {{ x: S{i - 1}, a: [2] S{i - 1}, l: L, r: R, t: T, v: V, g: G }}\n"
        for i in range(1, n)
    )
    + "constant c = { i = 1, f = 2.0, s = \"s\", b = true, e = E.A, a = [ 1, 2 ], v = < 1 > }\n",
}

#: The objects of one class that are walked: the walk is over classes and
#: methods, not over the model
PER_CLASS = 4


def public(obj):
    return [name for name in dir(type(obj)) if not name.startswith("_")]


def is_model(obj):
    return type(obj).__module__.split(".")[0] == "fpp"


def results(value):
    """The objects of the bindings in what a call returned"""
    if is_model(value):
        yield value
    elif isinstance(value, dict):
        items = list(value.items())
        for key, item in items[:PER_CLASS] + items[-PER_CLASS:]:
            yield from results(key)
            yield from results(item)
    elif isinstance(value, (list, tuple, set, frozenset)):
        items = list(value)
        for item in items[:PER_CLASS] + items[-PER_CLASS:]:
            yield from results(item)


def walk(model, panics=None):
    """With `panics`, a panic of the bindings does not end the walk: its
    message is added to that list"""
    seen = {}  # class -> objects
    order = []
    called = set()
    calls = 0

    def reach(value):
        for obj in results(value):
            mine = seen.setdefault(type(obj), [])
            if len(mine) < PER_CLASS and not any(obj is other for other in mine):
                mine.append(obj)
                order.append(obj)

    def attempt(call):
        nonlocal calls
        calls += 1
        try:
            reach(call())
            return None
        except TypeError as error:
            return error
        except Exception:
            return None
        except BaseException as error:
            if panics is None or type(error).__name__ != "PanicException":
                raise
            panics.append(str(error))
            return None

    reach(model)
    reach(model.analysis)
    at = 0
    while at < len(order):
        obj = order[at]
        at += 1
        for unary in (repr, str, hash, bool, len, iter, lambda o: list(o), lambda o: o == o):
            attempt(lambda: unary(obj))
        for name in public(obj):
            called.add((type(obj).__name__, name))
            got = []
            if attempt(lambda: got.append(getattr(obj, name)) or got[0]) or not got:
                continue
            method = got[0]
            if not callable(method):
                continue
            if attempt(method) is None:
                continue
            # It takes arguments: every object of a class that it may accept
            for others in list(seen.values()):
                for other in others[:2]:
                    attempt(lambda: method(other))
                    attempt(lambda: method(other, other))
        for others in list(seen.values()):
            for other in others[:2]:
                for binary in (
                    lambda a, b: a == b,
                    lambda a, b: a != b,
                    lambda a, b: a < b,
                    lambda a, b: a + b,
                    lambda a, b: a in b,
                ):
                    attempt(lambda: binary(obj, other))
    defects = equality_defects([obj for objects in seen.values() for obj in objects])
    assert not defects, defects
    return sorted(cls.__qualname__ for cls in seen), len(called), calls


def equality_defects(objects):
    """What is wrong with `==` and `hash` of these objects: `==` is
    reflexive, and objects that are equal hash alike (seventh review,
    finding 8). A class that compares or hashes with an error is left out."""
    defects = []

    def tried(call):
        try:
            return call()
        except Exception:
            return None

    for obj in objects:
        name = type(obj).__qualname__
        if tried(lambda: obj == obj) is False or tried(lambda: obj != obj) is True:
            defects.append(f"{name}: not equal to itself")
        if tried(lambda: hash(obj) == hash(obj)) is False:
            defects.append(f"{name}: two hashes")
    for obj in objects:
        for other in objects:
            if tried(lambda: obj == other) is True:
                if tried(lambda: other == obj) is not True:
                    defects.append(f"{type(obj).__qualname__}: == is not symmetric")
                if tried(lambda: hash(obj) == hash(other)) is False:
                    defects.append(f"{type(obj).__qualname__}: equal, hashes differ")
    return sorted(set(defects))


def main():
    shape, levels = sys.argv[1], int(sys.argv[2])
    model = fpp.analyze(source=SHAPES[shape](levels))
    print("diagnostics", len(model.diagnostics), flush=True)
    classes, methods, calls = walk(model)
    del model
    gc.collect()
    print("classes", *classes, flush=True)
    print("walked", len(classes), methods, calls, flush=True)


if __name__ == "__main__":
    faulthandler.enable()
    stack = int(sys.argv[3])
    if stack:
        # The smallest stack the system gives that is at least the one asked
        # for (Linux on aarch64 gives no less than 128 KiB)
        while True:
            try:
                threading.stack_size(stack)
                break
            except ValueError:
                stack *= 2
        print("stack", stack, flush=True)
        thread = threading.Thread(target=main)
        thread.start()
        thread.join()
    else:
        main()
    print("done", flush=True)
