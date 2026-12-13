"""Calls every method of every class of the bindings with every kind of
argument its signature takes, on valid and erroneous models, and fails when
a call panics (eighth review of unit B, finding 1: `Analysis.expansion_at`).

Nothing is listed here but the models. The classes, methods and parameter
types are read from the generated stubs (`fpp/__init__.pyi`, `fpp/ast.pyi`)
and from `dir()` of each object, so a method added to the bindings is called
without a change here, and a parameter type this file cannot make a value
for fails the test. The arguments of a parameter are the objects of that
type that the models give: for `ast.AstNode` one node of every class of
node, for `Symbol.Variant` one symbol of every kind, and so on.
"""

import ast as pyast
import itertools
import os

import fpp
import pytest

#: A model with a definition and a specifier of every kind
VALID = r'''
type FwSizeStoreType = U16
type FwOpcodeType = U32
type FwChanIdType = U32
type FwEventIdType = U32
type FwPrmIdType = U32
type FwDpIdType = U32
type FwTlmPacketizeIdType = U16
type FwPacketDescriptorType = U16
type FwIdType = U32
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
type FwDpPriorityType = U32
type FwSizeType = U64
type FwQueuePriorityType = U32
type FwSignedSizeType = I64
type FwEnumStoreType = I32
type FwTaskPriorityType = U32
type FwIndexType = I16
type FwAssertArgType = I32
type FwTraceIdType = U32
constant FW_FIXED_LENGTH_STRING_SIZE = 256
constant FW_OBJ_SIMPLE_REG_BUFF_SIZE = 255
constant FW_QUEUE_SIMPLE_QUEUE_ENTRIES = 16
constant FW_ASSERT_COUNT_MAX = 10
constant FW_CONTEXT_DONT_CARE = 0xFF
constant FW_SERIALIZE_TRUE_VALUE = 0xFF
constant FW_SERIALIZE_FALSE_VALUE = 0x00
module Fw {
  port Cmd
  port CmdReg
  port CmdResponse
  port Log
  port LogText
  port Time
  port Tlm
  port PrmGet
  port PrmSet
  port DpRequest
  port DpResponse
  port DpSend
  port DpGet
  enum DpState { UNTRANSMITTED, PARTIAL, TRANSMITTED }
  enum SerialStatus { OK }
  enum DeserialStatus { OK }
  enum Enabled { DISABLED, ENABLED }
  enum ParamValid { INVALID, VALID }
  enum CmdResponse { OK }
  enum Wait { WAIT, NO_WAIT }
  enum Success { FAILURE, SUCCESS }
  enum TlmValid { INVALID, VALID }
  enum Active { ACTIVE, INACTIVE }
  struct TimeValue { seconds: U32 }
  struct TimeIntervalValue { seconds: U32 }
  module DpCfg { enum ProcType { A } }
}
@ An annotated module
module M {
  constant c = 1 + 2 * (3 - 1) @< after
  constant s = "x"
  constant b = true
  constant neg = -(1)
  constant sz = sizeof(U32)
  type Bo = bool
  constant f = 1.5
  constant a = [ 1, 2 ]
  constant t = { x = 1, y = [ 2.0, 3.0 ] }
  constant d = t.x + a[0]
  enum E : U8 { A = 1, B = 2 } default A
  array R = [3] E default [ E.A, E.A, E.B ] format "{}"
  struct S { x: R, s: string size 4, @ member
    y: [2] F32 format "{.2f}" } default { s = "ab" }
  type T
  type L = S
  type Str = string size c
  port P(a: U32, ref b: S, c: string) -> U32
  port Q
  interface I { sync input port i: P
    output port o: Q }
  state machine External
  state machine SM {
    action act: U32
    action bare
    guard g: U32
    guard h
    signal sig: U32
    signal quiet
    choice Ch { if g do { act } enter T else enter S }
    initial do { bare } enter S
    state S {
      entry do { bare }
      exit do { bare }
      on sig if g do { act } enter Ch
      on quiet do { bare }
      state Inner { on quiet enter InCh }
      choice InCh { if h enter Inner else enter T }
      initial enter Inner
    }
    state T { on quiet enter S
      on sig do { act } }
  }
  active component C {
    import I
    async input port ai: Q priority 3 drop
    guarded input port gi: [2] Q
    output port oo: [2] P
    match oo with gi
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    event port eventOut
    text event port textEventOut
    time get port timeGetOut
    telemetry port tlmOut
    param get port prmGetOut
    param set port prmSetOut
    product request port productRequestOut
    async product recv port productRecvIn
    product send port productSendOut
    product get port productGetOut
    internal port ip(a: U32) priority 1 assert
    async command CMD(a: U32, s: string size 8) opcode 0x10 priority 2 block
    sync command SC
    guarded command GC
    sync input port ser: serial
    event Ev(a: U32) severity activity high id 2 format "{}" throttle 3
    event Ev3(a: U32, b: F32, c: U8, d: F64, e: F32, f: U16, g: U8) severity activity low format "a {x} {.3e} {c} {g} {.1f} {o} {d}%"
    event Ev2 severity warning low format "x" throttle 2 every {seconds=1}
    telemetry Ch1: U32 id 1 update on change format "{}" low { red -1, yellow 0 } high { orange 5 }
    telemetry Ch2: S
    param Prm: U32 default 1 id 3 set opcode 0x20 save opcode 0x21
    external param Xp: F32
    product record Rec: U32 id 1
    product record Arr: S array
    product container Cont id 2 default priority 5
    state machine instance sm: SM priority 1 hook
    state machine instance ext: External
    constant local = 4
    enum LE { X }
    array LA = [2] LE
    struct LS { x: U8 }
    type LT
    type LL = LA
    state machine Local { initial enter S
      state S }
    state machine instance loc: Local
  }
  passive component Pas { sync input port i: [4] P
    output port o: [4] P
    output port q: [2] Q }
  queued component Qd { async input port q: Q }
  instance c: C base id 0x100 queue size 10 stack size 1024 priority 3 cpu 1 \
    { phase 0 """
      code
      """ }
  passive component TimeSrc { sync input port t: Fw.Time }
  instance ts: TimeSrc base id 0x700
  instance p: Pas base id 0x400
  instance p2: Pas base id 0x500
  instance qd: Qd base id 0x600 type "X" at "qd.hpp" queue size 4
  topology Sub { instance p2
    port ext = p2.i }
  deployment topology Top {
    import Sub
    instance c
    instance p
    instance qd
    instance ts
    connections K { p.o[0] -> p.i[1]
      p.o[1] -> p.i[0]
      unmatched p.q[1] -> c.gi[1]
      c.oo[0] -> p.i[2]
      p.q[0] -> c.gi[0]
      p.o[2] -> Sub.ext }
    time connections instance ts
    telemetry packets Pk {
      packet One id 0 group 0 { c.Ch1 }
      packet Two group 1 { c.Ch2 }
    } omit { }
  }
  system Sys: Top
  dictionary constant dc = 1
  dictionary type DT = U8
}
module template Tpl(constant N: U32, type Ty, instance In: M.I) {
  constant k = N
  array TA = [2] Ty
  module M { constant inner = N }
  topology TT { instance In }
}
expand Tpl(constant 1, type U8, instance M.c)
module template Empty() { }
expand Empty() { constant in_expansion = 1 }
locate constant Later at "later.fpp"
locate type LaterT at "later.fpp"
locate instance LaterI at "later.fpp"
'''

#: Models with an error, each at another point of the analysis, and the
#: ones of the reviews: an expansion specifier with no expansion
ERRONEOUS = [
    "expand Nope()\n",
    "constant T = 1\nexpand T() {}\n",
    "module template T(constant N: U32) { constant k = N }\nexpand T()\nexpand T(constant 1, constant 2)\nexpand T(type U8)\nexpand T(instance x)\n",
    "module template T() { expand T() }\nexpand T()\n",
    "constant a = b\nconstant b = a\n",
    "constant a = 1\nconstant a = 2\ntype T = Nope\narray A = [0] U8\nstruct S { x: S }\n",
    "passive component C { sync input port p: Nope\n async command X }\ninstance i: C base id 1\ninstance j: Nope base id 2\n"
    "topology T { instance i\n instance k\n connections K { i.p -> i.q\n j.p -> i.p } }\n",
    "state machine M { initial enter Nope\n state S { on s enter S\n initial enter S }\n choice C { if g enter C else enter C } }\n",
    "enum E { A = 1, B = 1 }\nconstant c = E.Nope\nconstant d = 1 / 0\nconstant e = \"a\" + 1\n",
    "passive component C {}\ninstance i: C base id 0x100\ntopology T { instance i\n"
    " telemetry packets P { packet A id 0 group 0 { i.Nope } } }\n",
    "module M { constant c = 1 }\nmodule M { constant c = 2 }\ninterface I { import I }\ntopology A { import B }\ntopology B { import A }\n",
    "constant c = \n",
]

#: Objects of one class that are walked to find others, and that are given
#: as arguments
WALKED, GIVEN = 1024, 4


def stub_classes():
    """`{class name: {method name: [parameter annotations]}}` of the
    generated stubs; the name of a class is its qualified name"""
    classes = {}
    aliases = {}
    directory = os.path.dirname(fpp.__file__)

    def visit(node, name):
        methods = classes.setdefault(name, {})
        for item in node.body:
            if isinstance(item, pyast.ClassDef):
                visit(item, f"{name}.{item.name}")
            elif isinstance(item, pyast.FunctionDef):
                args = item.args
                if item.name in ("__new__", "__init__"):
                    continue
                assert not (args.vararg or args.kwarg or args.posonlyargs), (name, item.name)
                is_property = any(
                    isinstance(d, pyast.Name) and d.id == "property" for d in item.decorator_list
                )
                methods[item.name] = None if is_property else [
                    (a.arg, pyast.unparse(a.annotation)) for a in (args.args + args.kwonlyargs)[1:]
                ]
            elif isinstance(item, pyast.AnnAssign) and item.value is not None:
                aliases[f"{name}.{item.target.id}"] = pyast.unparse(item.value)

    for stub, prefix in (("__init__.pyi", ""), ("ast.pyi", "ast.")):
        with open(os.path.join(directory, stub), encoding="utf-8") as text:
            for item in pyast.parse(text.read()).body:
                if isinstance(item, pyast.ClassDef):
                    visit(item, prefix + item.name)
    return classes, aliases


def class_name(obj):
    cls = type(obj)
    prefix = "ast." if cls.__module__ == "fpp.ast" else ""
    return prefix + cls.__qualname__


def is_binding(obj):
    module = type(obj).__module__
    return module.split(".")[0] == "fpp" or (module == "builtins" and hasattr(fpp, type(obj).__name__))


class Panics(list):
    def report(self):
        """One call for each method and message"""
        first = {}
        for line in self:
            call, _, message = line.partition(": ")
            first.setdefault((call.split("(")[0].split(" [")[0], message), line)
        return f"{len(self)} panics, {len(first)} apart:\n" + "\n".join(sorted(first.values()))

    def call(self, what, function, *args, **kwargs):
        """What the call returned, or None when it raised. A panic is kept."""
        try:
            return function(*args, **kwargs)
        except Exception:
            return None
        except BaseException as error:
            if type(error).__name__ != "PanicException":
                raise
            self.append(f"{what}: {error}")
            return None


def contained(value, path=()):
    """The objects of the bindings in what a call returned, each with where
    it is in it"""
    if is_binding(value):
        yield value, path
    elif isinstance(value, dict) and len(path) < 4:
        for index, (key, item) in enumerate(value.items()):
            yield from contained(key, path + (index, 0))
            yield from contained(item, path + (index, 1))
    elif isinstance(value, (list, tuple, set, frozenset)) and len(path) < 4:
        for index, item in enumerate(value):
            yield from contained(item, path + (index,))


class Pool:
    """`{class name: [objects]}` of the objects that a model gives"""

    def __init__(self, model, panics):
        self.found = {}
        self.keys = {}
        self.order = []
        self.walked = 0
        self.panics = panics
        self.reach(model, "model")
        self.reach(panics.call("Model.analysis", lambda: model.analysis), "analysis")
        self.walk()

    def reach(self, value, origin):
        """Add the objects in `value`, which `origin` gave. A property gives
        a new object on every call, so an object is known by its node for a
        node of the syntax tree and a symbol, and by what gave it for
        another."""
        for obj, path in contained(value):
            cls = class_name(obj)
            node = self.panics.call("node_id", getattr, obj, "node_id", None)
            key = (cls, node) if isinstance(node, int) else (cls, origin, path)
            mine = self.found.setdefault(cls, [])
            if len(mine) < WALKED and key not in self.keys:
                self.keys[key] = len(self.keys)
                self.keys[id(obj)] = self.keys[key]
                mine.append(obj)
                self.order.append(obj)

    def apart(self, cls):
        """A few objects of the class that differ in what their properties
        of a plain type show (an empty and a full one, say)"""
        chosen = {}
        for obj in self.found[cls]:
            shape = []
            for name in dir(type(obj)):
                if name.startswith("_") or name in ("node_id", "scala_hash"):
                    continue
                got = self.panics.call(f"{cls}.{name}", getattr, obj, name)
                if isinstance(got, (bool, int)) or got is None:
                    shape.append(got)
            chosen.setdefault(tuple(shape), obj)
            if len(chosen) == GIVEN:
                break
        return list(chosen.values())

    def walk(self):
        """Reach what the objects give through properties and methods
        without parameters. Whether it found any."""
        before = len(self.order)
        while self.walked < len(self.order):
            obj = self.order[self.walked]
            self.walked += 1
            for name in dir(type(obj)):
                if name.startswith("_"):
                    continue
                what = f"{class_name(obj)}.{name}"
                got = self.panics.call(what, getattr, obj, name)
                if callable(got):
                    got = self.panics.call(what, got)
                self.reach(got, (self.keys[id(obj)], name))
            self.reach(
                self.panics.call(f"{class_name(obj)}.__iter__", lambda: list(obj)),
                (self.keys[id(obj)], "__iter__"),
            )
        return len(self.order) > before


class Arguments:
    """The values to give for a parameter, from its annotation"""

    def __init__(self, pools, aliases):
        self.pools = pools  # one {class name: [objects]} per model
        self.aliases = aliases
        self.unknown = set()

    def of_class(self, name):
        """Objects of the class and of its subclasses: of every class and
        every model, the first ones"""
        out = []
        for pool in self.pools:
            for cls, objects in pool.found.items():
                if cls == name or cls.startswith(name + "."):
                    out += objects[:GIVEN]
                elif name == "ast.AstNode" and cls.startswith("ast."):
                    out += objects[:GIVEN]
        return out

    def values(self, annotation, scope):
        node = pyast.parse(annotation, mode="eval").body
        return self.of(node, scope)

    def of(self, node, scope):
        text = pyast.unparse(node)
        if isinstance(node, pyast.BinOp):  # A | B
            return self.of(node.left, scope) + self.of(node.right, scope)
        if isinstance(node, pyast.Subscript):
            outer = pyast.unparse(node.value)
            if outer == "typing.Optional":
                return [None] + self.of(node.slice, scope)
            if outer in ("typing.Sequence", "builtins.list"):
                items = self.of(node.slice, scope)
                return [[], items[:1], items[:3], items[-2:]]
            if outer == "type":
                return [type(obj) for obj in self.of(node.slice, scope)] + [int]
        simple = {
            "builtins.str": ["", "x", "M", "M.c", "no.such", "\u00e9\x00"],
            "builtins.int": [0, 1, 2, 3, 4, 5, 6, -1, 2**31, 2**70],
            "builtins.bool": [False, True],
            "builtins.float": [0.0, 1e9],
            "typing.Any": [None, 0, "x"] + self.of_class("Symbol")[:4] + self.of_class("ast.AstNode")[:4],
        }
        if text in simple:
            return simple[text]
        for name in (text, f"{scope}.{text}", text.removeprefix("fpp.")):
            if name in self.aliases:
                return self.values(self.aliases[name], scope)
        name = text.removeprefix("fpp.")
        if name in self.known_classes:
            return self.of_class(name)
        self.unknown.add(text)
        return []


def models():
    out = [("valid", fpp.analyze(source=VALID, uri="valid.fpp"))]
    for index, source in enumerate(ERRONEOUS):
        out.append((f"erroneous {index}", fpp.analyze(source=source, uri=f"e{index}.fpp")))
    return out


def test_the_valid_model_is_valid_and_the_erroneous_ones_are_not():
    for name, model in models():
        messages = [d.message for d in model.diagnostics]
        assert model.has_errors == (name != "valid"), (name, messages)


def sweep(cls, objects, model_name, stubs, arguments, pool, called, uncallable):
    """Call every method of the objects, of the class `cls`. The number of calls."""
    panics = pool.panics
    calls = 0
    # The methods of the class and of its bases, in the stubs and in the
    # object itself
    methods = {}
    owner = {}
    parts = cls.split(".")
    bases = [".".join(parts[:end]) for end in range(1, len(parts) + 1)]
    if cls.startswith("ast."):
        bases.insert(0, "ast.AstNode")
    for base in bases:
        methods.update(stubs.get(base, {}))
        for name in stubs.get(base, {}):
            owner.setdefault(name, []).append(base)
    for name in dir(type(objects[0])):
        if not name.startswith("_") and name not in methods:
            methods[name] = None
    for name, parameters in methods.items():
        what = f"{cls}.{name}"
        names = {f"{base}.{name}" for base in owner.get(name, [cls])}
        if not parameters:
            for obj in objects:
                got = panics.call(f"{what} [{model_name}]", getattr, obj, name)
                if callable(got):
                    panics.call(f"{what}() [{model_name}]", got)
                calls += 1
            called.update(names)
            continue
        choices = [arguments.values(annotation, cls.split(".")[0]) for _, annotation in parameters]
        if not all(choices):
            uncallable.update(names)
            continue
        called.update(names)
        # Every value of each parameter, with the first and the last value
        # of the others
        for at, mine in enumerate(choices):
            others = [c[:1] + c[-1:] for c in choices]
            others[at] = mine
            for args in itertools.product(*others):
                for obj in objects:
                    method = panics.call(what, getattr, obj, name)
                    if method is None:
                        continue
                    shown = ", ".join(class_name(a) if is_binding(a) else repr(a)[:40] for a in args)
                    # What it gives is one object for the class, however
                    # many arguments give it
                    pool.reach(panics.call(f"{what}({shown}) [{model_name}]", method, *args), (what, shown))
                    calls += 1
    return calls


def test_no_method_of_the_bindings_panics_on_any_argument_of_its_types():
    stubs, aliases = stub_classes()
    panics = Panics()
    named = models()
    pools = [Pool(model, panics) for _, model in named]
    assert not panics, panics.report()

    arguments = Arguments(pools, aliases)
    arguments.known_classes = set(stubs)
    called = set()
    uncallable = set()
    calls = 0
    # A call with arguments may give an object of a class that nothing else
    # gives: then every method is called again, with it among the arguments
    for _ in range(6):
        uncallable.clear()
        for (model_name, _), pool in zip(named, pools):
            for cls, objects in list(pool.found.items()):
                calls += sweep(cls, pool.apart(cls), model_name, stubs, arguments, pool, called, uncallable)
        if not any([pool.walk() for pool in pools]):
            break
    else:
        raise AssertionError("the calls keep giving new objects")
    assert not arguments.unknown, f"no values for the parameter types {sorted(arguments.unknown)}"
    assert not panics, panics.report()

    # Every class of the stubs has been reached and every method called, but
    # the ones below; a class or method that joins or leaves them fails
    reached = set().union(*(pool.found for pool in pools))
    all_methods = {
        f"{cls}.{name}" for cls, methods in stubs.items() for name in methods
        if not name.startswith("__") and any(r == cls or r.startswith(cls + ".") or (cls == "ast.AstNode" and r.startswith("ast.")) for r in reached)
    }
    assert not (all_methods - called - uncallable), sorted(all_methods - called - uncallable)
    assert sorted(uncallable) == UNCALLABLE, sorted(uncallable)
    unreached = sorted(
        cls for cls in stubs if not any(r == cls or r.startswith(cls + ".") for r in reached)
    )
    assert unreached == UNREACHED, "\n".join(unreached)
    assert calls > 20_000, calls


#: Methods with a parameter of a class that no model gives an object of
UNCALLABLE = ["Analysis.get_scope", "Dictionary.find_numeric_id_for_channel"]
#: Classes of the stubs that the models give no object of
UNREACHED = [
    # To subclass, not an object of a model
    "AstVisitor",
    # More connections at one port than a model of a test has
    "ConnectionSet.Large",
    # An exception
    "DiagnosticError",
    # No method gives one: `Format.get` gives the replacements only
    "FormatPart.Literal",
    # No method gives one: `Analysis.get_scope` is the only one that takes it
    "ScopeOwner",
    "ScopeOwner.Global",
    "ScopeOwner.Symbol",
    "ScopeOwner.TemplateExpansion",
    "ScopeOwner.TemplateParams",
    # `fpp.parse` gives it, a model does not
    "SyntaxTree",
    # No method gives one: `Dictionary.find_numeric_id_for_channel` takes it
    "TlmChannelIdentifier",
    # The base of the nodes
    "ast.AstNode",
    # Nodes that the tree holds as values (a string, a queue full behaviour)
    "ast.LitString",
    "ast.Opaque",
    "ast.QueueFullSpecifier",
    # A model from one source has no included file
    "ast.SpecInclude",
]


def test_an_expansion_specifier_without_an_expansion_has_none():
    """The calls of the eighth review: they panicked"""
    model = fpp.analyze(source="constant c = 1\n")
    assert model.analysis.expansion_at(model.ast[0].members[0]) is None
    for source in ("expand Nope()\n", "constant T = 1\nexpand T() {}\n"):
        model = fpp.analyze(source=source)
        assert model.has_errors
        assert model.analysis.expansion_at(model.ast[0].members[0]) is None
    model = fpp.analyze(source="module template T() { constant c = 1 }\nexpand T()\n")
    assert not model.has_errors
    assert model.analysis.expansion_at(model.ast[0].members[1]) is not None


def test_no_exported_function_of_the_analysis_has_a_panic_in_its_body():
    """The class of the eighth review, at the source: a function that the
    bindings export by name and that `expect`s, unwraps, indexes a map or
    panics in its own body. The sweep above calls what a model gives; this
    reads what is written, so a new export of such a function fails here
    before a model is found that reaches the panic."""
    import glob
    import re

    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
    declarations = os.path.join(root, "fpp_python", "src", "sem", "defs.rs")
    if not os.path.exists(declarations):
        pytest.skip("the tests run without the sources of the crates")
    with open(declarations) as source:
        exported = set(re.findall(r"^\s+(\w+)(?:\(| ->)", source.read(), re.M))
    assert "expansion_at" in exported and "qualified_name" in exported
    panic = re.compile(r"\.expect\(|\.unwrap\(\)|unreachable!|panic!|\w+_map\[|todo!|unimplemented!")
    found = []
    paths = glob.glob(os.path.join(root, "fpp_analysis", "src", "**", "*.rs"), recursive=True)
    assert len(paths) > 100
    for path in sorted(paths):
        with open(path) as source:
            lines = source.read().split("\n")
        for start, line in enumerate(lines):
            head = re.match(r"(\s*)pub fn (\w+)", line)
            if not head or head.group(2) not in exported:
                continue
            end = start + 1
            while end < len(lines) and not lines[end].startswith(head.group(1) + "}"):
                end += 1
            found += [
                f"{os.path.relpath(path, root)}:{number + 1}: {head.group(2)}: {lines[number].strip()}"
                for number in range(start, end)
                if panic.search(lines[number]) and not lines[number].strip().startswith("//")
            ]
    unexplained = [row for row in found if row.split(": ")[1] not in INVARIANT_OF_THE_VALUE]
    assert not unexplained, "\n".join(unexplained)
    assert {row.split(": ")[1] for row in found} == set(INVARIANT_OF_THE_VALUE)


# Exported functions that panic in their body on a value that breaks an
# invariant of its own type, not on a lookup: Python builds no such value
# (it constructs none of these types and cannot change one), and the
# sweep calls each on every value that the models give.
INVARIANT_OF_THE_VALUE = {
    # A stack of scopes is made with its global scope
    "inner_scope": "the stack of scopes is not empty",
    "global_scope": "the stack of scopes is not empty",
    # `Arc::Choice` is made from a choice
    "get_typed_element": "the start of a choice arc is a choice",
    # `Topology::new` takes a topology symbol
    "node": "the symbol of a topology is a topology symbol",
}
